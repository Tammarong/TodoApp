import type { Static } from "@sinclair/typebox";
import {
  createTaskBody,
  updateTaskBody,
  taskParams,
  getTasksQuery
} from "../schema/task.schema";

export type CreateTaskBody = Static<typeof createTaskBody>;
export type UpdateTaskBody = Static<typeof updateTaskBody>;
export type TaskParams = Static<typeof taskParams>;
export type GetTasksQuery = Static<typeof getTasksQuery>;