# Microeconometria (Graduação), IE-UFRJ 2026.2: trabalho final

Grupo: Eduardo Giacomolli e Henrique Japiassú

Professores: Vitor Pereira e Romero Rocha

## Bases de dados

| Questão | Base | Onde conseguir |
|---|---|---|
| Q1 | Progresa (México), base pública da avaliação do programa. | Cópia obtida no [GitHub](https://github.com/vaibhavwalvekar/Econometric-Analysis-Progresa-Mexico) (arquivo `progresa_sample.csv`) (Ver nota abaixo)|
| Q2 | RAIS Vínculos 2019, município do Rio de Janeiro, amostra aleatória de 20 mil vínculos com até 36 meses de emprego. O sorteio é reprodutível: a consulta ordena os vínculos pelo `FARM_FINGERPRINT` das colunas com a semente 20261203, então devolve sempre a mesma amostra, salva em `tmp/q2_rais.rds` | basedosdados.org, tabela `br_me_rais.microdados_vinculos` |
| Q3 | PNAD Contínua 2019, visita anual (crianças de 7 a 15 anos) | basedosdados.org |
| Q4 | SIA-SUS 2010 a 2018: atendimentos de atenção básica (quantidade aprovada) por município e ano; população municipal do IBGE; série histórica do Programa Mais Médicos (médicos ativos por município) | SIA: [TabNet do DATASUS](https://datasus.saude.gov.br/acesso-a-informacao/producao-ambulatorial-sia-sus/) (ver nota abaixo). População: basedosdados.org, tabela `br_ibge_populacao.municipio`. Mais Médicos: [Portal de Dados Abertos do SUS](https://dadosabertos.saude.gov.br/dataset/programa-mais-medicos-pmm), arquivo `ppf_mais_medicos_serie_historica.csv` (salvo em `input/`) |
| Q5 | Comex Stat (MDIC): importações (2007 a 2016) e exportações (2007 a 2011) por NCM de 8 dígitos e ano, caps. 29 e 30; correspondência entre as versões da NCM (2007 e 2012); descrição de cada NCM | Comex Stat: basedosdados.org, conjunto `br_me_comex_stat`; descrição: tabela `br_bd_diretorios_mundo.nomenclatura_comum_mercosul`. Correspondência: [Rastreador NCM](https://rastreadorncm.mdic.gov.br/) da SE-Camex (ver nota abaixo) |

As Q1, Q4 e Q5 leem arquivos de `input/`. Nas Q2 a Q5 os scripts baixam dados pelo BigQuery e guardam as bases em `tmp/`; se o `.rds` já estiver em `tmp/`, a consulta não roda de novo. Para isso é preciso um projeto no Google Cloud com o BigQuery ativo e o id dele definido na sessão do R antes de rodar (não vai para o git):

```r
Sys.setenv(BQ_BILLING_ID = "id-do-seu-projeto")
```

O id também pode ficar numa linha `BQ_BILLING_ID=id-do-seu-projeto` do `~/.Renviron` (o arquivo da pasta pessoal, que o R lê ao abrir). Com o `tmp/` completo, nenhuma consulta roda: na rodagem final de 06/12, numa cópia limpa, `input/` e `tmp/` terminaram com o mesmo md5 do início.
### Nota sobre a base da Q1

O portal de dados do Prospera, indicado no enunciado (Portal de Prospera, `evaluacion.prospera.gob.mx`) não está mais no ar. Usamos o `progresa_sample.csv`, uma versão pública dos dados da avaliação do Progresa que circula em cursos de econometria. 

### Nota sobre as bases da Q4

**SIA-SUS.** A tabela do SIA no basedosdados (`br_ms_sia.producao_ambulatorial`) só começa em novembro de 2012, e o painel da Q4 vai de 2010 a 2018. Por isso os atendimentos vêm do TabNet do DATASUS (Produção Ambulatorial do SUS, por local de atendimento, a partir de 2008), exportados um ano por vez com Linha = Município, Coluna = Não ativa, Conteúdo = Qtd.aprovada, Períodos = janeiro a dezembro do ano e Seleção Complexidade = Atenção Básica. Cada exportação foi salva como `input/SIA (DATASUS)/sia_ab_AAAA.csv`.

**Mais Médicos.** O enunciado não indica fonte para o ano de adesão. Usamos a série histórica do Programa Mais Médicos, do Ministério da Saúde com o número de médicos ativos por município em cada data de referência desde novembro de 2013.

**Decisões:**
- Adesão = ano da primeira data em que o município aparece com pelo menos um médico do programa, sem contar o PROVAB.
- As coortes de 2016 a 2018 saem da amostra; ficam as adesões de 2013 a 2015, como no enunciado.
- Quem recebeu o primeiro médico depois de 2018 conta como nunca tratado.
- O ano do SIA é o ano de processamento (os "Períodos" do TabNet).
- O TabNet não lista o município que teve zero atendimento no ano. Esses casos (644 municípios em pelo menos um ano, a maioria em 2018) entram com zero atendimento.
- Painel balanceado: só ficam os municípios com os nove anos. Saem os cinco municípios criados em 2013, que não têm população de 2010 a 2012.

### Nota sobre as bases da Q5

**Rastreador NCM.** O arquivo não tem link fixo: o download sai da sessão do site. Para reproduzir, abrir o [Rastreador NCM](https://rastreadorncm.mdic.gov.br/), ir à aba "Download Completo", clicar em "NCM" e salvar o `ncm_completa.xlsx` em `input/`. A tabela liga cada código às versões da NCM de 1996 a 2022; usamos as colunas de 2007 e 2012 para tirar do painel os códigos que mudaram de conteúdo na adaptação ao SH2012.

**Tempo de execução.** A Q5 estima o DiD sintético (`synthdid`) em 13 amostras: a principal, as seis robustezes, os cinco subgrupos da heterogeneidade e o placebo de 2010. O erro-padrão placebo refaz cada estimação 200 vezes (cerca de 1 segundo por repetição com 1.251 controles), então a primeira rodada leva perto de 47 minutos. Cada resultado fica guardado em `tmp/q5_sdid_<espec>.rds` e, com esses arquivos, o `_master.R` inteiro roda em cerca de 4 minutos (3 min 22 s na rodagem final de 06/12, numa cópia limpa do repositório com R 4.2.2). Nessa rodagem, as 13 tabelas saíram idênticas às do repositório, byte a byte, e as nove figuras com o mesmo conteúdo. Três delas (`q2_km.pdf`, `q3_loveplot.pdf` e `q3_overlap.pdf`) foram gravadas no R 4.5.0 e mudam alguns bytes no R 4.2.2, com o mesmo texto; na `q3_overlap.pdf` só muda a suavização da borda das curvas. Se a amostra mudar, o script para com erro em vez de usar um resultado velho; nesse caso, apague o `.rds` correspondente.

**Saídas da Q5.** Tabelas `q5_principal.tex`, `q5_robustez.tex`, `q5_heterogeneidade.tex` e `q5_tratados.tex` em `output/tabelas/`; figuras `q5_dag.pdf`, `q5_trajetoria.pdf` e `q5_es_twfe.pdf` em `output/figuras/`. Dois números da subseção 4.2 do artigo, o y médio pós do NCM 2937.19.90 (35,98) e a mediana dos controles (1,09), vêm de um diagnóstico feito à parte em 05/12 e ainda não são impressos pelo `5_q5_mini_artigo.R` (pendência do bloco 4); o λ de 2011 e o teste F dos pré-coeficientes saem no console do script.

## Ordem de execução

Abrir `microeco.Rproj` no RStudio e rodar `code/_master.R`. Ele carrega os pacotes, fixa `set.seed(20261203)`, define os caminhos e chama os scripts nesta ordem:

1. `code/1_q1_progresa.R`
2. `code/2_q2_rais.R`
3. `code/3_q3_matching_dml.R`
4. `code/4_q4_mais_medicos.R`
5. `code/5_q5_mini_artigo.R`

Os caminhos saem de `here::here()`, então o código roda em qualquer máquina sem editar nada (basta abrir pelo `.Rproj`). Se `input/` ou `tmp/` não existirem, o `_master.R` cria.

Com as tabelas e figuras prontas:

- compilação de `output/relatorio/trabalho_q1_q4.tex`, que gera o PDF das Q1 a Q4;
- compilação de `output/artigo/main.tex`, que gera o PDF do mini-artigo da Q5.

Os dois textos só leem o que já está em `output/tabelas/` e `output/figuras/`; nenhuma estimação roda dentro deles. Ambos usam o pacote abnTeX2 para as citações no padrão ABNT e compilam com `pdflatex`, `bibtex`, `pdflatex` e `pdflatex`.

## Organização

```
code/        scripts numerados na ordem de execução e o _master.R
input/       dados originais, nunca alterados (fora do git)
tmp/         bases intermediárias geradas pelos scripts (fora do git)
output/
  tabelas/   tabelas em .tex
  figuras/   figuras em .pdf
  relatorio/ texto das Q1 a Q4 (LaTeX)
  artigo/    mini-artigo da Q5 (LaTeX) e as referências (referencias.bib)
misc/        registro do uso de IA na Q5
bibliografia/ textos das referências da Introdução e do contexto da Q5
```


Na raiz também ficam `CLAUDE.md` e `RESEARCH_BRIEF.md`, que fazem parte do fluxo da Q5 descrito no Manual do Aluno (regras do projeto e resumo da pesquisa). Em `misc/` estão os entregáveis de IA da Q5: `prompts.md` (todos os prompts, em ordem), `REFLEXAO.md` (onde a IA errou e o que corrigimos), `MEMORY.md` (decisões tomadas ao longo do trabalho) e `quality_reports/` (saídas das revisões adversariais: a do brief, em 04/12, e a do artigo completo, em 06/12, cujas correções entraram no texto no mesmo dia). A pasta `bibliografia/` guarda os textos das referências usadas na Introdução e no contexto institucional do mini-artigo (artigos, notas técnicas, o relatório da SPE/MF, as normas do Planalto e o README do clo-author), salvos para conferência; Araujo e Lima (2007) e Gouvêa e Lima (2010) estão nas versões abertas da ANPEC (2006 e 2009), porque as versões de revista são pagas.

## Pacotes

haven, modelsummary, fixest, car, pwr, marginaleffects, survival, MatchIt, cobalt, DoubleML, mlr3, mlr3learners, ranger, did, basedosdados, tinytable, here, readxl e tidyverse (carregado por último). O `pacman` instala o que faltar.

Na Q5 usamos o `synthdid` (DiD sintético; Arkhangelsky et al., 2021), que não está no CRAN. O `_master.R` instala a versão 0.0.9 do [GitHub](https://github.com/synth-inference/synthdid) com `remotes::install_github`, fixada no commit `70c1ce3` e com `upgrade = "never"`, para não atualizar outros pacotes. A instalação precisa de acesso à internet; o `remotes` é instalado se faltar.

## Uso de IA

Nas Q1 a Q4 usamos IA para dúvidas de sintaxe e mensagens de erro, como permite o enunciado, e outros usos indicados em cada questão; o uso está declarado numa linha ao fim de cada questão. Na Q5 o uso está documentado em `misc/`.
