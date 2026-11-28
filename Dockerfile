FROM node:22-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:22-alpine
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/package.json ./
COPY --from=builder /app/files ./files
ENV NODE_ENV=production
ENV DATA_DIR=/data
ENV FILES_DIR=/data/files
ENV PUBLIC_DIR=dist/public
ENV TELNET_PORT=2323
EXPOSE 8080 2323
CMD ["sh", "-c", "HTTP_PORT=${PORT:-8080} TELNET_PORT=${TELNET_PORT:-2323} exec node dist/server/main.js"]
