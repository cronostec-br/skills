# Adotar o método num projeto que já tem código

Não documente o passado. O objetivo é que a **próxima** mudança já seja uma fatia, com o mínimo de documento para isso ser possível.

## Ordem

1. **`AGENTS.md` primeiro.** É o freio, e vale para o código que vier amanhã. Junto, garantir `lint`, `typecheck` e `test` rodando no pull request, mesmo que a cobertura seja baixa.

2. **`dominio.md` extraído do que existe**, só das áreas que a próxima versão vai tocar. Leia o código e o banco e escreva os termos como o negócio fala, não como a tabela se chama. Onde o código usa nome diferente, registre na seção "Termos legados". Onde há dois nomes para a mesma coisa, escolha um e marque o outro como proibido.

3. **Invariantes que o código já respeita** entram numeradas, com o prefixo da funcionalidade que está sendo especificada (ver "Identificadores" no `SKILL.md`). As que deveria respeitar e não respeita também entram, com uma fatia de correção no escopo.

4. **Escopo só da próxima versão.** Não do que já foi feito. O `escopo.md` fica com o recorte da versão; a próxima mudança ganha o seu `docs/escopo/<prefixo>-<nome>.md`.

5. **ADR retroativa só para decisão que alguém pode querer reverter** (banco, framework, forma de autenticação). Data de hoje, contexto dizendo que é registro de decisão anterior. O resto não precisa.

6. **Próxima mudança já como fatia**, com spec completa e verificação em sessão limpa.

## Código legado e domínio divergentes

O `dominio.md` descreve o modelo correto. O código legado é mapeado em "Termos legados" e renomeado quando a área for tocada por uma fatia, nunca numa refatoração grande separada. Fatia nova nunca cria código com o nome legado.

## Sinal de que a adoção funcionou

Depois de três fatias, o agente não criou nenhuma tabela ou classe que duplica algo existente.
