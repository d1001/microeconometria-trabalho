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

# ---- 1.2 Balanceamento ------------------------------------------------------
# Cinco caracteristicas pre-programa 
vars_bal <- c("idade", "mulher", "indig", "tam_dom", "esc_chefe")

# Nomes que aparecem na tabela 
rotulos_bal <- c(idade     = "Idade (anos)",
                 mulher    = "Menina",
                 indig     = "Indígena",
                 tam_dom   = "Tamanho da família",
                 esc_chefe = "Escolaridade do chefe (anos)")

# Para cada variavel x, roda a regressao x ~ progresa com erro clusterizado
# na localidade. 
balanco <- map(vars_bal, \(v) {
  m <- feols(reformulate("progresa", response = v), cluster = ~ localidade,
             data = base97)
  tibble(Variável           = rotulos_bal[[v]],
         `Média controle`   = coef(m)[["(Intercept)"]],
         `Média tratamento` = coef(m)[["(Intercept)"]] + coef(m)[["progresa"]],
         `p-valor`          = pvalue(m)[["progresa"]])
}) |>
  list_rbind()
balanco

# Teste F conjunto: regressao de progresa nas cinco variaveis, com cluster
# na localidade. H0: os cinco coeficientes sao zero ao mesmo tempo.
m_f <- feols(reformulate(vars_bal, response = "progresa"), cluster = ~ localidade,
             data = base97)
summary(m_f)

# car::linearHypothesis(modelo, coeficientes, vcov. = ...) testa se os
# coeficientes listados sao todos zero.
teste_f <- car::linearHypothesis(m_f, vars_bal, vcov. = vcov(m_f), test = "F")
teste_f

# O resultado e uma tabela com duas linhas 
f_stat <- teste_f$F[2]          # estatistica F
f_pval <- teste_f$`Pr(>F)`[2]   # p-valor do teste F

# Linha extra da tabela com o teste F 
linha_f <- tibble(Variável           = "Teste F conjunto",
                  `Média controle`   = "",
                  `Média tratamento` = sprintf("F = %.3f", f_stat),
                  `p-valor`          = sprintf("%.3f", f_pval))

# sprintf("%.3f", x) transforma o numero em texto com 3 casas decimais.
# E preciso virar texto para empilhar com a linha do teste F (que e texto).
tab_bal <- balanco |>
  mutate(across(c(`Média controle`, `Média tratamento`), \(x) sprintf("%.3f", x)),
         `p-valor` = sprintf("%.3f", `p-valor`)) |>
  bind_rows(linha_f)

notas_bal <- c("Nota: médias em 1997 (antes do programa), domicílios elegíveis e crianças de 6 a 17 anos. p-valor da diferença de médias com erros clusterizados na localidade. Teste F conjunto da regressão de progresa sobre as cinco variáveis, com erros clusterizados na localidade.",
               fonte_q1)

# datasummary_df() (modelsummary) formata um data frame pronto como tabela.
# 1a chamada: mostra no Console. 2a: grava o .tex (com notas).
# 3a: grava o .md para o relatorio html (sem notas; a nota vai no Rmd).
datasummary_df(tab_bal, notes = notas_bal)
datasummary_df(tab_bal, notes = notas_bal,
               output = file.path(TABDIR, "q1_balanco.tex"))
datasummary_df(tab_bal, output = file.path(TABDIR, "q1_balanco.md"))

# ---- 1.3 ITT ---------------------------------------------------------------
# m1: sem controles. m2: com idade, sexo e tamanho da familia 
m1 <- feols(enroll ~ progresa, cluster = ~ localidade, data = base)
m2 <- feols(enroll ~ progresa + idade + mulher + tam_dom, cluster = ~ localidade,
            data = base)
summary(m1)
summary(m2)

# coef_map escolhe quais coeficientes aparecem (e em que ordem) e da o rotulo
rotulos_itt <- c(progresa = "Progresa",
                 idade    = "Idade",
                 mulher   = "Menina",
                 tam_dom  = "Tamanho da família")
notas_itt <- c("Nota: MQO da matrícula escolar em 1998 (0/1); erros-padrão clusterizados na localidade entre parênteses.",
               fonte_q1)

tab_itt <- list("Sem controles" = m1, "Com controles" = m2)

# gof_map = "nobs": no rodape so o numero de observacoes; fmt = 4 casas decimais
modelsummary(tab_itt, stars = TRUE, gof_map = "nobs", coef_map = rotulos_itt,
             fmt = 4, notes = notas_itt)
modelsummary(tab_itt, stars = TRUE, gof_map = "nobs", coef_map = rotulos_itt,
             fmt = 4, notes = notas_itt,
             output = file.path(TABDIR, "q1_itt.tex"))

# Versao .md (relatorio html): sem notas e sem legenda de estrelas dentro da
# tabela; nota, significancia e fonte vao abaixo, como texto, no Rmd.
# options() devolve as opcoes antigas, que sao restauradas logo depois.
op_antigas <- options(modelsummary_stars_note = FALSE)
modelsummary(tab_itt, stars = TRUE, gof_map = "nobs", coef_map = rotulos_itt,
             fmt = 4, output = file.path(TABDIR, "q1_itt.md"))
options(op_antigas)