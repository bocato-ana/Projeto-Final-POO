# Estágio 1: Build do Frontend (React + Vite)
FROM node:22-bookworm-slim AS frontend-build
WORKDIR /app/frontend
COPY frontend/package*.json ./
RUN npm install --legacy-peer-deps
COPY frontend/ ./
RUN npm run build

# Estágio 2: Runtime do Backend (Deno + Prisma + Frontend estático)
FROM node:22-bookworm-slim
RUN apt-get update && apt-get install -y openssl ca-certificates && rm -rf /var/lib/apt/lists/*

WORKDIR /app/backend
COPY backend/package*.json ./
RUN npm install --legacy-peer-deps
COPY backend/ ./
RUN npx prisma generate

COPY --from=frontend-build /app/frontend/dist /app/frontend/dist

ENV DATABASE_URL="file:./financeiro.db"
ENV PORT=3000
EXPOSE 3000

CMD ["sh", "-c", "npx prisma db push && npx deno run --allow-read --allow-write --allow-net --allow-env --allow-ffi --node-modules-dir=manual src/server.ts"]
