# Static build served by nginx. Vite inlines VITE_* at build time, so pass them as build args:
#   docker build --build-arg VITE_API_URL=https://api.example.com --build-arg VITE_FIREBASE_PROJECT_ID=... -t myapp-front .

# ── Build ────────────────────────────────────────────────────────────────────
FROM node:22-alpine AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

ARG VITE_API_URL=http://localhost:8000
ARG VITE_FIREBASE_API_KEY=fake-api-key
ARG VITE_FIREBASE_AUTH_DOMAIN=localhost
ARG VITE_FIREBASE_PROJECT_ID=demo-myapp
ARG VITE_FIREBASE_AUTH_EMULATOR_HOST=
ENV VITE_API_URL=$VITE_API_URL \
    VITE_FIREBASE_API_KEY=$VITE_FIREBASE_API_KEY \
    VITE_FIREBASE_AUTH_DOMAIN=$VITE_FIREBASE_AUTH_DOMAIN \
    VITE_FIREBASE_PROJECT_ID=$VITE_FIREBASE_PROJECT_ID \
    VITE_FIREBASE_AUTH_EMULATOR_HOST=$VITE_FIREBASE_AUTH_EMULATOR_HOST

COPY . .
RUN npm run build

# ── Serve ────────────────────────────────────────────────────────────────────
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
