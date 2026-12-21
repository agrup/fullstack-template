# Async / Await

## Prefer `async` / `await`

Use `async` functions with `try` / `catch` / `finally` over `.then().catch().finally()` chains.

```typescript
// ✅
const handleSubmit = async (values: ItemFormValues): Promise<void> => {
  try {
    await createItem.mutateAsync(values);
    message.success("Item created");
    onClose();
  } catch (error: unknown) {
    message.error(toErrorMessage(error));
  }
};

// ❌
const handleSubmit = (values: ItemFormValues) => {
  createItem.mutateAsync(values).then(onClose).catch(showError);
};
```

`.then()` / `Promise.all` / `Promise.race` are fine for short compositions.

## No Floating Promises

- Every promise is awaited, returned, or has a `.catch`. The linter enforces
  `no-floating-promises`.
- Don't hide promises with `void someAsync()`.

## Async Handlers in Sync Props

When a sync prop (`onClick`) calls something that may be async, attach a rejection handler:

```typescript
<Button
  onClick={() => {
    Promise.resolve()
      .then(() => onConfirm())
      .catch((error: unknown) => { message.error(toErrorMessage(error)); });
  }}
/>
```

`Promise.resolve().then(() => cb())` also catches **synchronous** throws from `cb`.

## Typing

- Props that may receive async handlers: `() => void | Promise<void>`.
- Catch clauses take `error: unknown`; narrow before use.

## Prefer react-query

For data loading and mutations, prefer `useQuery` / `useMutation` (with `onSuccess` / `onError`)
over hand-written async state (`loading`, `error` `useState`s).
