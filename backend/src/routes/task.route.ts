import { Elysia } from "elysia";
import { taskController } from "../controllers/task.controller";
import {
  createTaskSchema,
  updateTaskSchema,
  getTasksSchema
} from "../schema/task.schema";

export const taskRoutes = new Elysia({ prefix: "/api/v1/tasks" })
  .get("/", taskController.getTasks, getTasksSchema)
  .post("/", taskController.createTask, createTaskSchema)
  .patch("/:id", taskController.updateTask, updateTaskSchema)
  .delete("/:id", taskController.deleteTask);

export default taskRoutes;

