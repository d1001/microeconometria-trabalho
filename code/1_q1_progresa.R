# =============================================================================
# 1_q1_progresa.R — Questao 1: RCT na pratica (Progresa)
# Objetivo : balanceamento, ITT, heterogeneidade + MHT e calculo de poder.
# Autores  : Eduardo Giacomolli (responsavel) — revisão: Henrique Tanabe Japiassú
# Inputs   : input/progresa_sample.csv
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

# ---- 1.4 Heterogeneidade e testes multiplos --------------------------------
# Seis subgrupos: sexo (2) x faixa de idade (3)
# cut() corta a idade em faixas: breaks = c(5, 11, 14, 17) gera os
# intervalos (5,11], (11,14] e (14,17], ou seja, 6-11, 12-14 e 15-17.
base_het <- base |>
  filter(!is.na(mulher)) |>
  mutate(faixa = cut(idade, breaks = c(5, 11, 14, 17),
                     labels = c("6 a 11", "12 a 14", "15 a 17")),
         sexo  = if_else(mulher == 1, "Meninas", "Meninos"),
         grupo = paste(sexo, faixa, "anos"))
glimpse(base_het)

# Tamanho de cada subgrupo 
base_het |>
  count(sexo, faixa)

# Um ITT sem controles por subgrupo, com cluster na localidade.
# group_by() separa a base nos 6 grupos; group_modify() roda a funcao em cada
# pedaco e junta os resultados.
# broom::tidy(m, conf.int = TRUE) transforma a regressao numa tabela 
het <- base_het |>
  group_by(sexo, faixa, grupo) |>
  group_modify(\(d, g) {
    m <- feols(enroll ~ progresa, cluster = ~ localidade, data = d)
    broom::tidy(m, conf.int = TRUE) |>
      filter(term == "progresa") |>
      mutate(n = nobs(m))
  }) |>
  ungroup()
het

# Figura: 
# geom_vline marca o zero; position_dodge separa meninas e meninos na mesma
# faixa para os pontos nao ficarem um em cima do outro.
g_het <- ggplot(het, aes(x = estimate, y = faixa, colour = sexo, shape = sexo)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_pointrange(aes(xmin = conf.low, xmax = conf.high),
                  position = position_dodge(width = 0.5)) +
  labs(x = "ITT sobre a matrícula em 1998 (IC de 95%)",
       y = "Faixa de idade (anos)",
       colour = NULL, shape = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
g_het

ggsave(file.path(FIGDIR, "q1_heterogeneidade.pdf"), g_het, width = 7, height = 4.5)
ggsave(file.path(FIGDIR, "q1_heterogeneidade.png"), g_het, width = 7, height = 4.5, dpi = 300)

# Correcao dos 6 p-valores com p.adjust():
# Os p-valores ajustados sao comparados direto com 0,05.
mht <- het |>
  transmute(Subgrupo   = grupo,
            ITT        = estimate,
            Original   = p.value,
            Bonferroni = p.adjust(p.value, method = "bonferroni"),
            Holm       = p.adjust(p.value, method = "holm"),
            BH         = p.adjust(p.value, method = "BH"))
mht

# Contagem de p-valores abaixo de 0,05 em cada coluna 
mht |>
  summarise(across(Original:BH, \(p) sum(p < 0.05)))

tab_mht <- mht |>
  mutate(across(ITT:BH, \(x) sprintf("%.4f", x)))
notas_mht <- c("Nota: ITT (MQO sem controles) por subgrupo, com erros clusterizados na localidade. Colunas 3 a 6: p-valor original e corrigido por Bonferroni, Holm e Benjamini-Hochberg (BH) para os seis testes.",
               fonte_q1)

datasummary_df(tab_mht, notes = notas_mht)
datasummary_df(tab_mht, notes = notas_mht,
               output = file.path(TABDIR, "q1_mht.tex"))
datasummary_df(tab_mht, output = file.path(TABDIR, "q1_mht.md"))

# ---- 1.5 Poder --------------------------------------------------------------
# Quantas localidades seriam necessarias para detectar metade do ITT estimado,
# com alfa = 0,05, poder = 0,80 e m = 50 criancas por localidade, para
# ICC (rho) = 0,05, 0,10 e 0,15.
tau_hat <- coef(m2)[["progresa"]]
m       <- 50
d       <- (tau_hat / 2) / sd(base$enroll)                       # MDE em desvios-padrao
n       <- pwr.t.test(d = d, sig.level = 0.05, power = 0.80)$n   # por braco, sem cluster
c(tau_hat = tau_hat, d = d, n_por_braco = n)

poder <- tibble(rho = c(0.05, 0.10, 0.15)) |>
  mutate(DE            = 1 + (m - 1) * rho,
         n_braco       = n,
         N_localidades = ceiling(2 * n * DE / m))
poder

tab_poder <- poder |>
  transmute(ICC                                = sprintf("%.2f", rho),
            `Design effect`                    = sprintf("%.2f", DE),
            `Crianças por braço (sem cluster)` = sprintf("%.0f", ceiling(n_braco)),
            `Localidades (total)`              = as.character(N_localidades))
notas_poder <- c(sprintf("Nota: localidades necessárias para detectar metade do ITT com controles (MDE = %.4f; d = %.4f desvio-padrão), com alfa = 0,05, poder = 0,80 e 50 crianças por localidade. Total = 2 x n x DE / m, arredondado para cima.",
                         tau_hat / 2, d),
                 fonte_q1)

datasummary_df(tab_poder, notes = notas_poder)
datasummary_df(tab_poder, notes = notas_poder,
               output = file.path(TABDIR, "q1_poder.tex"))
datasummary_df(tab_poder, output = file.path(TABDIR, "q1_poder.md"))