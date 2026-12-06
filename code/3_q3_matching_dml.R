# =============================================================================
# 3_q3_matching_dml.R - Questao 3: Bolsa Familia e frequencia escolar
# Objetivo : propensity score/overlap, matching 1:1, IPW, DML e comparacao.
#            Identificacao por selecao em observaveis (CIA).
# Autores  : Henrique Tanabe Japiassú (responsavel) - revisao: Eduardo Giacomolli
# Data     : criado em 25/11/2026; ultima revisao em 04/12/2026
# Inputs   : BigQuery br_ibge_pnadc.rendimentos_outras_fontes e microdados (2019, 1a visita)
# Outputs  : tmp/q3_pnad.rds; output/figuras/q3_overlap.pdf, q3_loveplot.pdf;
#            output/tabelas/q3_comparacao.tex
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

# ---- 1. Limpeza --------------------------------------------------------------
# Decisoes do grupo (30/11, ver misc/MEMORY.md): D no domicilio; renda per
# capita sem o PBF, com piso em zero; log(renda + 1) e dummy de renda zero.
# Codigos da PNADC: V3002 '1' = frequenta escola; V2007 '2' = mulher;
# V1022 '1' = urbana; V2010: 1 branca, 2 preta, 3 amarela, 4 parda,
# 5 indigena; 1o digito do id_uf = regiao.
base <- base |>
  mutate(across(where(bit64::is.integer64), as.numeric)) |>
  mutate(freq       = as.numeric(V3002 == "1"),
         idade      = V2009,
         mulher     = as.numeric(V2007 == "2"),
         raca       = factor(V2010, levels = c("1", "2", "3", "4", "5"),
                             labels = c("Branca", "Preta", "Amarela", "Parda", "Indigena")),
         educ_chefe = as.numeric(educ_chefe),
         regiao     = factor(substr(id_uf, 1, 1), levels = c("1", "2", "3", "4", "5"),
                             labels = c("Norte", "Nordeste", "Sudeste", "Sul", "Centro-Oeste")),
         urbano     = as.numeric(V1022 == "1"),
         renda_pc   = pmax(renda_dom - valor_pbf_dom, 0) / VD2003,
         renda_zero = as.numeric(renda_pc == 0),
         log_renda  = log(renda_pc + 1)) |>
  select(id_pessoa, freq, pbf, idade, mulher, raca, educ_chefe, regiao, urbano,
         renda_pc, renda_zero, log_renda)
glimpse(base)

# X: idade, sexo, raca, escolaridade do chefe, log da renda per capita sem o PBF
#    (com a dummy de renda zero), regiao e urbano/rural
covariados <- c("idade", "mulher", "raca", "educ_chefe", "log_renda", "renda_zero",
                "regiao", "urbano")

# ---- 3.1 Propensity score e overlap ----------------------------------------
# e(x) = P(D = 1 | X) por logit, com as mesmas covariaveis do vetor covariados
ps_logit <- glm(pbf ~ idade + mulher + raca + educ_chefe + log_renda + renda_zero +
                  regiao + urbano,
                family = binomial("logit"), data = base)
base <- base |>
  mutate(ps = predict(ps_logit, type = "response"))

# Densidade de e(x) por grupo; linhas tracejadas = limites do corte
g_overlap <- ggplot(base, aes(x = ps, fill = factor(pbf, levels = c(0, 1),
                                                    labels = c("Não recebe", "Recebe")))) +
  geom_density(alpha = 0.5, colour = NA) +
  geom_vline(xintercept = c(0.05, 0.95), linetype = "dashed") +
  labs(x = "Propensity score estimado, ê(x)",
       y = "Densidade",
       fill = "Bolsa Família no domicílio") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
g_overlap

ggsave(file.path(FIGDIR, "q3_overlap.pdf"), g_overlap, width = 7, height = 4.5)

# Quantas criancas ficam dentro de [0,05; 0,95], por grupo
base |>
  count(pbf, dentro = ps >= 0.05 & ps <= 0.95)

# Criancas com renda zero sem o PBF, por grupo (amostra inteira)
base |>
  count(pbf, renda_zero)

# Amostra com corte: usada em TODOS os itens seguintes (3.2 a 3.5)
base_t <- base |>
  filter(ps >= 0.05, ps <= 0.95)
glimpse(base_t)

# Quantas criancas nao frequentam a escola na amostra com corte
base_t |>
  count(freq)

# ---- 3.2 Matching -----------------------------------------------------------
# 1:1 vizinho mais proximo no propensity score (logit), sem reposicao, caliper
# de 0,05 desvio-padrao do ps (padrao do MatchIt); estimando = ATT
mt <- matchit(pbf ~ idade + mulher + raca + educ_chefe + log_renda + renda_zero +
                regiao + urbano,
              data = base_t, method = "nearest", distance = "glm", caliper = 0.05)
mt
summary(mt)$nn

# Desvio-padrao do score do matchit e caliper na escala do score
sd(mt$distance)
0.05 * sd(mt$distance)

# Tratados com e sem par: score medio do item 1 e quantos acima de 0,8
tibble(ps = base_t$ps, pbf = base_t$pbf, pareado = mt$weights > 0) |>
  filter(pbf == 1) |>
  group_by(pareado) |>
  summarise(n = n(), ps_medio = mean(ps), acima_08 = sum(ps > 0.8))

