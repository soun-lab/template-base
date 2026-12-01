# Template Base

Descrição do projeto em uma frase. Ver o README para como rodar, branches e CI.

## Convenções do repositório

- Sempre responder em português do Brasil.
- Fluxo: `feature/FT-<n>_descricao` → `develop` → `main`. Nunca commitar direto em `develop` ou `main`; tudo entra por PR com o CI verde.
- Commits em Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`, `test:`, `ci:`).
- Nenhuma chave, token ou valor de secret em arquivo. Segredos ficam nos secrets do repositório (cadastrados com `scripts/cadastrar-secrets.sh` do `soun-lab/.github`) e, local, em `.env` fora do Git.
- Scripts `.sh` passam no shellcheck; workflows passam no actionlint (os dois rodam no CI).
- Comando novo de instalação, lint ou testes: registre no `ci.yml` (`install`, `lint`, `test`) e na tabela de comandos do README.
- Antes de dizer que terminou: rode o lint e os testes do projeto, se houver.
