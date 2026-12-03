# ---------- Stage 1: build ----------
# Full dependency install (incl. TypeScript) to compile src/ -> dist/
FROM node:26-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts
COPY tsconfig.json ./
COPY src ./src
RUN npm run build

# ---------- Stage 2: production dependencies ----------
# Runtime dependencies only (no TypeScript, vitest, etc.)
FROM node:26-alpine AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts && npm cache clean --force

# ---------- Stage 3: runtime ----------
FROM node:26-alpine AS runtime
ENV NODE_ENV=production
WORKDIR /app
# Apply available Alpine security updates
RUN apk upgrade --no-cache

# Remove package managers that are not needed at runtime
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
    /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack \
    /opt/yarn-* /usr/local/bin/yarn /usr/local/bin/yarnpkg
COPY --from=deps /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY package.json ./
USER 1000:1000
EXPOSE 3000
CMD ["node", "dist/server.js"]