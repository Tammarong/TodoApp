import { supabase } from "../config/supabase";

export const taskRepository = {
  async getAll(userId: string, done?: boolean) {
    let query = supabase
      .from("tasks")
      .select("*")
      .eq("user_id", userId);

    if (done !== undefined) {
      query = query.eq("done", done);
    }

    return query;
  },

  async create(data: any) {
    return supabase
      .from("tasks")
      .insert(data)
      .select()
      .single();
  },

  async update(id: string, data: any) {
    return supabase
      .from("tasks")
      .update(data)
      .eq("id", id)
      .select()
      .single();
  },

  async delete(id: string) {
    return supabase
      .from("tasks")
      .delete()
      .eq("id", id);
  }
};