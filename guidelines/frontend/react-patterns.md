# React Patterns

## Components

- Function components with hooks; named exports (`export function ItemList`).
- One responsibility per component; move non-trivial logic into hooks or plain functions.
- **Keep JSX simple**: mostly markup, `.map()` and function calls. Compute classes, labels and
  conditions in variables or helpers above the `return`, not in nested ternaries inline.

## State

- **Server state** (anything from the API) lives in react-query, never copied into `useState`.
- Local UI state with `useState`; lift it only as far as needed.
- Context only for truly global concerns (auth user, theme); not for server data.
- URL state (filters, selected tab) in the router search params when it should survive reload.

## Effects

- `useEffect` only to sync with something outside React (subscriptions, timers, DOM APIs).
  Derive values during render instead of syncing state with effects.
- Data fetching goes through react-query hooks, not `useEffect` + `fetch`.
- Clean up subscriptions and timers.

## Memoization

- Don't reach for `useMemo` / `useCallback` / `React.memo` by default; plain functions and
  values are fine. Add memoization only where profiling shows a real cost.

## Errors and Loading

- Every query-driven view handles loading, error and empty states (antd `Spin`, `Result`,
  `Empty`).
- An error boundary at the app/route level catches render errors.
- Mutations show feedback (`message.success` / `message.error`) and invalidate affected queries.

## Auth

- A single auth provider exposes the Firebase user; protected routes redirect to login when
  signed out. Components never call Firebase directly for tokens (the API client does).
