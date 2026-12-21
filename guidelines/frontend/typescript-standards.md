# TypeScript Standards

## Types

- `strict` mode on; explicit types for function parameters and exported function return types.
- `type` for unions/aliases, `interface` for object shapes that may be extended.
- No `any`: use `unknown` plus a type guard.
- `as const` for literal tables (routes, query keys, enums-as-objects).
- Utility types (`Partial`, `Pick`, `Omit`, `Record`) instead of copy-pasted shapes.

```typescript
// ✅
function toItemOption(item: Item): SelectOption {
  return { value: item.id, label: item.name };
}

// ❌
function toItemOption(item: any): any { /* ... */ }
```

## API Types

- Backend shapes come from the **generated** OpenAPI types (see `api-layer.md`); never hand-write
  a duplicate of a backend type.
- Derive FE-only types from them (`Pick<Item, "id" | "name">`) instead of redefining fields.
- Avoid index signatures (`[key: string]: unknown`) on app types; list the keys you use.

## Imports

- `import type` for type-only imports.

```typescript
import type { Item } from "@/types/api";
import { useItems } from "@/hooks/useItems";
```

## React Types

- Named `XxxProps` interface per component.
- Event handlers typed: `React.ChangeEvent<HTMLInputElement>`.

## Null Safety

- Optional chaining (`?.`) and nullish coalescing (`??`); handle `null` / `undefined` explicitly.
- No non-null assertions (`!`) except right after a check the compiler cannot follow, with a
  comment.
