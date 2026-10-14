import Fastify, { type FastifyPluginAsync } from 'fastify'
import {
  serializerCompiler,
  validatorCompiler,
  type ZodTypeProvider,
} from 'fastify-type-provider-zod'

/**
 * Sobe só os plugins da área testada, e não o app inteiro.
 * Armadilha: se o teste importar o app completo, o `vitest --changed` conclui que todo
 * teste depende de toda rota, e qualquer mudança dispara a suíte inteira.
 */
export async function criarAppTeste(...plugins: FastifyPluginAsync[]) {
  const app = Fastify({ logger: false }).withTypeProvider<ZodTypeProvider>()
  app.setValidatorCompiler(validatorCompiler)
  app.setSerializerCompiler(serializerCompiler)
  // Registre aqui só o transversal mínimo (autenticação, tratamento de erro).
  for (const plugin of plugins) await app.register(plugin)
  await app.ready()
  return app // use app.inject(): sem porta, sem rede
}
