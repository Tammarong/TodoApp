import { taskService } from "../services/task.service";

export const taskController = {
  getTasks: async (ctx : any) => {
    return taskService.getTasks(
      ctx.user.id,
      ctx.query?.done
    );
  },

  createTask: async (ctx : any) => {
    return taskService.createTask(
      ctx.user.id,
      ctx.body
    );
  },

  updateTask: async (ctx : any) => {
    return taskService.updateTask(
      ctx.params.id,
      ctx.body
    );
  },

  deleteTask: async (ctx : any) => {
    return taskService.deleteTask(
      ctx.params.id
    );
  }
};