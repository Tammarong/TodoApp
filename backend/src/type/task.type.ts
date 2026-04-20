import {
  createTaskSchema,
  updateTaskSchema,
  getTasksSchema
} from "../schema/task.schema";

// 🔥 ดึง type จาก schema โดยตรง
export type CreateTaskBody =
  typeof createTaskSchema.body.static;

export type UpdateTaskBody =
  typeof updateTaskSchema.body.static;

export type UpdateTaskParams =
  typeof updateTaskSchema.params.static;

export type GetTasksQuery =
  typeof getTasksSchema.query.static;