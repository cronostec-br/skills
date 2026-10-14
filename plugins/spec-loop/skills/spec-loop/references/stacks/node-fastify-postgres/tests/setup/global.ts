import { createHash, randomBytes } from 'node:crypto'
import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs'
import { join } from 'node:path'
import { execSync } from 'node:child_process'
import pg from 'pg'
import { ADMIN_URL, PAPEL_APP, PAPEL_DONO, PREFIXO_MODELO, urlDoBanco } from './urls'

// Se qualquer arquivo daqui mudar, o banco modelo é refeito. Fora isso, nunca.
const ENTRADAS_DO_MODELO = ['src/db/migrations', 'src/db/seeders', 'tests/fixtures']

function hashDasEntradas(): string {
  const h = createHash('sha256')
  const visitar = (p: string) => {
    if (!existsSync(p)) return
    if (statSync(p).isDirectory()) for (const f of readdirSync(p).sort()) visitar(join(p, f))
    else h.update(p).update(readFileSync(p))
  }
  ENTRADAS_DO_MODELO.forEach(visitar)
  return h.digest('hex').slice(0, 16)
}

async function garantirPapeis(admin: pg.Client) {
  for (const p of [PAPEL_DONO, PAPEL_APP]) {
    await admin.query(`
      DO $$ BEGIN
        IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '${p.usuario}') THEN
          CREATE ROLE ${p.usuario} LOGIN PASSWORD '${p.senha}';
        END IF;
      END $$`)
  }
}

export default async function setup() {
  const admin = new pg.Client({ connectionString: ADMIN_URL })
  await admin.connect()
  await garantirPapeis(admin)

  const hash = hashDasEntradas()
  const modelo = `${PREFIXO_MODELO}${hash}`

  // Trava: duas execuções em paralelo (worktrees) não constroem o mesmo modelo ao mesmo tempo.
  await admin.query('SELECT pg_advisory_lock(4241)')
  try {
    const { rowCount } = await admin.query('SELECT 1 FROM pg_database WHERE datname = $1', [modelo])
    if (!rowCount) {
      console.log(`[testes] migration, seed ou fixture mudou: construindo ${modelo}`)
      // Constrói com nome provisório e só renomeia no fim: uma execução interrompida
      // no meio nunca deixa um modelo incompleto com o nome definitivo.
      const provisorio = `${modelo}_construindo`
      await admin.query(`DROP DATABASE IF EXISTS ${provisorio} WITH (FORCE)`)
      await admin.query(`CREATE DATABASE ${provisorio} OWNER ${PAPEL_DONO.usuario}`)
      // Use os scripts reais do projeto. A fixture é o dado real anonimizado.
      execSync('npm run db:migrate && npm run db:seed && npm run db:fixture', {
        stdio: 'inherit',
        env: {
          ...process.env,
          DATABASE_OWNER_URL: urlDoBanco(provisorio, PAPEL_DONO),
          DATABASE_URL: urlDoBanco(provisorio, PAPEL_APP),
        },
      })
      await admin.query(`ALTER DATABASE ${provisorio} RENAME TO ${modelo}`)
    }
  } finally {
    await admin.query('SELECT pg_advisory_unlock(4241)')
  }

  // Prefixo único desta execução: a limpeza só remove os clones dela.
  const execucao = randomBytes(3).toString('hex')
  process.env.TEST_BANCO_MODELO = modelo
  process.env.TEST_PREFIXO_CLONE = `t_${execucao}_`
  await admin.end()

  // Ao final, remove só os clones desta execução. Os modelos ficam para as próximas.
  return async () => {
    const a = new pg.Client({ connectionString: ADMIN_URL })
    await a.connect()
    const { rows } = await a.query('SELECT datname FROM pg_database WHERE starts_with(datname, $1)', [
      process.env.TEST_PREFIXO_CLONE,
    ])
    for (const r of rows) await a.query(`DROP DATABASE "${r.datname}" WITH (FORCE)`)
    await a.end()
  }
}
