import { Elysia } from "elysia";
import cors from "@elysiajs/cors";
import healthRoutes from "./routes/health.route";
import { taskRoutes } from "./routes/task.route";
import { auth } from "./middlewares/auth";

const app = new Elysia()
  .use(healthRoutes)
  .derive(auth)
  .use(taskRoutes);
export default app;
