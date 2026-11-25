# MEMORY.md — Trilha de decisões do grupo

Uma linha por decisão: data, autor e o que foi decidido e por quê. Atualizar ao fim de toda sessão e fazer commit.

## 2026-11-25
- [LEARN] Repositório criado com a estrutura do enunciado.
- [LEARN] Divisão: Eduardo = Q1, Q4 e dados/código da Q5 (e representante na entrega); Henrique = Q2, Q3 e estratégia/texto/revisões da Q5. Cada um revisa as questões do outro.
- [LEARN] Tema e método da Q5: **ainda não definidos**.
- [LEARN] (Eduardo) `.gitignore` revisado: cumpre o enunciado (`input/` e `tmp/` fora do git) e o histórico está limpo, sem dados nem credenciais. Ajustes opcionais pendentes: `*.rds`, `*.rda`, `*.dta` e `*.parquet` como rede de segurança; `.httr-oauth`; exceção `!.claude/settings.json` se adotarmos a pasta `.claude/` do Manual; tirar `*.Rproj.user`, que é redundante.
- [LEARN] (Eduardo) BigQuery: um único projeto no Google Cloud para a dupla, seguindo o `guia_github_gcloud.pdf` (passos C1 a C3), com o Henrique nos papéis "Usuário do BigQuery" e "Usuário de jobs do BigQuery". Os dois usam o mesmo `BQ_BILLING_ID`, salvo no `.Renviron` do projeto (fora do git); cada um faz login com a própria conta Google.
- [LEARN] (Eduardo) A cota de 1 TB/mês é dividida: antes de rodar, trocar o `SELECT *` da Q2 por colunas nomeadas (conferidas no dicionário) e pôr `if (!file.exists(...))` nas consultas da Q3 e da Q4. `tmp/` não vai para o git: quem baixar pode mandar os `.rds` pelo Drive, mas o `_master.R` precisa rodar do zero num clone limpo em 04–05/12.
- [LEARN] (Eduardo) O commit sai no nome do `git config` da máquina. Quem commitar do computador do outro ajusta `user.name` e `user.email` só no repositório, sem `--global`.
- [LEARN] Ambiente checado: o token do GitHub já funciona no R (`gitcreds`/`gh` como d1001, sem `GITHUB_PAT`), o BigQuery autentica e consulta, e o LaTeX está completo. Faltam no R: pacman, here, marginaleffects, car, pwr, MatchIt, cobalt, DoubleML, mlr3, mlr3learners e ranger (todos instalam no R 4.2.2).
- [LEARN] Nesta máquina o `BQ_BILLING_ID` está no `~/.Renviron` do usuário, não no `.Renviron` do projeto.
- [LEARN] Os professores não recebem acesso ao Google Cloud: quem reproduz usa o próprio `BQ_BILLING_ID` (explicar no README). Para o link do repositório privado abrir, convidar os professores como colaboradores no GitHub; confirmar os usuários deles antes de 06/12.
- [LEARN] (Henrique) Máquina do Henrique (Windows, R 4.5.0): o push para `d1001/microeconometria-trabalho` funciona pelo Git Credential Manager; o `gh` não está logado, mas não faz falta. O clone com histórico fica em `Econometria & Estatística/microeconometria-trabalho/`; a cópia em `06_Trabalho/` não tem commits.
- [LEARN] (Henrique) Pendente na máquina do Henrique: pôr o `BQ_BILLING_ID` no `.Renviron` do projeto (pedir o id do projeto do Google Cloud ao Eduardo) e instalar `pacman` e `here`, que o `_master.R` exige.
- [LEARN] (Henrique) Pendência resolvida: BigQuery configurado e testado na máquina do Henrique (`SELECT 1` ok); `pacman` e `here` instalados. Aqui o `BQ_BILLING_ID` também ficou no `.Renviron` do usuário (`OneDrive/Documentos`), não no do projeto.
