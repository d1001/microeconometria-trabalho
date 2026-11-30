# =============================================================================
# 2_q2_rais.R — Questao 2: variavel binaria e duracao (RAIS 2019, RJ)
# Objetivo : LPM/logit/probit (AME), Kaplan-Meier + log-rank, Cox.
#            Questao DESCRITIVA: coeficientes = associacoes, nao efeitos causais.
# Autores  : Henrique Tanabe Japiassú (responsavel) — revisao: Eduardo Giacomolli
# Data     : 25/11/2026 (atualizado em 27/11/2026)
# Inputs   : BigQuery br_me_rais.microdados_vinculos (via basedosdados)
# Outputs  : tmp/q2_rais.rds; output/tabelas/q2_ame.tex e .md, q2_cox.tex e .md;
#            output/figuras/q2_km.pdf e .png
# =============================================================================

# ---- 0. Extracao (roda uma vez; depois le o .rds) ---------------------------
arq_rais <- file.path(TMPDIR, "q2_rais.rds")

if (!file.exists(arq_rais)) {
  # Colunas conferidas no INFORMATION_SCHEMA em 27/11; id_municipio do Rio = 3304557
  # Amostra de 20 mil vinculos de 2019, tempo de emprego <= 36 meses. Sorteio
  # reprodutivel: ordena pelo FARM_FINGERPRINT das colunas com a semente
  # 20261203 (ORDER BY RAND() mudaria a amostra a cada execucao).
  query <- "
    SELECT ano, id_municipio, tempo_emprego, vinculo_ativo_3112,
           valor_remuneracao_media, grau_instrucao_apos_2005,
           idade, sexo, tamanho_estabelecimento
    FROM `basedosdados.br_me_rais.microdados_vinculos`
    WHERE ano = 2019
      AND sigla_uf = 'RJ'
      AND id_municipio = '3304557'
      AND tempo_emprego <= 36
    ORDER BY FARM_FINGERPRINT(CONCAT('20261203', TO_JSON_STRING(STRUCT(
      tempo_emprego, vinculo_ativo_3112, valor_remuneracao_media,
      grau_instrucao_apos_2005, idade, sexo, tamanho_estabelecimento))))
    LIMIT 20000
  "
  base <- read_sql(query)
  saveRDS(base, arq_rais)
}
base <- readRDS(arq_rais)

# ---- 1. Limpeza --------------------------------------------------------------
# Decisoes do grupo (27/11): remuneracao zero excluida (log(0) = -Inf);
# escolaridade (1-11) e tamanho do estabelecimento (1-10) como numero ordinal.
# Codigos conferidos no dicionario da RAIS: sexo "2" = feminino.
base <- base |>
  filter(valor_remuneracao_media > 0) |>
  mutate(meses     = tempo_emprego,
         desligado = 1 - as.numeric(vinculo_ativo_3112),
         dura12    = as.numeric(meses > 12),
         log_sal   = log(valor_remuneracao_media),
         educ      = as.numeric(grau_instrucao_apos_2005),
         idade     = as.numeric(idade),
         mulher    = as.numeric(sexo == "2"),
         tam_estab = as.numeric(tamanho_estabelecimento))
glimpse(base)

# ---- 2.1 LPM, logit, probit: AME numa tabela so, erros robustos ------------
# Mesma formula nos tres modelos (associacoes, nao efeitos causais)
f_q2 <- dura12 ~ log_sal + educ + idade + mulher + tam_estab

lpm    <- feols(f_q2, data = base, vcov = "hetero")
logit  <- glm(f_q2, family = binomial("logit"),  data = base)
probit <- glm(f_q2, family = binomial("probit"), data = base)

# Efeitos marginais medios (AME) com erros robustos (HC1)
ame_lpm    <- avg_slopes(lpm)
ame_logit  <- avg_slopes(logit,  vcov = "HC1")
ame_probit <- avg_slopes(probit, vcov = "HC1")

tab_ame <- list(LPM = ame_lpm, Logit = ame_logit, Probit = ame_probit)

