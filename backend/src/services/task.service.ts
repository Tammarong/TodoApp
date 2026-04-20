import { taskRepository } from "../repositories/task.repository";
import type {
  CreateTaskBody,
  UpdateTaskBody
} from "../type/task.type";

export const taskService = {
  async getTasks(userId: string, done?: boolean) {
    const { data, error } = await taskRepository.getAll(userId, done);

    if (error) throw error;

    return data;
  },

  async createTask(userId: string, body: CreateTaskBody) {
    const { data, error } = await taskRepository.create({
      ...body,
      user_id: userId
    });

    if (error) throw error;

    return data;
  },

  async updateTask(id: string, body: UpdateTaskBody) {
    const { data, error } = await taskRepository.update(id, body);

    if (error) throw error;

    return data;
  },

  async deleteTask(id: string) {
    const { error } = await taskRepository.delete(id);

    if (error) throw error;

    return { success: true };
  }
};