import pg from 'pg'
import { ADMIN_URL, PAPEL_APP, PAPEL_DONO, urlDoBanco } from './urls'

// Cada arquivo de teste ganha um banco próprio, clonado do modelo.
// Clonar leva milissegundos; migrar leva segundos. Por isso nunca se migra aqui.
const nome = `${process.env.TEST_PREFIXO_CLONE}${process.env.VITEST_POOL_ID ?? 0}_${process.pid}_${Date.now()}`

const admin = new pg.Client({ connectionString: ADMIN_URL })
await admin.connect()
// Serializa as clonagens: workers clonando o mesmo modelo ao mesmo tempo dão erro de concorrência.
await admin.query('SELECT pg_advisory_lock(4242)')
try {
  await admin.query(
    `CREATE DATABASE "${nome}" TEMPLATE ${process.env.TEST_BANCO_MODELO} OWNER ${PAPEL_DONO.usuario}`,
  )
} finally {
  await admin.query('SELECT pg_advisory_unlock(4242)')
  await admin.end()
}

// Precisa vir antes de qualquer import do app: o pool do pg e o Sequelize leem isso ao carregar.
process.env.DATABASE_URL = urlDoBanco(nome, PAPEL_APP)
process.env.DATABASE_OWNER_URL = urlDoBanco(nome, PAPEL_DONO)
process.env.STORAGE_DRIVER = 'memoria'
