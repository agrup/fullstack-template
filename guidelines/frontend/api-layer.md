# API Layer

## Types Come From the Backend

- `make api-types` (`npm run api:types`) generates `front/src/types/api.ts` from the back's
  `/openapi.json`. Commit the generated file; never edit it by hand.
- Regenerate in the same PR as any backend response change. CI should fail if they drift.
- Re-export the shapes you use under readable names (`export type Item = components["schemas"]["Item"]`).

## One HTTP Client

- A single client in `src/lib/` builds URLs from `VITE_API_URL`, attaches
  `Authorization: Bearer <Firebase ID token>` and turns non-2xx responses into a typed `ApiError`
  (with `status` and `detail`).
- Components and hooks never call `fetch` directly and never hardcode `/api/v1/...` paths
  outside the API layer.
- On `401`, the client signs out / redirects to login in one place.

## react-query Hooks per Resource (`src/hooks/`)

```typescript
export const itemKeys = {
  all: ["items"] as const,
  list: (search: string) => [...itemKeys.all, "list", search] as const,
  detail: (id: number) => [...itemKeys.all, "detail", id] as const,
};

export function useItems(search: string) {
  return useQuery({ queryKey: itemKeys.list(search), queryFn: () => listItems(search) });
}
```

- Query keys come from a per-resource key factory, never inline string arrays.
- Mutations invalidate (or update) the keys they affect in `onSuccess`.

## Mapping

- Use API types directly when they fit the UI. Add a mapper only when the UI needs a different
  shape (dates as `Date`, combined fields), and give it an explicit return type.
- Keep presentation flags (which buttons show, colors) out of API types and mocks; derive them in
  components or helpers.

## Mocks

- Test mocks mirror the real response shape (typed with the generated types).
