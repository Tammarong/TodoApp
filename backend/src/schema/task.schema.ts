import { t } from "elysia";

export const createTaskBody = t.Object({
  name: t.String(),
  description: t.Optional(t.String()),
  color: t.String(),
  deadline: t.Optional(t.String())
});

export const updateTaskBody = t.Object({
  name: t.Optional(t.String()),
  description: t.Optional(t.String()),
  color: t.Optional(t.String()),
  deadline: t.Optional(t.String())
});

export const taskParams = t.Object({
  id: t.String()
});

export const getTasksQuery = t.Object({
  done: t.Optional(t.Boolean())
});

// รวมเป็น route schema
export const createTaskSchema = {
  body: createTaskBody
};

export const updateTaskSchema = {
  params: taskParams,
  body: updateTaskBody
};

export const getTasksSchema = {
  query: getTasksQuery
};