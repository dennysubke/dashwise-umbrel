FROM node:22-alpine@sha256:83d923b3c7447fd998cbada9d918d67f64efc7375a104f4ce681f0e8cd496400 AS base
ENV NEXT_TELEMETRY_DISABLED=1 NEXT_PUBLIC_PB_URL=http://pocketbase:8090 NEXT_PUBLIC_APP_URL=http://dashwise:3000 NEXT_PUBLIC_JOBS_URL=http://jobs:3001
WORKDIR /app
FROM base AS build
COPY source/ .
COPY defaults.cjs ./
RUN node defaults.cjs
RUN npm install --ignore-scripts --package-lock-only --save-exact --no-fund --no-audit next@16.5.3 react@19.2.9 react-dom@19.2.9 && npm ci --no-fund --no-audit && mv jobs /jobs && npm run build && mv /jobs jobs
RUN cd jobs && npm ci --no-fund --no-audit
FROM base AS tools
ARG TARGETARCH
COPY fetch.sh /fetch.sh
RUN apk add --no-cache curl unzip && sh /fetch.sh
FROM base
LABEL org.opencontainers.image.source="https://github.com/dennysubke/dashwise-umbrel" org.opencontainers.image.version="0.5" org.opencontainers.image.licenses="GPL-3.0-only AND MIT AND CC-BY-4.0"
COPY --from=build /app /app
COPY --from=tools /app/ /app/bin/
COPY start.sh /usr/local/bin/dashwise
COPY README.md /app/BUILD-NOTES.md
RUN mkdir -p /app/pb_data /app/.next/cache && chown node:node /app/pb_data /app/.next/cache && chmod 755 /usr/local/bin/dashwise /app/bin/pocketbase /app/bin/shoutrrr
ENV PATH=/app/bin:$PATH NODE_ENV=production
USER node
ENTRYPOINT ["dashwise"]
CMD ["web"]
