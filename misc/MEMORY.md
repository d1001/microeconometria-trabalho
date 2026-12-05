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
- [LEARN] (Eduardo) Estimador principal: SDID (`synthdid`, Arkhangelsky et al. 2021); event study TWFE em `fixest::feols` como comparação. Adoção simultânea em abril/2012.
- [LEARN] (dupla) Revisão do brief após o /brutal-reviewer (`misc/quality_reports/2026-12-04_brutal-reviewer_research-brief.md`). Pelo prazo, o que era caro de corrigir foi para as Limitações do brief, com o que fazer depois.
- [LEARN] (dupla) Estimando: ATT da inclusão no Anexo I (ITT em relação ao uso da margem); as PDPs ficam fora do estimando (ver a última linha de 04/12). Outcome principal: importações FOB divididas pela média pré do NCM (aceita zeros; log(1 + x) sai, Chen e Roth 2024). Saldo e kg saem.
- [LEARN] (dupla) Especificação principal: um único SDID com tratados e controles dos caps. 29 e 30 juntos (59 tratados: 28 no cap. 29 e 31 no cap. 30; os do Anexo nos caps. 28, 35, 39 e 96 ficam fora), braço único. Robustez: (i) sem controles no mesmo SH6 de um tratado; (ii) só NCMs com exportação positiva em 2007–2011 (capacidade nacional); (iii) só o cap. 30 (tira o transbordamento para IFA).
- [LEARN] (dupla) Janela: pré 2007–2011, pós 2012–2016. Antecipação em 2011 (Lei 12.349/2010) e 2012 parcial ficam como limitações (atenuação).
- [LEARN] (dupla) Revisão da NCM: só NCMs com correspondência 1:1 entre NCM 2007 e 2012, segundo o Rastreador NCM da SE-Camex (`ncm_completa.xlsx`, baixado à mão para `input/`). Conta preliminar: sobram 44 dos 59 tratados; 3 códigos do Anexo não aparecem na tabela.
- [LEARN] (dupla) Falsificação: placebo no tempo no SDID (pseudotratamento em 2010, dados 2007–2011) e pré-coeficientes do event study TWFE. Reportar IC 95% e MDE (≈ 2,8 × EP). Faixas de margem, PPML e exportações como outcome ficam para depois; as exportações entram só como filtro da robustez (ii).
- [LEARN] (dupla) `synthdid` 0.0.9 instalado do GitHub pelo `_master.R` (commit `70c1ce3`, `upgrade = "never"`, porque a atualização automática quebrou o `ggplot2` no R 4.2.2). O `_master.R` roda inteiro sem erro e reproduz as tabelas e figuras das Q1–Q4.
- [LEARN] (dupla) Estimando revisto: na primeira versão, o ATT da inclusão no Anexo I vinha somado à PDP do mesmo produto; agora as PDPs saem do estimando e ficam nas Limitações como confundidor, porque já havia parcerias antes de 2012 (RDC Anvisa nº 2/2011, citada na Portaria GM/MS nº 837/2012). A hipótese-chave passa a exigir que nenhuma outra política (PDPs, PROCIS) afete tratados e controles de forma diferente a partir de 2012. Conferidas no Anexo I as contagens (66 NCMs únicos; 31 no cap. 30 e 28 no cap. 29) e a Portaria GM/MS nº 1.284, de 26/5/2010, que alterou o anexo da 978/2008.
## 2026-12-05
- [LEARN] (Henrique) Base da Q5 nos blocos 0–0e do `5_q5_mini_artigo.R`: importações 2007–2016 e exportações 2007–2011 dos caps. 29 e 30, somadas por NCM-8 × ano no BigQuery (`tmp/q5_importacao.rds`, `tmp/q5_exportacao.rds`).
- [LEARN] (Henrique) Tratados: 59 códigos únicos do Anexo I nos caps. 29 e 30, conferidos no decreto. 2933.59.04, 2934.99.10 e 3002.90.90 nunca aparecem no Comex 2007–2016; 3004.39.26 é zero de 2011 a 2016.
- [LEARN] (Henrique) Correspondência 1:1 NCM 2007–2012 pelo Rastreador NCM: 1.906 códigos nos caps. 29 e 30 (95 só mudam de número); ficam 44 dos 59 tratados (os 15 que saem estão no commit da3cfe9).
- [LEARN] (dupla) Outcome y = importação / média 2007–2011 do NCM; saem 98 NCMs com média pré zero. Principal com piso de US$ 10 mil/ano na média pré, abaixo do menor tratado (US$ 12,7 mil): sem ele, NCMs com comércio esporádico davam y de até 35.219. A regra usa só dado pré e foi decidida antes de estimar. Ônus: piso arbitrário; saem 276 controles. Robustez (iv): sem piso. Principal: 44 tratados e 1.251 controles.
- [LEARN] (Henrique) Robustezes: (i) sem controles no mesmo SH6 dos 59 códigos do Anexo (44 tratados, 993 controles); (ii) só NCMs com exportação em 2007–2011 (39 e 1.008); (iii) só cap. 30 (22 e 189); (iv) sem piso (44 e 1.527).
