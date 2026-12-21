# myapp-front

Vite + React 18 + TypeScript + antd 5, TanStack Query, axios and Firebase Auth.

## Run

```bash
nvm use                      # Node 22 (.nvmrc)
npm install
cp .env.example .env        # (make install does it) values point at the local API and the Auth emulator
npm run dev                  # http://localhost:5173
```

Needs the API on `:8000` and the Firebase Auth emulator on `:9099` (`make up` and `make run` from the
repo root). On the login screen, **Create account** registers a user in the emulator; there is no
real Firebase project involved (`demo-myapp`).

## Layout

```
src/
  lib/          firebase.ts, apiClient.ts (axios + ID token), itemsApi.ts (one function per endpoint), queryClient.ts
  hooks/        useItems.ts (react-query queries/mutations), useAuth.ts
  context/      AuthContext (Firebase session)
  routes/       AppRoutes, ProtectedRoute, paths
  screens/      login/, items/ (table + create/edit modal)
  types/        api.ts (generated), items.ts (`*Raw` aliases used by the app)
  test/         vitest setup + render helper
```

## Check and test

```bash
npm run lint
npm run typecheck
npm test
npm run build
```

## API types

`src/types/api.ts` is generated from the backend's OpenAPI schema with `openapi-typescript`:

```bash
npm run api:types                              # API running on :8000
OPENAPI_URL=../back/openapi.json npm run api:types   # or from a file
npm run api:types -- --check                   # fails if api.ts is stale
```

Commit `api.ts` with the API change. Screens use the aliases in `src/types/items.ts`, so a renamed
schema only touches that file.

## Deploy

The build is a static site (`npm run build` → `dist/`). Set the `VITE_*` variables at build time
(leave `VITE_FIREBASE_AUTH_EMULATOR_HOST` empty) and publish `dist/` on any static host (Vercel,
Netlify, Firebase Hosting, a bucket + CDN). Configure the host to rewrite unknown paths to
`/index.html` (SPA routing).

A `Dockerfile` (nginx, port 8080, SPA fallback in `nginx.conf`) is included for container platforms:

```bash
docker build --build-arg VITE_API_URL=<api url> --build-arg VITE_FIREBASE_PROJECT_ID=<project> -t myapp-front .
docker run -p 8080:8080 myapp-front
```
