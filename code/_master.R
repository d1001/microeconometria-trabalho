# =============================================================================
# _master.R — Grupo Eduardo Giacomolli e Henrique Tanabe Japiassú, Microeconometria (Graduação) IE-UFRJ 2026.2
# Objetivo : definir caminhos, carregar pacotes e rodar os scripts em ordem.
# Autores  : Eduardo Giacomolli, Henrique Tanabe Japiassú
# Data     : 25/11/2026
# Uso      : abrir microeco.Rproj e rodar este arquivo inteiro.
# =============================================================================

if (!require("pacman")) install.packages("pacman")

# tidyverse por ultimo, para dplyr vencer os conflitos de nomes
pacman::p_load(here, haven, modelsummary, fixest, car, pwr, marginaleffects,
               survival, MatchIt, cobalt, DoubleML, mlr3, mlr3learners, ranger,
               did, basedosdados, tidyverse)
# Pacotes da Q5: acrescentar aqui quando o metodo estiver definido.

set.seed(20261203)

# Caminhos relativos a raiz do projeto (onde esta o microeco.Rproj):
# funciona igual nas maquinas dos dois integrantes.
ROOT   <- here::here()
INPDIR <- file.path(ROOT, "input")
OUTDIR <- file.path(ROOT, "output")
TABDIR <- file.path(OUTDIR, "tabelas")
FIGDIR <- file.path(OUTDIR, "figuras")
TMPDIR <- file.path(ROOT, "tmp")
CODDIR <- file.path(ROOT, "code")

# input/ e tmp/ nao vao para o git: cria se nao existirem
for (d in c(INPDIR, TMPDIR, TABDIR, FIGDIR)) dir.create(d, showWarnings = FALSE, recursive = TRUE)

# BigQuery (Q2-Q4): cada um define o proprio id na sessao, ver README
if (nzchar(Sys.getenv("BQ_BILLING_ID"))) {
  basedosdados::set_billing_id(Sys.getenv("BQ_BILLING_ID"))
}

source(file.path(CODDIR, "1_q1_progresa.R"))
source(file.path(CODDIR, "2_q2_rais.R"))
source(file.path(CODDIR, "3_q3_matching_dml.R"))
source(file.path(CODDIR, "4_q4_mais_medicos.R"))
source(file.path(CODDIR, "5_q5_mini_artigo.R"))
