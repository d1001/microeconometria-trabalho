# =============================================================================
# 3_q3_matching_dml.R — Questao 3: Bolsa Familia e frequencia escolar
# Objetivo : propensity score/overlap, matching 1:1, IPW, DML e comparacao.
#            Identificacao por selecao em observaveis (CIA).
# Autores  : Henrique Tanabe Japiassú (responsavel) — revisao: Eduardo Giacomolli
# Data     : 25/11/2026 (atualizado em 30/11/2026)
# Inputs   : BigQuery br_ibge_pnadc.rendimentos_outras_fontes e microdados (2019, 1a visita)
# Outputs  : tmp/q3_pnad.rds; output/figuras/q3_overlap.pdf, q3_loveplot.pdf;
#            output/tabelas/q3_comparacao.*
# =============================================================================

set.seed(20261203)

# ---- 0. Extracao (roda uma vez; depois le o .rds) ---------------------------
arq_pnad <- file.path(TMPDIR, "q3_pnad.rds")

if (!file.exists(arq_pnad)) {
  # Visita anual de 2019 = suplemento de rendimentos (1a visita) + microdados
  # com V1016 = 1. Codigos conferidos em 30/11: V5002A '1' = recebeu PBF;
  # V2005 '1' = pessoa responsavel pelo domicilio.
  # A tabela de rendimentos de 2019 cobre so 22% dos domicilios (faltam UPAs
  # inteiras): ficam 14.013 criancas de 7 a 15 anos (ver misc/MEMORY.md).
  # Sem sorteio; o ORDER BY fixa a ordem das linhas (matching e folds do DML).
  query <- "
    WITH rend AS (
      SELECT id_domicilio,
             MAX(IF(V5002A = '1', 1, 0))        AS pbf,
             SUM(IF(V5002A = '1', V5002A2, 0)) AS valor_pbf_dom,
             MAX(VD5001)                        AS renda_dom
      FROM `basedosdados.br_ibge_pnadc.rendimentos_outras_fontes`
      WHERE ano = 2019
      GROUP BY id_domicilio
    ),
    pessoas AS (
      SELECT id_domicilio, id_pessoa, id_uf, V1022, V2005, V2007, V2009,
             V2010, V3002, VD2003, VD3004
      FROM `basedosdados.br_ibge_pnadc.microdados`
      WHERE ano = 2019 AND V1016 = 1
    ),
    chefe AS (
      SELECT id_domicilio, VD3004 AS educ_chefe
      FROM pessoas
      WHERE V2005 = '1'
    )
    SELECT p.id_pessoa, p.id_uf, p.V1022, p.V2007, p.V2009, p.V2010,
           p.V3002, p.VD2003, c.educ_chefe,
           r.pbf, r.valor_pbf_dom, r.renda_dom
    FROM pessoas AS p
    JOIN rend AS r USING (id_domicilio)
    LEFT JOIN chefe AS c USING (id_domicilio)
    WHERE p.V2009 BETWEEN 7 AND 15
    ORDER BY p.id_pessoa
  "
  base <- read_sql(query)
  saveRDS(base, arq_pnad)
}
base <- readRDS(arq_pnad)
glimpse(base)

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
