# Multi-stage build for the web app
FROM node:20-slim AS base
WORKDIR /app

# 1. Install dependencies (cached unless package files change)
COPY package.json package-lock.json ./
COPY packages/utils/package.json packages/utils/
COPY packages/ui/package.json packages/ui/
COPY apps/web/package.json apps/web/
RUN npm ci --workspace @apps/web --include-workspace-root

# 2. Copy source and build
COPY tsconfig.json ./
COPY packages/utils/ packages/utils/
COPY packages/ui/ packages/ui/
COPY apps/web/ apps/web/
RUN npm run build

# 3. Production image
FROM node:20-slim AS runner
WORKDIR /app
COPY --from=base /app/packages/utils/dist packages/utils/dist
COPY --from=base /app/packages/ui/dist packages/ui/dist
COPY --from=base /app/apps/web/dist apps/web/dist
COPY --from=base /app/node_modules node_modules
COPY --from=base /app/package.json .
CMD ["node", "apps/web/dist/index.js"]
