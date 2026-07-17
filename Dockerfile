# syntax=docker/dockerfile:1
# SPADA template — multi-target Dockerfile
# SvelteKit + Postgres + Atlas + Drizzle (Docker)
#
# Two targets:
#   runner: minimal distroless image for the HTTP app (~600 MB)
#   migrate: Atlas distroless image for DB migrations (~14 MB)
#
# Build a specific target with:
#   docker build --target runner -t my-app:runner .
#   docker build --target migrate -t my-app:migrate .

# ─── Shared base ──────────────────────────────────────────────
FROM oven/bun:1-slim AS base
WORKDIR /app

# ─── All dependencies (dev + prod) for the build ──────────────
FROM base AS deps
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile

# ─── Production dependencies only (cached independently) ──────
FROM base AS prod-deps
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile --production

# ─── SvelteKit build ──────────────────────────────────────────
FROM base AS builder
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN bun run build

# ═══════════════════════════════════════════════════════════════
# TARGET: runner — HTTP application (distroless)
# ═══════════════════════════════════════════════════════════════
FROM oven/bun:1-distroless AS runner
WORKDIR /app

ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=3000

COPY --from=builder --chown=1000:1000 /app/build ./build
COPY --from=prod-deps --chown=1000:1000 /app/node_modules ./node_modules
COPY --from=builder --chown=1000:1000 /app/package.json ./package.json

USER 1000:1000

EXPOSE 3000

ENTRYPOINT ["bun", "./build/index.js"]

# ═══════════════════════════════════════════════════════════════
# TARGET: migrate — one-shot DB migration via Atlas (~14 MB distroless)
# ═══════════════════════════════════════════════════════════════
FROM arigaio/atlas:1.2.3-community-distroless AS migrate
COPY migrations /migrations
