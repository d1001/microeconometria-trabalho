# =============================================================================
# 1_q1_progresa.R — Questao 1: RCT na pratica (Progresa)
# Objetivo : balanceamento, ITT, heterogeneidade + MHT e calculo de poder.
# Autores  : Eduardo Giacomolli (responsável) — revisão: Henrique Tanabe Japiassú
# Inputs   : input/progresa.dta
# Outputs  : output/tabelas/q1_balanco.tex e .md, q1_itt.tex e .md,
#            q1_mht.tex e .md, q1_poder.tex e .md;
#            output/figuras/q1_heterogeneidade.pdf e .png
# =============================================================================

# ---- 0. Dados ---------------------------------------------------------------

bruta <- read_csv(file.path(INPDIR, "progresa_sample.csv"), show_col_types = FALSE)
glimpse(bruta)

# ---- 1. Limpeza --------------------------------------------------------------
# filter(): fica so com os domicilios elegiveis e as criancas de 6 a 17 anos,
# mutate(): cria as variaveis 
#   - progresa vira numero: 1 se "basal" (tratada), 0 caso contrario
#   - mulher = 1 - sex, porque sex vale 1 para menino
#   - os demais sao so renomeacoes, para o codigo ficar legivel
base_todos <- bruta |>
  filter(poor == "pobre", age >= 6, age <= 17) |>
  mutate(progresa   = as.numeric(progresa == "basal"),
         enroll     = sc,
         idade      = age,
         mulher     = 1 - sex,
         tam_dom    = fam_n,
         esc_chefe  = hohedu,
         localidade = village)
glimpse(base_todos)

# Linha de base (1997): 
base97 <- base_todos |>
  filter(year == 97)
glimpse(base97)

# Pos-tratamento (1998): 
base <- base_todos |>
  filter(year == 98, !is.na(enroll))
glimpse(base)

# Conferencia: quantas localidades ha em cada grupo.
base |>
  distinct(localidade, progresa) |>
  count(progresa)

# Texto da fonte, repetido embaixo de todas as tabelas e figuras da Q1
# (padrao ABNT combinado com o Henrique: titulo em cima, nota e fonte embaixo)
fonte_q1 <- "Fonte: elaborado pelos autores com dados da avaliação do Progresa (Schultz, 2004)."