# Balanceamento antes e depois (todas as variaveis padronizadas)
g_love <- love.plot(mt, stats = "mean.diffs", binary = "std", abs = TRUE,
                    thresholds = c(m = 0.1), drop.distance = TRUE,
                    var.names = c(idade = "Idade", mulher = "Mulher",
                                  raca_Branca = "Raça: branca", raca_Preta = "Raça: preta",
                                  raca_Amarela = "Raça: amarela", raca_Parda = "Raça: parda",
                                  raca_Indigena = "Raça: indígena",
                                  educ_chefe = "Escolaridade do chefe (1 a 7)",
                                  log_renda = "Log da renda per capita sem PBF",
                                  renda_zero = "Renda zero sem PBF",
                                  regiao_Norte = "Região: Norte", regiao_Nordeste = "Região: Nordeste",
                                  regiao_Sudeste = "Região: Sudeste", regiao_Sul = "Região: Sul",
                                  "regiao_Centro-Oeste" = "Região: Centro-Oeste",
                                  urbano = "Urbano"),
                    sample.names = c("Antes do matching", "Depois do matching"),
                    shapes = c("circle", "triangle"), colors = c("#F8766D", "#00BFC4"),
                    title = NULL) +
  labs(x = "Diferença de médias padronizada (absoluta)", colour = NULL, shape = NULL) +
  theme(legend.position = "bottom",
        panel.grid.major.y = element_line(colour = "grey75", linetype = "dotted",
                                          linewidth = 0.4))
g_love

ggsave(file.path(FIGDIR, "q3_loveplot.pdf"), g_love, width = 7, height = 5)

# Diferencas de medias padronizadas exatas, antes e depois (as da Figura 3.2)
bal.tab(mt, binary = "std", un = TRUE, abs = TRUE)

# ATT: diferenca de medias na amostra pareada, erro robusto (como no enunciado)
mdata <- match.data(mt)
att_match <- feols(freq ~ pbf, weights = ~ weights, data = mdata, vcov = "hetero")
summary(att_match)

# ---- 3.3 IPW ----------------------------------------------------------------
# Pesos w_i = D/e(x) + (1 - D)/(1 - e(x)) com o e(x) do item 1 (logit), na
# amostra com corte; MQO ponderado de freq em pbf estima o ATE
base_t <- base_t |>
  mutate(w_ipw = pbf / ps + (1 - pbf) / (1 - ps))
summary(base_t$w_ipw)

# Peso maximo por grupo e quantos passam de 10
base_t |>
  group_by(pbf) |>
  summarise(peso_max = max(w_ipw), acima_10 = sum(w_ipw > 10))

ate_ipw <- feols(freq ~ pbf, weights = ~ w_ipw, data = base_t, vcov = "hetero")
summary(ate_ipw)

# ---- 3.4 DML ----------------------------------------------------------------
# PLR com random forest (ranger) nas duas funcoes auxiliares e 5 folds, na
# amostra com corte. O DoubleMLData nao aceita fator: raca e regiao viram dummies
x_dml  <- model.matrix(reformulate(covariados), data = base_t)[, -1]
dml_df <- data.frame(freq = base_t$freq, pbf = base_t$pbf, x_dml)
x_cols <- setdiff(names(dml_df), c("freq", "pbf"))
x_cols

dml_data <- DoubleMLData$new(dml_df, y_col = "freq", d_cols = "pbf", x_cols = x_cols)

lgr::get_logger("mlr3")$set_threshold("warn")  # menos mensagens no Console
ml_l <- lrn("regr.ranger", num.trees = 300)
ml_m <- lrn("classif.ranger", num.trees = 300, predict_type = "prob")
set.seed(20261203)
dml <- DoubleMLPLR$new(dml_data, ml_l, ml_m, n_folds = 5)
dml$fit()
dml$summary()

# ---- 3.5 Comparacao ---------------------------------------------------------
# Cinco estimativas do coeficiente de D na mesma amostra com corte
mqo_simples  <- feols(freq ~ pbf, data = base_t, vcov = "hetero")
mqo_controle <- feols(reformulate(c("pbf", covariados), response = "freq"),
                      data = base_t, vcov = "hetero")

# DML num formato que o modelsummary entende (coeficiente, erro, p-valor, N)
dml_ms <- list(tidy   = data.frame(term = "pbf", estimate = dml$coef,
                                   std.error = dml$se, p.value = dml$pval),
               glance = data.frame(nobs = nrow(dml_df)))
class(dml_ms) <- "modelsummary_list"

tab_q3 <- list("MQO simples" = mqo_simples, "MQO com controles" = mqo_controle,
               "Matching (ATT)" = att_match, "IPW (ATE)" = ate_ipw,
               "DML (PLR)" = dml_ms)

# Notas no padrao ABNT (abaixo da tabela, no .tex)
fonte_q3 <- "Fonte: elaborado pelos autores com dados da PNAD Contínua 2019, 1ª visita (Base dos Dados)."
notas_q3 <- c("Nota: coeficiente de D (Bolsa Família no domicílio) sobre a frequência escolar (0/1) de crianças de 7 a 15 anos, na amostra com ê(x) entre 0,05 e 0,95; erros-padrão robustos (HC1) entre parênteses, e no DML o erro do próprio estimador.",
              fonte_q3)

modelsummary(tab_q3, stars = TRUE, gof_map = "nobs", fmt = 4,
             coef_map = c(pbf = "Recebe Bolsa Família (D)"), notes = notas_q3)
modelsummary(tab_q3, stars = TRUE, gof_map = "nobs", fmt = 4,
             coef_map = c(pbf = "Recebe Bolsa Família (D)"), notes = notas_q3,
             output = file.path(TABDIR, "q3_comparacao.tex"))
