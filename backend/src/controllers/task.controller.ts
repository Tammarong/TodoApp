import { taskService } from "../services/task.service";
import { ok } from "../utils/response";

import type {
  CreateTaskBody,
  UpdateTaskBody,
  TaskParams,
  GetTasksQuery
} from "../types/task.type";

export const taskController = {
  getTasks: async (ctx: {
    user: { id: string };
    query: GetTasksQuery;
  }) => {
    const tasks = await taskService.getTasks(
      ctx.user.id,
      ctx.query.done
    );

    return ok(tasks);
  },

  createTask: async (ctx: {
    user: { id: string };
    body: CreateTaskBody;
    set: { status?: number };
  }) => {
    const task = await taskService.createTask(
      ctx.user.id,
      ctx.body
    );

    ctx.set.status = 201;

    return ok(task);
  },

  updateTask: async (ctx: {
    params: TaskParams;
    body: UpdateTaskBody;
  }) => {
    const task = await taskService.updateTask(
      ctx.params.id,
      ctx.body
    );

    return ok(task);
  },

  deleteTask: async (ctx: {
    params: TaskParams;
    set: { status?: number };
  }) => {
    await taskService.deleteTask(ctx.params.id);

    ctx.set.status = 204;
  }
};