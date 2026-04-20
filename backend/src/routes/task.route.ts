import { Elysia } from "elysia";
import { taskController } from "../controllers/task.controller";
import {
  createTaskSchema,
  updateTaskSchema,
  getTasksSchema
} from "../schema/task.schema";

export const taskRoutes = new Elysia({ prefix: "/api/v1/tasks" })
  .get("/", taskController.getTasks as any, getTasksSchema)
  .post("/", taskController.createTask as any, createTaskSchema)
  .patch("/:id", taskController.updateTask as any, updateTaskSchema)
  .delete("/:id", taskController.deleteTask as any);

export default taskRoutes;

