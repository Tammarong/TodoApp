import { Elysia } from "elysia";

const healthRoutes = new Elysia({ prefix: "/api/v1" })
  .get("/health", () => {
    return { ok: true };
  });

export default healthRoutes;