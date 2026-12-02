# Microeconometria (Graduação), IE-UFRJ 2026.2: trabalho final

Grupo: Eduardo Giacomolli e Henrique Japiassú

Professores: Vitor Pereira e Romero Rocha

## Bases de dados

| Questão | Base | Onde conseguir |
|---|---|---|
| Q1 | Progresa (México), base pública da avaliação do programa. | O link do enunciado (Portal de Prospera, `evaluacion.prospera.gob.mx`) está fora do ar. Cópia obtida em [github.com/vaibhavwalvekar/Econometric-Analysis-Progresa-Mexico](https://github.com/vaibhavwalvekar/Econometric-Analysis-Progresa-Mexico) (arquivo `progresa_sample.csv`) e convertido para `.dta`. (Ver nota abaixo)|
| Q2 | RAIS Vínculos 2019, município do Rio de Janeiro, amostra aleatória de 20 mil vínculos com até 36 meses de emprego. O sorteio é reprodutível: a consulta ordena os vínculos pelo `FARM_FINGERPRINT` das colunas com a semente 20261203, então devolve sempre a mesma amostra, salva em `tmp/q2_rais.rds` | basedosdados.org, tabela `br_me_rais.microdados_vinculos` |
| Q3 | PNAD Contínua 2019, visita anual (crianças de 7 a 15 anos) | basedosdados.org |
| Q4 | SIA-SUS 2010 a 2018 (atendimentos na atenção primária por mil habitantes) e ano de adesão ao Mais Médicos por município | basedosdados.org; adesão: [completar] |
| Q5 | [completar] | [completar] |

A Q1 é a única que lê um arquivo de `input/`. Nas Q2 a Q4 os scripts baixam os dados pelo BigQuery e guardam as bases em `tmp/`. Para isso é preciso um projeto no Google Cloud com o BigQuery ativo e o id dele definido na sessão do R antes de rodar (não vai para o git):

```r
Sys.setenv(BQ_BILLING_ID = "id-do-seu-projeto")
```
### Nota sobre a base da Q1

O portal de dados do Prospera, indicado no enunciado, não está mais no ar. Usamos o `progresa_sample.csv`, uma versão pública dos dados da avaliação do Progresa que circula em cursos de econometria. Convertemos o arquivo para Stata sem mexer nos dados (`haven::write_dta`) e o salvamos como `input/progresa.dta`. 

Para reproduzir: baixar o `progresa_sample.csv` no link acima e convertê-lo uma vez no R:
```r
haven::write_dta(readr::read_csv("input/progresa_sample.csv"), "input/progresa.dta")
```
## Ordem de execução

Abrir `microeco.Rproj` no RStudio e rodar `code/_master.R`. Ele carrega os pacotes, fixa `set.seed(20261203)`, define os caminhos e chama os scripts nesta ordem:

1. `code/1_q1_progresa.R`
2. `code/2_q2_rais.R`
3. `code/3_q3_matching_dml.R`
4. `code/4_q4_mais_medicos.R`
5. `code/5_q5_mini_artigo.R`

Os caminhos saem de `here::here()`, então o código roda em qualquer máquina sem editar nada (basta abrir pelo `.Rproj`). Se `input/` ou `tmp/` não existirem, o `_master.R` cria.

Com as tabelas e figuras prontas:

- knit de `output/relatorio/trabalho_q1_q4.Rmd`, que gera o html das Q1 a Q4;
- compilação de `output/artigo/main.tex` (pdfLaTeX + BibTeX), que gera o PDF do mini-artigo da Q5.

Os dois textos só leem o que já está em `output/tabelas/` e `output/figuras/`; nenhuma estimação roda dentro deles.

## Organização

```
code/        scripts numerados na ordem de execução e o _master.R
input/       dados originais, nunca alterados (fora do git)
tmp/         bases intermediárias geradas pelos scripts (fora do git)
output/
  tabelas/   tabelas em .tex e .md (o .md é lido pelo relatório em html)
  figuras/   figuras em .pdf e .png (o .png é lido pelo relatório em html)
  relatorio/ texto das Q1 a Q4 (R Markdown, saída html)
  artigo/    mini-artigo da Q5 (LaTeX) e a bibliografia
misc/        registro do uso de IA na Q5
```


Na raiz também ficam `CLAUDE.md` e `RESEARCH_BRIEF.md`, que fazem parte do fluxo da Q5 descrito no Manual do Aluno (regras do projeto e resumo da pesquisa). Em `misc/` estão os entregáveis de IA da Q5: `prompts.md` (todos os prompts, em ordem), `REFLEXAO.md` (onde a IA errou e o que corrigimos), `MEMORY.md` (decisões tomadas ao longo do trabalho) e `quality_reports/` (saídas das revisões adversariais).

## Pacotes

haven, modelsummary, fixest, car, pwr, marginaleffects, survival, MatchIt, cobalt, DoubleML, mlr3, mlr3learners, ranger, did, basedosdados, here e tidyverse (carregado por último). O `pacman` instala o que faltar.

## Uso de IA

Nas Q1 a Q4 usamos IA só para dúvidas de sintaxe e mensagens de erro, como permite o enunciado; o uso está declarado numa linha ao fim de cada questão. Na Q5 o uso está documentado em `misc/`.
