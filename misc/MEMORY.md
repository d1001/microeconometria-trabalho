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

## 2026-12-04
- [LEARN] (Eduardo) Tema da Q5 fechado: efeito da inclusão de fármacos e medicamentos no Anexo I do Decreto 7.713/2012 (margem de preferência nas compras federais) sobre as importações por NCM-8 (Comex Stat, via basedosdados `br_me_comex_stat`, mesmo `BQ_BILLING_ID`). Detalhes no `RESEARCH_BRIEF.md`.
- [LEARN] (Eduardo) Estimador principal: SDID (`synthdid`, Arkhangelsky et al. 2021); event study TWFE em `fixest::feols` como comparação e fonte do gráfico de tendências pré. Adoção simultânea em abril/2012.
- [LEARN] (Eduardo) Painel anual 2007–2016. Tratados: NCMs do Anexo I nos caps. 29 (28 NCMs) e 30 (31 NCMs), estimados separadamente; os NCMs dos caps. 28, 35, 39 e 96 ficam fora. Controles: NCMs não listados do mesmo capítulo. Robustez: tirar dos controles os NCMs que dividem SH6 com um tratado.
- [LEARN] (Eduardo) Especificação principal pré-fixada: braço único, outcome = importações em log(1 + x). Exportações e saldo são secundários. Heterogeneidade por faixa (8% = G1; 20% = G2–G3; 20% + 5% = G5–G6), sem os NCMs com faixas conflitantes; correção de Holm nos resultados por faixa e por capítulo.
- [LEARN] (Eduardo) PDPs (Portaria GM/MS 837, 18/4/2012) não são separadas: o estimando é o efeito do pacote associado ao decreto; mapear PDP para NCM fica como extensão. Falsificação: coeficientes pré-2012 e data placebo (2009) só com dados pré. NCMs que mudaram de código no SH2012 saem do painel.
- [LEARN] Pendências do brief (revisão de 04/12) listadas no `CLAUDE.md`, em "Estado atual"; o tema fechou uma semana depois da meta (27/11) e restam dois dias até a entrega (06/12).
