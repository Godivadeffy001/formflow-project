
FROM node:22-alpine AS build

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY tsconfig.json ./
COPY src ./src

RUN npm run build

FROM node:22-alpine AS production

WORKDIR /app

ARG APP_VERSION=dev
ARG GIT_SHA=local

ENV NODE_ENV=production
ENV APP_VERSION=${APP_VERSION}
ENV GIT_SHA=${GIT_SHA}

COPY package*.json ./
RUN npm ci --omit=dev && npm cache clean --force

COPY --from=build /app/dist ./dist

RUN chown -R node:node /app

USER node

EXPOSE 3000

CMD ["node", "dist/index.js"]

