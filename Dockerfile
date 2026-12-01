FROM node:22-alpine
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force

COPY src/ src/

ENV NODE_ENV=production \
    NODE_OPTIONS="--max-old-space-size=256" \
    STATE_PATH=/data/state.json
RUN mkdir -p /data
VOLUME /data
EXPOSE 4733

HEALTHCHECK --interval=60s --timeout=5s --start-period=10s \
  CMD wget -qO- "http://127.0.0.1:${PORT:-4733}/healthz" || exit 1

# --env-file-if-exists so the container works with plain env vars when no .env is mounted.
CMD ["node", "--env-file-if-exists=.env", "src/index.js", "--loop"]