# Rotulos legiveis para as tabelas da Q2 (reusados no Cox)
rotulos_q2 <- c(log_sal   = "Log da remuneração média",
                educ      = "Escolaridade (1 a 11)",
                idade     = "Idade",
                mulher    = "Mulher",
                tam_estab = "Tamanho do estabelecimento (1 a 10)")

# Notas no padrao ABNT (abaixo da tabela): o que a tabela mostra e a fonte
fonte_q2  <- "Fonte: elaborado pelos autores com dados da RAIS 2019 (Base dos Dados)."
notas_ame <- c("Nota: efeitos marginais médios sobre a probabilidade de o vínculo durar mais de 12 meses; erros-padrão robustos (HC1) entre parênteses.",
               fonte_q2)

modelsummary(tab_ame, stars = TRUE, gof_map = "nobs",
             coef_map = rotulos_q2, fmt = 4, notes = notas_ame)
modelsummary(tab_ame, stars = TRUE, gof_map = "nobs",
             coef_map = rotulos_q2, fmt = 4, notes = notas_ame, 
             output = file.path(TABDIR, "q2_ame.tex"))
# Versao .md (relatorio html): sem notas e sem legenda de estrelas dentro da
# tabela; nota, significancia e fonte vao abaixo, como texto, no Rmd
op_antigas <- options(modelsummary_stars_note = FALSE)
modelsummary(tab_ame, stars = TRUE, gof_map = "nobs",
             coef_map = rotulos_q2, fmt = 4,
             output = file.path(TABDIR, "q2_ame.md"))
options(op_antigas)

# Predicoes do LPM fora de [0, 1]
fora_01 <- sum(fitted(lpm) < 0 | fitted(lpm) > 1)
fora_01

# ---- 2.2 Kaplan-Meier e log-rank -------------------------------------------
km <- survfit(Surv(meses, desligado) ~ mulher, data = base)

# Curvas em formato de tabela para o ggplot (survminer nao esta na lista)
km_tab <- broom::tidy(km) |>
  mutate(grupo = if_else(strata == "mulher=1", "Mulheres", "Homens"))

g_km <- ggplot(km_tab, aes(x = time, y = estimate,
                           colour = grupo, linetype = grupo)) +
  geom_step(linewidth = 0.8) +
  scale_x_continuous(breaks = seq(0, 36, by = 6)) +
  labs(x = "Meses de emprego",
       y = "Probabilidade de sobrevivência do vínculo",
       colour = NULL, linetype = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
g_km
ggsave(file.path(FIGDIR, "q2_km.pdf"), g_km, width = 7, height = 4.5)
ggsave(file.path(FIGDIR, "q2_km.png"), g_km, width = 7, height = 4.5, dpi = 300)

# Teste log-rank: H0 = curvas iguais para homens e mulheres
logrank <- survdiff(Surv(meses, desligado) ~ mulher, data = base)
logrank

# ---- 2.3 Cox ----------------------------------------------------------------
# Mesmos regressores do item 1; exp(beta) = hazard ratio
cox <- coxph(Surv(meses, desligado) ~ log_sal + educ + idade + mulher + tam_estab,
             data = base)
summary(cox)

tab_cox <- list(Cox = cox)
notas_cox <- c("Nota: razões de risco (hazard ratios) do desligamento; IC de 95% entre colchetes.",
               fonte_q2)
modelsummary(tab_cox, exponentiate = TRUE, statistic = "conf.int",
             stars = TRUE, gof_map = "nobs", coef_map = rotulos_q2, fmt = 4, notes = notas_cox)
modelsummary(tab_cox, exponentiate = TRUE, statistic = "conf.int",
             stars = TRUE, gof_map = "nobs", coef_map = rotulos_q2, fmt = 4, notes = notas_cox, 
             output = file.path(TABDIR, "q2_cox.tex"))
op_antigas <- options(modelsummary_stars_note = FALSE)
modelsummary(tab_cox, exponentiate = TRUE, statistic = "conf.int",
             stars = TRUE, gof_map = "nobs", coef_map = rotulos_q2, fmt = 4,
             output = file.path(TABDIR, "q2_cox.md"))
options(op_antigas)
