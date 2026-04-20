import { t } from "elysia";

export const createTaskSchema = {
  body: t.Object({
    name: t.String(),
    description: t.Optional(t.String()),
    color: t.String(),
    deadline: t.Optional(t.String())
  })
};

export const updateTaskSchema = {
  params: t.Object({
    id: t.String()
  }),
  body: t.Partial(
    t.Object({
      name: t.String(),
      description: t.String(),
      color: t.String(),
      deadline: t.String()
    })
  )
};

export const getTasksSchema = {
  query: t.Object({
    done: t.Optional(t.Boolean())
  })
};