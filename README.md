# Skills da Cronostec

Catálogo (marketplace) de plugins com as skills que a Cronostec usa para desenvolver com agentes. Cada plugin fica na sua própria pasta dentro de `plugins/`.

## Plugins

| Plugin | O que traz |
| --- | --- |
| [`spec-loop`](plugins/spec-loop) | Método spec-loop: desenvolvimento orientado a specs, em loop, para projetos em que a maior parte do código é escrita por agente. Skills `spec-loop`, `spec-loop-entrevista` e `spec-loop-esteira`. |

## Instalação

### Claude Code

```
/plugin marketplace add cronostec-br/skills
/plugin install spec-loop@cronostec
```

Para receber as atualizações:

```
/plugin marketplace update cronostec
```

### Claude (app e Cowork)

Em **Customize > Plugins**, clique em **Add > Add marketplace > Add from a repository**, informe `cronostec-br/skills` e instale o plugin que quiser.

Tenha só uma cópia de cada skill instalada. Se você já tinha alguma dessas skills solta na sua conta ou na pasta de usuário, remova antes de instalar o plugin.

## Estrutura

```
.claude-plugin/marketplace.json     catálogo com a lista de plugins
plugins/
  spec-loop/
    .claude-plugin/plugin.json      manifesto do plugin
    skills/
      spec-loop/
      spec-loop-entrevista/
      spec-loop-esteira/
```

## Adicionando um plugin novo

1. Crie `plugins/<nome>/.claude-plugin/plugin.json` e coloque as skills em `plugins/<nome>/skills/<skill>/SKILL.md`.
2. Adicione o plugin na lista `plugins` de `.claude-plugin/marketplace.json`, com `"source": "./plugins/<nome>"`.

## Publicando uma nova versão

1. Altere as skills e registre a mudança no `CHANGELOG.md` da skill.
2. Suba o campo `version` no `plugin.json` do plugin e na entrada dele em `marketplace.json`.
3. Commit e push. Quem já instalou recebe a versão nova ao atualizar o marketplace.

## Desenvolvimento local

Para testar um plugin direto da pasta, sem instalar:

```
claude --plugin-dir ./plugins/spec-loop
```

## Licença

[MIT](LICENSE).
