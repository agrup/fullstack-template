# Auth (Firebase ID tokens)

- The front signs in with Firebase Auth and sends `Authorization: Bearer <ID token>`.
- The back verifies it with `firebase_admin.auth.verify_id_token` (`back/src/core/security.py`),
  exposed through one `get_current_user` dependency (`api/v1/dependencies/auth.py`); routes depend
  on it and never parse headers themselves.
- Missing or invalid token → `401 {"detail": "Invalid or missing token"}`.
- Locally, set `FIREBASE_AUTH_EMULATOR_HOST=localhost:9099` and `FIREBASE_PROJECT_ID=demo-myapp`
  (the `demo-` prefix needs no real project); the Admin SDK then trusts emulator tokens.
- In the cloud, leave `FIREBASE_AUTH_EMULATOR_HOST` empty; never enable it in stage/production.
- Tests override the dependency (`app.dependency_overrides[get_current_user] = ...`) with a fixed
  user; add a few tests that hit the real dependency to cover the 401 paths.
