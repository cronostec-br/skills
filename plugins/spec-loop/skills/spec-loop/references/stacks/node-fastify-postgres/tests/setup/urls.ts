// Ajuste usuário, senha e nomes das variáveis para os que o projeto já usa.
export const ADMIN_URL =
  process.env.TEST_PG_ADMIN_URL ?? 'postgres://postgres:teste@localhost:5433/postgres'

export const PAPEL_DONO = { usuario: 'app_dono', senha: 'teste' }
export const PAPEL_APP = { usuario: 'app_aplicacao', senha: 'teste' }

// O nome do modelo leva o hash das migrations, seeds e fixture (ver global.ts):
// worktrees com migrations diferentes usam modelos diferentes e não se atrapalham.
export const PREFIXO_MODELO = 'modelo_'

export function urlDoBanco(banco: string, papel: { usuario: string; senha: string }) {
  const u = new URL(ADMIN_URL)
  u.username = papel.usuario
  u.password = papel.senha
  u.pathname = `/${banco}`
  return u.toString()
}
