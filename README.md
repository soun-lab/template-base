# Template Base

<!-- template:inicio -->

> **Template genérico da SoUnLab** para ferramentas, scripts e jogos (enquanto a engine não é definida). Para app use o `soun-lab/template-app-expo`; para API, o `soun-lab/template-api-dotnet`. Este bloco some quando o init roda.
>
> **Criar um repositório novo:**
>
> 1. No GitHub, **Use this template → Create a new repository** na org `soun-lab` (privado ou público).
> 2. Clone e, na raiz, rode `bash scripts/init.sh` (no Windows, pelo Git Bash). Ele pergunta o nome do repositório, o título, a descrição em uma frase e o dono do código. Depois troca os marcadores e apaga o que é só do template (o próprio script e a workflow `template.yml`).
> 3. Commit e push no `main`; crie o `develop` a partir dele (`git push origin main:develop`).
> 4. Quando houver código, preencha `install`, `lint` e `test` no `ci.yml` e a tabela de comandos abaixo.
>
> **O que já vem:** README e `AGENTS.md`/`CLAUDE.md` no padrão; `.editorconfig`, `.gitattributes` (LF) e `.gitignore` base; CI pelo `base-ci` de `soun-lab/workflows@v1` (shellcheck e actionlint sempre); CODEOWNERS e Dependabot das actions. PR template e issue forms vêm da org (`soun-lab/.github`).
>
> **Manter o template:** PR para o `main`. O CI roda o `base-ci` no próprio template e um repositório novo gerado pelo init numa cópia (`template.yml`), em Linux, macOS e Windows: nenhum marcador pode sobrar e as workflows geradas têm que passar no actionlint. Marcadores: `template-base`, `Template Base` e `Descrição do projeto em uma frase.`

<!-- template:fim -->

Descrição do projeto em uma frase.

## Rodar local

| Comando | O que faz                                                                |
| ------- | ------------------------------------------------------------------------ |
| —       | Preencha quando o projeto tiver código (instalar, rodar, lint e testes). |

Variáveis locais ficam em `.env` (fora do Git); deixe um `.env.example` só com os nomes.

## Branches

```
feature/FT-NN_descricao ──PR──► develop ──PR──► main
```

- `feature/FT-<n>_descricao` a partir do `develop`, com o código do card do Kanban.
- `develop` junta as features; `main` é o que está pronto. Nos dois, só entra por PR com o CI verde.
- Commits em Conventional Commits. Detalhes no `CONTRIBUTING.md` da org (`soun-lab/.github`).

## CI (GitHub Actions)

| Workflow | Gatilho                                     | O que faz                                                                                                                       |
| -------- | ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| `ci.yml` | PR para `develop` ou `main`, push no `main` | `base-ci` de [`soun-lab/workflows`](https://github.com/soun-lab/workflows) (`@v1`): instalação, lint e testes quando configurados; shellcheck e actionlint sempre |

## Variáveis e secrets do repositório

Nenhum por enquanto. Quando precisar, cadastre com `scripts/cadastrar-secrets.sh` do `soun-lab/.github` (pede cada valor sem mostrar na tela) e liste aqui só os nomes:

| Nome | Tipo | Para quê |
| ---- | ---- | -------- |
| —    | —    | —        |
