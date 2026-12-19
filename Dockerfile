FROM oven/bun:1@sha256:01967713f1169462f5d7a800801b3371a1061262bb44b9425a9049cee5d8eed8 AS builder

ARG VERSION
ARG COMMIT

WORKDIR /app
COPY . .

ENV APP_VERSION=${VERSION} \
    APP_COMMIT=${COMMIT}

RUN bun install --frozen-lockfile && \
    bun run build

FROM ghcr.io/static-web-server/static-web-server:2@sha256:9816c7236b4ff2b591f0866870943efd56887803bf6fd4e7d7195790933b58d9 AS runner

ENV SERVER_COMPRESSION_LEVEL=fastest \
    SERVER_FALLBACK_PAGE=index.html \
    SERVER_ERROR_PAGE_404=index.html \
    SERVER_HEALTH=true \
    SERVER_LOG_FORWARDED_FOR=true \
    SERVER_LOG_REMOTE_ADDRESS=true \
    SERVER_PORT=8080

COPY --from=builder /app/dist /public
