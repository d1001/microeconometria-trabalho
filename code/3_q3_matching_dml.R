# =============================================================================
# 3_q3_matching_dml.R — Questao 3: Bolsa Familia e frequencia escolar
# Objetivo : propensity score/overlap, matching 1:1, IPW, DML e comparacao.
#            Identificacao por selecao em observaveis (CIA).
# Autores  : Henrique Tanabe Japiassú (responsavel) — revisao: Eduardo Giacomolli
# Data     : 25/11/2026
# Inputs   : PNAD Continua 2019, visita anual (basedosdados)
# Outputs  : tmp/q3_pnad.rds; output/figuras/q3_overlap.pdf, q3_loveplot.pdf;
#            output/tabelas/q3_comparacao.*
# =============================================================================

set.seed(20261203)

# ---- 0. Extracao ------------------------------------------------------------
arq_pnad <- file.path(TMPDIR, "q3_pnad.rds")
# TODO: achar a tabela da visita anual de 2019 no basedosdados e a variavel de
#       recebimento do Bolsa Familia; criancas de 7 a 15 anos.
# base <- read_sql("SELECT ... FROM `basedosdados.br_ibge_pnadc....` WHERE ano = 2019")
# saveRDS(base, arq_pnad)
# base <- readRDS(arq_pnad)

# X: idade, sexo, raca, escolaridade do chefe, log renda dom. per capita SEM o PBF,
#    regiao, urbano/rural
# covariados <- c("idade", "mulher", "raca", "educ_chefe", "log_renda", "regiao", "urbano")

# ---- 3.1 Propensity score e overlap ----------------------------------------
# ps <- glm(pbf ~ ..., family = binomial("logit"), data = base)
# densidade de e(x) por grupo; restringir a e(x) em [0.05, 0.95]

# ---- 3.2 Matching -----------------------------------------------------------
# mt <- matchit(pbf ~ idade + mulher + raca + educ_chefe + log_renda + regiao + urbano,
#               data = base, method = "nearest", distance = "glm", caliper = 0.05)
# love.plot(mt)
# mdata <- match.data(mt)
# feols(freq ~ pbf, weights = ~ weights, data = mdata, vcov = "hetero")

# ---- 3.3 IPW ----------------------------------------------------------------
# w_i = D/e + (1 - D)/(1 - e); MQO ponderado de freq em pbf

# ---- 3.4 DML ----------------------------------------------------------------
# dml_data <- DoubleMLData$new(base, y_col = "freq", d_cols = "pbf", x_cols = covariados)
# ml_l <- lrn("regr.ranger", num.trees = 300)
# ml_m <- lrn("classif.ranger", num.trees = 300, predict_type = "prob")
# set.seed(20261203)
# dml <- DoubleMLPLR$new(dml_data, ml_l, ml_m, n_folds = 5)
# dml$fit(); dml$summary()

# ---- 3.5 Comparacao ---------------------------------------------------------
# Tabela: MQO simples | MQO c/ controles | matching | IPW | DML
