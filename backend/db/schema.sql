-- Supabase PostgreSQL schema for React Cool Todo App
-- Run in: Supabase Dashboard → SQL Editor (or supabase db push / migration).
-- Requires: Supabase Auth (auth.users). profiles.id = auth user id.
--
-- Maps frontend types: User, Task, Category, AppSettings (frontend/src/types/user.ts)

-- -----------------------------------------------------------------------------
-- Tables (public schema)
-- -----------------------------------------------------------------------------

CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  name TEXT,
  profile_picture TEXT,
  emojis_style TEXT NOT NULL DEFAULT 'native',
  theme TEXT NOT NULL DEFAULT 'system',
  darkmode TEXT NOT NULL DEFAULT 'system',
  color_list JSONB NOT NULL DEFAULT '[]'::jsonb,
  settings JSONB NOT NULL DEFAULT '{}'::jsonb,
  last_synced_at TIMESTAMPTZ
);

CREATE TABLE public.categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles (id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  emoji TEXT,
  color TEXT NOT NULL,
  last_save TIMESTAMPTZ
);

CREATE INDEX idx_categories_user ON public.categories (user_id);

CREATE TABLE public.tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles (id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT,
  done BOOLEAN NOT NULL DEFAULT false,
  pinned BOOLEAN NOT NULL DEFAULT false,
  emoji TEXT,
  color TEXT NOT NULL,
  date TIMESTAMPTZ NOT NULL DEFAULT now(),
  deadline TIMESTAMPTZ,
  last_save TIMESTAMPTZ,
  shared_by TEXT,
  position DOUBLE PRECISION
);

CREATE INDEX idx_tasks_user ON public.tasks (user_id);
CREATE INDEX idx_tasks_user_done ON public.tasks (user_id, done);

CREATE TABLE public.task_categories (
  task_id UUID NOT NULL REFERENCES public.tasks (id) ON DELETE CASCADE,
  category_id UUID NOT NULL REFERENCES public.categories (id) ON DELETE CASCADE,
  PRIMARY KEY (task_id, category_id)
);

CREATE TABLE public.user_favorite_categories (
  user_id UUID NOT NULL REFERENCES public.profiles (id) ON DELETE CASCADE,
  category_id UUID NOT NULL REFERENCES public.categories (id) ON DELETE CASCADE,
  PRIMARY KEY (user_id, category_id)
);

CREATE TABLE public.user_deleted_tasks (
  user_id UUID NOT NULL REFERENCES public.profiles (id) ON DELETE CASCADE,
  task_id UUID NOT NULL,
  deleted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, task_id)
);

CREATE TABLE public.user_deleted_categories (
  user_id UUID NOT NULL REFERENCES public.profiles (id) ON DELETE CASCADE,
  category_id UUID NOT NULL,
  deleted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, category_id)
);

-- -----------------------------------------------------------------------------
-- Auto-create profile row when a user signs up (Supabase Auth)
-- -----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.handle_new_user ()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id)
  VALUES (NEW.id);
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE PROCEDURE public.handle_new_user ();

-- -----------------------------------------------------------------------------
-- Row Level Security
-- -----------------------------------------------------------------------------

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.task_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_favorite_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_deleted_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_deleted_categories ENABLE ROW LEVEL SECURITY;

-- profiles: one row per auth user
CREATE POLICY "profiles_select_own"
  ON public.profiles FOR SELECT
  USING (auth.uid () = id);

CREATE POLICY "profiles_insert_own"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid () = id);

CREATE POLICY "profiles_update_own"
  ON public.profiles FOR UPDATE
  USING (auth.uid () = id)
  WITH CHECK (auth.uid () = id);

-- categories
CREATE POLICY "categories_all_own"
  ON public.categories FOR ALL
  USING (user_id = auth.uid ())
  WITH CHECK (user_id = auth.uid ());

-- tasks
CREATE POLICY "tasks_all_own"
  ON public.tasks FOR ALL
  USING (user_id = auth.uid ())
  WITH CHECK (user_id = auth.uid ());

-- task_categories: only if task and category belong to the same user
CREATE POLICY "task_categories_select"
  ON public.task_categories FOR SELECT
  USING (
    EXISTS (
      SELECT 1
      FROM public.tasks t
      WHERE t.id = task_categories.task_id
        AND t.user_id = auth.uid ()
    )
  );

CREATE POLICY "task_categories_insert"
  ON public.task_categories FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.tasks t
      WHERE t.id = task_categories.task_id AND t.user_id = auth.uid ()
    )
    AND EXISTS (
      SELECT 1 FROM public.categories c
      WHERE c.id = task_categories.category_id AND c.user_id = auth.uid ()
    )
  );

CREATE POLICY "task_categories_delete"
  ON public.task_categories FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM public.tasks t
      WHERE t.id = task_categories.task_id AND t.user_id = auth.uid ()
    )
  );

-- favorites
CREATE POLICY "user_favorite_categories_all_own"
  ON public.user_favorite_categories FOR ALL
  USING (user_id = auth.uid ())
  WITH CHECK (
    user_id = auth.uid ()
    AND EXISTS (
      SELECT 1 FROM public.categories c
      WHERE c.id = category_id AND c.user_id = auth.uid ()
    )
  );

-- tombstones
CREATE POLICY "user_deleted_tasks_all_own"
  ON public.user_deleted_tasks FOR ALL
  USING (user_id = auth.uid ())
  WITH CHECK (user_id = auth.uid ());

CREATE POLICY "user_deleted_categories_all_own"
  ON public.user_deleted_categories FOR ALL
  USING (user_id = auth.uid ())
  WITH CHECK (user_id = auth.uid ());

-- -----------------------------------------------------------------------------
-- Optional: Realtime (uncomment if you use supabase_realtime for these tables)
-- -----------------------------------------------------------------------------
-- ALTER PUBLICATION supabase_realtime ADD TABLE public.tasks;
-- ALTER PUBLICATION supabase_realtime ADD TABLE public.categories;
