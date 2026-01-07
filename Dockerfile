FROM node:20.11-alpine AS source

RUN apk add --no-cache git

WORKDIR /app

ARG NUVIO_REPO=https://github.com/tapframe/NuvioStreamsAddon.git
ARG NUVIO_REF=master

RUN git clone --filter=blob:none "$NUVIO_REPO" . \
	&& git checkout "$NUVIO_REF"

FROM node:20.11-alpine AS deps

WORKDIR /app

COPY --from=source /app/package*.json ./
RUN if [ -f package-lock.json ]; then \
	npm ci --omit=dev || npm install --omit=dev; \
	else npm install --omit=dev; \
fi \
	&& npm cache clean --force

FROM node:20.11-alpine AS runner

WORKDIR /app
ENV NODE_ENV=production
ENV PORT=7000

COPY --chown=node:node --from=deps /app/node_modules ./node_modules
COPY --chown=node:node --from=source /app .

RUN mkdir -p /app/.streams_cache && chown -R node:node /app

USER node

EXPOSE 7000

CMD ["npm", "start"]