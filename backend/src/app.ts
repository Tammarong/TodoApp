import { Elysia } from "elysia";
import cors from "@elysiajs/cors";
import healthRoutes from "./routes/health.route";
import { taskRoutes } from "./routes/task.route";
import { supabase } from "./config/supabase";

const app = new Elysia()

  .use(healthRoutes)

  .derive(async ({ headers }) => {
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
  })

  .use(taskRoutes);

export default app;
