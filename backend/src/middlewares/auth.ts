import type { Context } from "elysia";

export const auth = async ({ headers }: Context) => {
  const user = {
    id: headers["x-user-id"]
  };

  if (!user.id) throw new Error("Unauthorized");

  return { user };
};