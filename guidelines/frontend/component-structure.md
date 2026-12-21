# Component and File Structure

## Layout (`front/src/`)

```
lib/            # HTTP client, Firebase init, small framework-free helpers
types/api.ts    # generated from the back's OpenAPI (never edited by hand)
context/        # app-wide providers (auth)
routes/         # router definition, protected route
hooks/          # react-query hooks per resource (useItems, useCreateItem…)
screens/
  items/        # one folder per screen: page + its own components
components/     # shared, screen-agnostic UI (e.g. app-layout/)
test/           # test setup and helpers
```

## Naming

- PascalCase for component files, matching the component: `ItemForm.tsx` exports `ItemForm`.
- camelCase for hooks and helpers: `useItems.ts` exports `useItems`.
- Tests next to the code: `ItemForm.test.tsx`.

## Imports

1. External (`react`, `antd`, `@tanstack/react-query`)
2. Internal absolute (`@/lib/...`, `@/hooks/...`, `@/screens/...`), if the alias is configured
3. Relative (only within the same folder)
4. `import type` lines

## Exports

- Named exports; no default exports (except where a tool requires one, e.g. lazy routes).
- Don't add barrel `index.ts` files unless a folder has several public entry points.

## Within a File

1. Types / props interfaces
2. Constants and pure helpers
3. Component
4. Small private subcomponents, if any

## Pages

- Keep **pages thin**: read route params, call hooks, render content components.
- Business rules belong in hooks/helpers; forms in their own component.

## Overlays

- Modals, drawers and popconfirms are declared **right after the root element** of the
  component's return, so the rest of the JSX reads in visual order.
