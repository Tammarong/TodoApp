-- Demo seed for Supabase (run after schema.sql)
--
-- Creates auth.users + auth.identities for the demo UUID, then fills profile/tasks.
-- Login: email todoapp.demo.seed@example.invalid — password DemoSeed!ChangeMe
-- (Change these in the DECLARE block if you prefer.)

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
DECLARE
  demo_user uuid := '11111111-1111-1111-1111-111111111111';
  demo_email text := 'todoapp.demo.seed@example.invalid';
  demo_pw text := 'DemoSeed!ChangeMe';
  inst_id uuid;
  enc_pw text;
BEGIN
  inst_id := COALESCE(
    (SELECT id FROM auth.instances LIMIT 1),
    '00000000-0000-0000-0000-000000000000'::uuid
  );
  enc_pw := crypt(demo_pw, gen_salt('bf'));

  INSERT INTO auth.users (
    id,
    instance_id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    recovery_sent_at,
    last_sign_in_at,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at,
    confirmation_token,
    email_change,
    email_change_token_new,
    recovery_token
  )
  VALUES (
    demo_user,
    inst_id,
    'authenticated',
    'authenticated',
    demo_email,
    enc_pw,
    now(),
    now(),
    now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{}'::jsonb,
    now(),
    now(),
    '',
    '',
    '',
    ''
  )
  ON CONFLICT (id) DO NOTHING;

  IF NOT EXISTS (
    SELECT 1 FROM auth.identities i
    WHERE i.user_id = demo_user AND i.provider = 'email'
  ) THEN
    INSERT INTO auth.identities (
      id,
      user_id,
      identity_data,
      provider,
      provider_id,
      last_sign_in_at,
      created_at,
      updated_at
    )
    VALUES (
      gen_random_uuid (),
      demo_user,
      jsonb_build_object('sub', demo_user::text, 'email', demo_email),
      'email',
      demo_user::text,
      now(),
      now(),
      now()
    );
  END IF;

  INSERT INTO public.profiles (id, created_at, name, profile_picture, emojis_style, theme, darkmode, color_list, settings, last_synced_at)
  VALUES (
    demo_user,
    '2024-02-01T12:00:00.000Z',
    'Demo User',
    NULL,
    'native',
    'default',
    'system',
    '["#b624ff", "#248eff", "#6d12ff"]'::jsonb,
    '{
      "enableCategories": true,
      "doneToBottom": false,
      "enableGlow": true,
      "simpleEmojiPicker": false,
      "enableReadAloud": true,
      "appBadge": true,
      "showProgressBar": true,
      "voice": "Samantha::en-US",
      "voiceVolume": 1,
      "sortOption": "dateCreated",
      "reduceMotion": "system"
    }'::jsonb,
    '2026-04-05T10:00:00.000Z'
  )
  ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    profile_picture = EXCLUDED.profile_picture,
    emojis_style = EXCLUDED.emojis_style,
    theme = EXCLUDED.theme,
    darkmode = EXCLUDED.darkmode,
    color_list = EXCLUDED.color_list,
    settings = EXCLUDED.settings,
    last_synced_at = EXCLUDED.last_synced_at;

  INSERT INTO public.categories (id, user_id, name, emoji, color, last_save) VALUES
    ('955ac505-c9e6-43b4-861e-48cf2a54072d', demo_user, 'Coding', '1f5a5-fe0f', '#6d12ff', '2024-02-14T23:26:00.000Z'),
    ('55bceb25-03ac-4b30-a25a-45ebbe7338f0', demo_user, 'Work', '1f3e2', '#248eff', '2024-02-14T23:26:00.000Z'),
    ('03d62149-1d59-4868-8ee7-d91670c98e01', demo_user, 'Health/Fitness', '1f4aa', '#FF9518', '2024-02-14T23:26:00.000Z'),
    ('bb46c41c-0424-4982-955d-8d1002d3eb47', demo_user, 'Coding', '1f5a5-fe0f', '#6d12ff', '2024-02-14T23:27:00.000Z'),
    ('840bf799-de08-420c-bd10-09f0ec266ddf', demo_user, 'Work', '1f3e2', '#248eff', '2024-02-14T23:27:00.000Z')
  ON CONFLICT (id) DO NOTHING;

  INSERT INTO public.tasks (id, user_id, name, description, done, pinned, emoji, color, date, deadline, last_save, shared_by, position) VALUES
    (
      'd25df11a-bee0-4be9-a709-cca1c9e69277',
      demo_user,
      'Website Development',
      'Create a landing page with React.js for client',
      false,
      true,
      '1f468-1f3fc-200d-1f4bb',
      '#b624ff',
      '2024-02-14T23:26:21.095Z',
      '2024-02-15T15:29:00.000Z',
      NULL,
      NULL,
      0
    ),
    (
      'a87d987a-b19d-4c31-b46d-1d2a34856bd9',
      demo_user,
      'Workout',
      'Go to gym and do a full body workout: https://www.youtube.com/watch?v=rL5FdSd1tQ4',
      true,
      false,
      '1f3cb-fe0f',
      '#5d30ff',
      '2024-02-14T23:26:25.681Z',
      '2024-02-14T07:20:00.000Z',
      '2024-02-14T23:27:29.510Z',
      NULL,
      1
    ),
    (
      'a186d31b-a671-4f80-ac3a-684fcc7c52ab',
      demo_user,
      'Design my portfolio',
      'Create a ui design of my portfolio page in figma',
      false,
      false,
      '1f3a8',
      '#f824ff',
      '2024-02-14T23:27:40.633Z',
      NULL,
      NULL,
      'Maciej',
      2
    )
  ON CONFLICT (id) DO NOTHING;

  INSERT INTO public.task_categories (task_id, category_id) VALUES
    ('d25df11a-bee0-4be9-a709-cca1c9e69277', '955ac505-c9e6-43b4-861e-48cf2a54072d'),
    ('d25df11a-bee0-4be9-a709-cca1c9e69277', '55bceb25-03ac-4b30-a25a-45ebbe7338f0'),
    ('a87d987a-b19d-4c31-b46d-1d2a34856bd9', '03d62149-1d59-4868-8ee7-d91670c98e01'),
    ('a186d31b-a671-4f80-ac3a-684fcc7c52ab', 'bb46c41c-0424-4982-955d-8d1002d3eb47'),
    ('a186d31b-a671-4f80-ac3a-684fcc7c52ab', '840bf799-de08-420c-bd10-09f0ec266ddf')
  ON CONFLICT (task_id, category_id) DO NOTHING;

  INSERT INTO public.user_favorite_categories (user_id, category_id) VALUES
    (demo_user, '955ac505-c9e6-43b4-861e-48cf2a54072d')
  ON CONFLICT (user_id, category_id) DO NOTHING;
END $$;
