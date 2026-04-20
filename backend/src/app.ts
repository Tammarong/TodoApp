import { Elysia } from "elysia";
import cors from "@elysiajs/cors";
import healthRoutes from "./routes/health.route";
import { taskRoutes } from "./routes/task.route";

const app = new Elysia()
  .use(healthRoutes)
  .derive(({ headers }) => {
    const userId = headers["x-user-id"];
    if (!userId) throw new Error("Unauthorized");

    return {
      user: { id: userId }
    };
  })
  .use(taskRoutes);
export default app;
