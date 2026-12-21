# ESLint and Formatting

Write code so `npm run lint`, `npm run typecheck` and the formatter pass unchanged.

## Arrow Body Style

Implicit return when the body is a single expression or JSX:

```tsx
// ✅
export const ItemName = ({ item }: ItemNameProps) => <Typography.Text>{item.name}</Typography.Text>;

// ❌ block with a lone return
export const ItemName = ({ item }: ItemNameProps) => {
  return <Typography.Text>{item.name}</Typography.Text>;
};
```

## Void Callbacks

When a callback only calls a void function, use a block body so the value isn't returned:

```tsx
<Button onClick={() => { setOpen(true); }} />
```

## Promises in Handlers

Props typed `() => void` (e.g. `onClick`) must not receive an async function directly
(`no-misused-promises`). Wrap it as in `async-await-patterns.md`. antd `Form` `onFinish` accepts
async handlers.

## Disables

- `eslint-disable-next-line <rule>` only when a rule conflicts with a framework or type contract.
- Always add a short comment saying why; remove it when it's no longer needed.
- Never disable a rule for a whole file to make a diff pass.

## Formatting

- Prettier owns formatting; run the format script from `front/package.json` before committing. Don't hand-format.
- Pre-commit hooks run lint and format; never bypass them with `--no-verify`.

## Scope

- Only `src/**` and root config files are linted. Generated code (OpenAPI types) and build
  output are ignored; put new code under `src/`.
