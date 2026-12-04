# MEMORY.md — Trilha de decisões do grupo

Uma linha por decisão: data, autor e o que foi decidido e por quê. Atualizar ao fim de toda sessão e fazer commit.

## 2026-11-25
- [LEARN] Repositório criado com a estrutura do enunciado.
- [LEARN] (Eduardo) `.gitignore` revisado: cumpre o enunciado (`input/` e `tmp/` fora do git) e o histórico está limpo, sem dados nem credenciais. Ajustes opcionais pendentes: `*.rds`, `*.rda`, `*.dta` e `*.parquet` como rede de segurança; `.httr-oauth`; exceção `!.claude/settings.json` se adotarmos a pasta `.claude/` do Manual; tirar `*.Rproj.user`, que é redundante.
- [LEARN] (Eduardo) BigQuery: um único projeto no Google Cloud para a dupla, seguindo o `guia_github_gcloud.pdf` (passos C1 a C3), com o Henrique nos papéis "Usuário do BigQuery" e "Usuário de jobs do BigQuery". Os dois usam o mesmo `BQ_BILLING_ID`, salvo no `.Renviron` do projeto (fora do git); cada um faz login com a própria conta Google.
- [LEARN] (Eduardo) A cota de 1 TB/mês é dividida: antes de rodar, trocar o `SELECT *` da Q2 por colunas nomeadas (conferidas no dicionário) e pôr `if (!file.exists(...))` nas consultas da Q3 e da Q4. `tmp/` não vai para o git: quem baixar pode mandar os `.rds` pelo Drive, mas o `_master.R` precisa rodar do zero num clone limpo em 04–05/12.
- [LEARN] Os professores não recebem acesso ao Google Cloud: quem reproduz usa o próprio `BQ_BILLING_ID` (explicar no README). Para o link do repositório privado abrir, convidar os professores como colaboradores no GitHub; confirmar os usuários deles antes de 06/12.

## 2026-12-03
- [LEARN] (Eduardo) Relatório das Q1 a Q4 e mini-artigo da Q5 em LaTeX (pdfLaTeX). O relatório é `output/relatorio/trabalho_q1_q4.tex` e o mini-artigo continua em `output/artigo/main.tex`. Os dois só leem as tabelas `.tex` e as figuras `.pdf`; o `trabalho_q1_q4.Rmd` e as versões `.md` e `.png` foram apagados e saíram dos scripts 1 a 4.
