// Vitest global setup: jest-dom matchers, DOM cleanup and the browser APIs jsdom lacks.
import "@testing-library/jest-dom/vitest";
import { cleanup } from "@testing-library/react";
import { afterEach, vi } from "vitest";

// The suite must run on a fresh clone with no `.env` (CI): the Firebase client is built at import time.
// These placeholders fill only what the environment does not provide.
const TEST_ENV_DEFAULTS: Record<string, string> = {
  VITE_API_URL: "http://localhost:8000",
  VITE_FIREBASE_API_KEY: "fake-api-key",
  VITE_FIREBASE_AUTH_DOMAIN: "localhost",
  VITE_FIREBASE_PROJECT_ID: "demo-myapp",
};
for (const [name, value] of Object.entries(TEST_ENV_DEFAULTS)) {
  if (!import.meta.env[name]) vi.stubEnv(name, value);
}

// Node >= 25 ships empty `localStorage`/`sessionStorage` globals that shadow jsdom's. Replace them
// with an in-memory Storage whenever the one in place is not usable.
class MemoryStorage implements Storage {
  private readonly store = new Map<string, string>();
  get length(): number {
    return this.store.size;
  }
  clear(): void {
    this.store.clear();
  }
  getItem(key: string): string | null {
    return this.store.get(key) ?? null;
  }
  key(index: number): string | null {
    return [...this.store.keys()][index] ?? null;
  }
  removeItem(key: string): void {
    this.store.delete(key);
  }
  setItem(key: string, value: string): void {
    this.store.set(key, String(value));
  }
}
for (const name of ["localStorage", "sessionStorage"] as const) {
  const current = (globalThis as Record<string, unknown>)[name] as Storage | undefined;
  if (current && typeof current.getItem === "function") continue;
  const storage = new MemoryStorage();
  Object.defineProperty(globalThis, name, { configurable: true, writable: true, value: storage });
  Object.defineProperty(window, name, { configurable: true, writable: true, value: storage });
}

// jsdom has no matchMedia, and antd's responsive hooks (Table, Grid, Modal) call it on mount.
Object.defineProperty(window, "matchMedia", {
  writable: true,
  configurable: true,
  value: (query: string): MediaQueryList =>
    ({
      matches: false,
      media: query,
      onchange: null,
      addListener: () => {},
      removeListener: () => {},
      addEventListener: () => {},
      removeEventListener: () => {},
      dispatchEvent: () => false,
    }) as unknown as MediaQueryList,
});

// jsdom does not implement pseudo-element styles; antd measures the scrollbar with one and logs
// "Not implemented" on every Table/Modal. Ignore the pseudo-element argument.
const computeStyle = window.getComputedStyle.bind(window);
window.getComputedStyle = (element: Element) => computeStyle(element);

afterEach(() => {
  cleanup();
});
