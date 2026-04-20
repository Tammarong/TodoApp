import type { Context } from "elysia";
import { supabase } from "../config/supabase";

export const auth = async ({ headers }: Context) => {
  const authHeader = headers["authorization"];

  if (!authHeader) {
    throw new Error("Unauthorized");
  }

  const token = authHeader.replace("Bearer ", "");

  const { data, error } = await supabase.auth.getUser(token);

  if (error || !data.user) {
    throw new Error("Invalid token");
  }

  return {
    user: {
      id: data.user.id
    }
  };
};