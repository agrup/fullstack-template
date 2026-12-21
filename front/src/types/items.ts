// Backend contract aliases. `*Raw` = exactly what the API sends/accepts (generated in `./api.ts`).
// Screens import these names, so a regenerated `api.ts` only needs this file touched if a schema is renamed.
import type { components } from "./api";

export type ItemRaw = components["schemas"]["ItemResponse"];
export type ItemCreateRaw = components["schemas"]["ItemCreate"];
export type ItemPatchRaw = components["schemas"]["ItemPatch"];
export type MeRaw = components["schemas"]["MeResponse"];
