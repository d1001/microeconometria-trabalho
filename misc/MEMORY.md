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
- [LEARN] (Henrique) Pendente na máquina do Henrique: pôr o BQ_BILLING_ID no .Renviron do projeto (pedir o id do projeto do Google Cloud ao Eduardo) e instalar pacman e here, que o _master.R exige.
- [LEARN] (Henrique) Pendência resolvida: BigQuery configurado e testado na máquina do Henrique (SELECT 1 ok); pacman e here instalados. Aqui o BQ_BILLING_ID também ficou no .Renviron do usuário (OneDrive/Documentos), não no do projeto.
## 2026-11-27
- [LEARN] (Henrique) Q2, amostra é de 20 mil vínculos de 2019 do município do Rio de Janeiro com até 36 meses de emprego, baixados uma vez só com as 9 colunas usadas e o filtro `sigla_uf = 'RJ'`, salvos em `tmp/q2_rais.rds`. A consulta usa `ORDER BY RAND()`, então esse `.rds` é a amostra do grupo; rodar de novo gera outra amostra.
- [LEARN] (Henrique) Q2, em relação à limpeza, foram excluídos os 1.361 vínculos com remuneração média zero (log(0) = -Inf), ficando 18.639. Escolaridade (1 a 11) e tamanho do estabelecimento (1 a 10) entram como um número ordinal; `mulher = 1` quando `sexo = "2"` (dicionário da RAIS); `desligado = 1 - vinculo_ativo_3112`.
- [LEARN] (Henrique) Relatório das Q1 a Q4 com saída em html (`html_document` em primeiro no cabeçalho do Rmd). Por isso cada tabela também sai em `.md` e cada figura em `.png`, e o Rmd lê essas versões. O html gerado só entra no git uma vez no final.
- [LEARN] (Henrique) O clone que o Henrique usa é o de `OneDrive/Documentos/microeconometria-trabalho`; o de `Econometria & Estatística/microeconometria-trabalho/` ficou desatualizado.
- [LEARN] (Henrique) Pendente: (1) decidir como o professor reproduz a Q2 sem o nosso `.rds`, já que a consulta sorteia. (2) Mandar o `tmp/q2_rais.rds` ao Eduardo pelo Drive. (3) A figura da Q1 precisa de versão `.png` para o html.

## 2026-11-28
- [LEARN] (Henrique) Q2, amostra reprodutível: a consulta trocou `ORDER BY RAND()` por `ORDER BY FARM_FINGERPRINT(CONCAT('20261203', TO_JSON_STRING(STRUCT(...))))` nas colunas usadas e devolve sempre os mesmos 20 mil vínculos (testado sem cache). Quem clonar o repositório reproduz a amostra rodando o `_master.R` com o próprio `BQ_BILLING_ID`. Resolve a pendência (1) de 27/11, e mandar o `.rds` pelo Drive (pendência 2) deixa de ser obrigatório.
- [LEARN] (Henrique) Com a amostra nova, os números de 27/11 deixam de valer: saem 1.407 vínculos com remuneração zero e ficam 18.593 (6.703 desligamentos). As decisões de limpeza continuam as mesmas.
- [LEARN] (Henrique) Tabelas e figuras no padrão ABNT, numeradas por questão (Tabela 2.1, Figura 2.1...): título em cima, como texto no Rmd (o `fig.cap` sairia embaixo no html); nota e fonte embaixo (`notes =` no `modelsummary`; `<small>Fonte: ...</small>` abaixo da figura). Combinar com o Eduardo: 1.x na Q1 e 4.x na Q4.
