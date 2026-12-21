# FastAPI and API Conventions

## Routes

- Keep handlers thin: parse input, call a use case, map the result. No business logic.
- Inject the session, repositories, use cases and the current user with `Depends()`.
  Never instantiate repositories inside a handler.
- Pydantic models for every request body and response (`response_model=` on the decorator).
- Correct status codes: `201` on create, `204` on delete, `404` when the resource does not exist
  **or belongs to another user** (don't leak existence).

## Design

- RESTful, plural resource names, versioned: `/api/v1/items`, `/api/v1/items/{item_id}`.
- `GET` list / read, `POST` create, `PATCH` partial update, `DELETE` remove.
- Filters as query params (`?search=`). Add pagination before lists can grow unbounded.
- Fields owned by the server (`id`, `owner_uid`, timestamps) are never accepted from the client;
  internal fields like `owner_uid` are never returned.
- `/api/v1/health` stays unauthenticated and cheap (Cloud Run probes it).

## Errors

- Domain errors are custom exceptions (e.g. `ItemNotFound`) raised in the application layer and
  translated to `HTTPException` in the router or an exception handler.
- One error shape: `{"detail": "..."}`.
- Log where an error is handled, not where it is raised.

## OpenAPI

- The schema at `/openapi.json` is the contract with the front (`npm run api:types`).
- Give routes stable names/`operation_id`s and response models so generated types stay readable.
- A breaking change to a response shape needs the front updated in the same PR.

## Transactions

- One unit of work per request; commit/rollback handled in one place (session dependency or use
  case), never scattered across repositories.
