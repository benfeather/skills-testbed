import { defineConfig } from 'vitest/config'

export default defineConfig({
  test: {
    include: ['tools/**/*.test.ts'],
    // The tests are pure functions and small files, so one worker is faster than starting more
    maxWorkers: 1,
    slowTestThreshold: 100,
    testTimeout: 1000,
  },
})
