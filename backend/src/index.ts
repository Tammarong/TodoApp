import { Elysia } from "elysia";
import cors from "@elysiajs/cors";

const app = new Elysia();
const PORT = process.env.PORT ?? 3000;

app.use(cors({
  origin: "http://localhost:5173"
}));

app.get("/api/health", () => {
  return { ok: true };
});

app.listen(PORT);

console.log(`Server http://localhost:${PORT}`);