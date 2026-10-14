import { defineWorkspace } from 'vitest/config'

export default defineWorkspace([
  {
    test: {
      name: 'unit',
      // Domínio puro: sem banco, sem HTTP. Aqui moram os exemplos numéricos (E1, E2...).
      include: ['src/**/*.test.ts'],
      environment: 'node',
    },
  },
  {
    test: {
      name: 'integracao',
      include: ['tests/integracao/**/*.test.ts'],
      globalSetup: ['tests/setup/global.ts'],
      setupFiles: ['tests/setup/banco-por-arquivo.ts'],
      // forks e não threads: argon2 é módulo nativo.
      pool: 'forks',
      testTimeout: 15_000,
    },
  },
])
