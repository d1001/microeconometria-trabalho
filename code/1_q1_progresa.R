# =============================================================================
# 1_q1_progresa.R — Questao 1: RCT na pratica (Progresa)
# Objetivo : balanceamento, ITT, heterogeneidade + MHT e calculo de poder.
# Autores  : Eduardo Giacomolli (responsável) — revisão: Henrique Tanabe Japiassú
# Inputs   : input/progresa.dta
# Outputs  : output/tabelas/q1_balanco.tex e .md, q1_itt.tex e .md,
#            q1_mht.tex e .md, q1_poder.tex e .md;
#            output/figuras/q1_heterogeneidade.pdf e .png
# =============================================================================

haven::write_dta(readr::read_csv("input/progresa_sample.csv"), "input/progresa.dta")

if (!requireNamespace("car", quietly = TRUE)) try(install.packages("car"))

# ---- 0. Dados ---------------------------------------------------------------

# Amostra: so domicilios elegiveis (poor) e criancas de 6 a 17 anos.
# TODO: conferir os nomes reais das variaveis no .dta (glimpse depois de ler)
base <- read_dta(file.path(INPDIR, "progresa.dta"))
glimpse(base)

bruta <- read_dta(file.path(INPDIR, "progresa.dta"))

# base <- base |> filter(...)   # elegiveis + 6 a 17 anos
# glimpse(base)

# ---- 1.2 Balanceamento ------------------------------------------------------
# Tabela: media controle | media tratamento | p-valor (5 caracteristicas pre)
# + teste F conjunto de progresa ~ 5 variaveis, cluster na localidade (car)

# ---- 1.3 ITT ---------------------------------------------------------------
# m1 <- feols(enroll ~ progresa, cluster = ~ localidade, data = base)
# m2 <- feols(enroll ~ progresa + idade + mulher + tam_dom, cluster = ~ localidade,
#             data = base)
# modelsummary(list(m1, m2), stars = TRUE,
#              output = file.path(TABDIR, "q1_itt.tex"))

# ---- 1.4 Heterogeneidade e testes multiplos --------------------------------
# 6 subgrupos: sexo x (6-11, 12-14, 15-17); figura com coeficientes e IC 95%
# p.adjust(pvalores, method = "bonferroni")
# p.adjust(pvalores, method = "holm")
# p.adjust(pvalores, method = "BH")

# ---- 1.5 Poder --------------------------------------------------------------
# rho <- 0.10 ; m <- 50
# DE <- 1 + (m - 1) * rho                                   # design effect
# d  <- (tau_hat / 2) / sd(base$enroll)                     # MDE em desvios-padrao
# n  <- pwr.t.test(d = d, sig.level = 0.05, power = 0.80)$n # por braco, sem cluster
# N_localidades <- 2 * n * DE / m
# Repetir com rho = 0.05 e 0.15
