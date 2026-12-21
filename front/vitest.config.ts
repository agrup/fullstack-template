import { defineConfig } from 'vitest/config'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  test: {
    environment: 'jsdom',
    globals: true,
    // Rendering antd Modals/Tables in jsdom is slow; parallel workers on a busy machine can push a
    // test past Vitest's 5s default without anything being wrong.
    testTimeout: 30_000,
    setupFiles: ['./src/test/setup.ts'],
    exclude: ['node_modules/**', 'dist/**'],
    // A mockResolvedValueOnce left unconsumed by a failing test must not leak into the next one.
    mockReset: true,
  },
})
