# AUDIT_GIT: Auditoria de repositórios em `~/github`

Gerado em 2026-10-17. Auditoria **passiva** (somente `git status`, `git log`, `git rev-list`, `git for-each-ref`). Nenhum commit, push, fetch ou alteração foi feito em nenhum repositório.

Escopo: 30 repositórios Git encontrados recursivamente (excluindo `~/github/dotfiles`). Obs.: `~/github/.git` existe, mas está vazio e não é um repositório válido, então foi ignorado.

## [PENDÊNCIAS CRÍTICAS: ARQUIVOS NÃO COMMITADOS]

| Repositório | Branch | Alterações | Detalhe |
|---|---|---|---|
| `waymouse` | `feat/02b-shake-session-runtime` | **41** (31 modificados, 10 untracked) | Trabalho em andamento em `src/backends/*`, `src/core/*`, `CMakeLists.txt`, docs |
| `borntofly-co/born-to-fly` | `main` (**43 commits atrás** de `origin/main`) | **307** (297 deletados, 7 modificados, 3 untracked) | Deleções em massa em `.agents/skills/**`. Verifique se são intencionais **antes** de qualquer `git pull` ou `git checkout .` |
| `poo` | `main` | **8** (2 modificados, 6 untracked) | `.gitignore`, `README.md` modificados; `GUIA_POO.md`, `docs/`, `lista_1/`, `lista_2/`, `listas/`, `.vscode/` untracked |
| `monitor-layout` | `feat/monitor-cli` | **4** modificados | `bin/monitor`, `docs/modules/monitor-cli.md`, `docs/operations.md`, `tests/monitor-test.sh` |
| `borntofly-co/born-to-fly/.ai/worktrees/admin-preview-runtime` | `fix/admin-preview-runtime` | 6 (3 deletados, 2 modificados, 1 untracked) | `AGENTS.md`, `CLAUDE.md`, `.github/workflows/update.yaml` deletados; `docs/index.md`, `scripts/verify-doc-coverage.py` modificados; `docs/contributing.md` untracked |
| `borntofly-co/born-to-fly/.ai/worktrees/medusa-admin-static-build` | `fix/medusa-admin-static-build` | 6 | Mesmo padrão do worktree acima |
| `borntofly-co/born-to-fly/.ai/worktrees/medusa-dtc` | `replatform/medusa-dtc` | 6 | Mesmo padrão |
| `borntofly-co/born-to-fly/.ai/worktrees/store-visual-merchandising` | `feat/store-visual-merchandising` | 6 | Mesmo padrão |
| `borntofly-co/born-to-fly/.ai/worktrees/store-visual-rollout` | `docs/store-visual-rollout` | 6 | Mesmo padrão |
| `AED2` | `main` | 1 untracked | `judge/AP09/` |
| `supervised-learning-burnout-study` | `main` | 2 modificados | Apenas `src/__pycache__/*.pyc` (bytecode versionado por engano; considere `git rm --cached` + `.gitignore`) |

> Os 5 worktrees em `born-to-fly/.ai/worktrees/` mostram o **mesmo conjunto** de 6 alterações. Isso sugere um efeito colateral comum (arquivos de configuração de agentes/CI removidos ou alterados em todos ao mesmo tempo), e não 5 trabalhos distintos.

## [COMMITS LOCAIS NÃO SINCRONIZADOS COM REMOTE]

Nenhum repositório com upstream configurado tem commits locais à frente (`git rev-list HEAD...@{u}` = 0 à frente em todos). Os pontos abaixo são riscos de perda de trabalho por falta de remote ou upstream:

| Repositório | Branch | Situação | Risco |
|---|---|---|---|
| `monitor-layout` | `feat/monitor-cli` | **Sem remote configurado e sem upstream.** 1 commit local (`2e3f63d feat: add monitor layout CLI`) existe só nesta máquina | **ALTO**. Crie um repositório remoto e dê push, ou o commit se perde junto com o disco |
| `borntofly-co/born-to-fly` | `main` | 0 à frente, **43 commits atrás** de `origin/main` | Médio. Está desatualizado, e há 307 alterações locais pendentes (ver seção anterior) |
| `ai-memory` | `chore/bootstrap` | Branch local **sem upstream**; 0 commits exclusivos (já contida em `origin/chore/reset-content`) | Baixo |
| `ai-workstation` | `chore/bootstrap` | Branch local **sem upstream**; 0 commits exclusivos (contida em `origin/chore/reset-content`) | Baixo |
| `calculo-numerico` | `chore/consolidate-atv-3` | Branch local sem upstream; 0 commits exclusivos (contida em `origin/main`) | Baixo. Pode ser apagada |
| `poo` | `feat/add-pedido-lancamento` | Branch local sem upstream; 0 commits exclusivos (contida em `origin/main`) | Baixo. Pode ser apagada |
| `waymouse` | `staging` | Branch local sem upstream; 0 commits exclusivos (contida em `origin/feat/02b-shake-session-runtime`) | Baixo |
| `born-to-fly/.ai/worktrees/medusa-admin-static-build` | `fix/medusa-admin-static-build` | Upstream remoto **removido (`[gone]`)**. HEAD `f142db8` está contido em `origin/fix/admin-preview-runtime` | Baixo. Provavelmente já integrado |
| `born-to-fly/.ai/worktrees/medusa-dtc` | `replatform/medusa-dtc` | Upstream **`[gone]`**. HEAD `4ad2170` está contido em `origin/feat/store-visual-merchandising` | Baixo |
| `born-to-fly/.ai/worktrees/store-visual-rollout` | `docs/store-visual-rollout` | Upstream **`[gone]`**. HEAD `50c810a` está contido em `origin/fix/admin-preview-runtime` | Baixo |

Os checkouts em `HEAD` destacado (sem branch) não têm commits locais próprios. São dependências do CMake (`_deps`) e foram ignorados nesta seção:
`tether/build/release/_deps/{googletest-src,json-src}` e `waymouse/build/_deps/{json-src,toml11-src,toml11-src/docs/themes/hugo-book,toml11-src/tests/extlib/doctest,toml11-src/tests/extlib/json}`.

## [REPOSITÓRIOS LIMPOS E SINCRONIZADOS]

Working tree limpa e sem divergência com o upstream (0 à frente, 0 atrás):

- `ai-memory` (`main`; a branch local `chore/bootstrap` consta acima)
- `ai-workstation` (`main`; a branch local `chore/bootstrap` consta acima)
- `calculo-numerico` (`main`; a branch local `chore/consolidate-atv-3` consta acima)
- `calculo-numerico/aula` (`main`)
- `hydro_check` (`main`)
- `hypr-kdeconnect-fix` (`master`)
- `skills` (`main`)
- `tether` (`main`)
- `wallpapers` (`main`)
- `Water-Allocation-Optimization` (`main`)

Dependências em `HEAD` destacado e limpas (sem ação necessária): `tether/build/release/_deps/googletest-src`, `tether/build/release/_deps/json-src`, `waymouse/build/_deps/json-src`, `waymouse/build/_deps/toml11-src` e seus submódulos `docs/themes/hugo-book`, `tests/extlib/doctest` e `tests/extlib/json`.
