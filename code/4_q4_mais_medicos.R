# =============================================================================
# 4_q4_mais_medicos.R — Questao 4: DiD moderno (Mais Medicos)
# Objetivo : event study TWFE e Callaway-Sant'Anna (adesao escalonada 2013-2015).
# Autores  : Eduardo Giacomolli (responsavel) — revisao: Henrique Tanabe Japiassú
# Inputs   : input/SIA (DATASUS)/sia_ab_2010.csv a sia_ab_2018.csv (TabNet);
#            input/ppf_mais_medicos_serie_historica.csv (Ministerio da Saude);
#            BigQuery br_ibge_populacao.municipio (via basedosdados)
# Outputs  : tmp/q4_pop.rds, tmp/q4_painel.rds;
#            output/figuras/q4_es_twfe.pdf e .png, q4_es_cs.pdf e .png;
#            output/tabelas/q4_twfe.tex e .md, q4_cs.tex e .md
# =============================================================================

set.seed(20261203)

# ---- 0a. SIA-SUS: atendimentos de atencao basica (TabNet) -------------------
# Por que TabNet: a tabela br_ms_sia.producao_ambulatorial do
# basedosdados so comeca em nov/2012, e o painel precisa de 2010-2018.
# Nove arquivos exportados do TabNet do DATASUS, UM POR ANO, salvos em
# input/SIA (DATASUS)/ como sia_ab_2010.csv, ..., sia_ab_2018.csv. Em cada um:
#   tabela "Producao Ambulatorial do SUS - Brasil - por local de atendimento"
#   (a partir de 2008);
#   Linha = Municipio; Coluna = Nao ativa; Conteudo = Qtd.aprovada;
#   Periodos = Jan a Dez do ano do arquivo;
#   Selecao: Complexidade = Atencao Basica;
#   botao "Mostra" e depois "Copia como .CSV".
# O arquivo do TabNet nao e uma tabela limpa.

# Funcao que le UM arquivo do TabNet e devolve municipio, ano e atendimentos.
ler_tabnet <- function(arq) {
  linhas <- read_lines(arq, locale = locale(encoding = "latin1"))
  dados  <- linhas[str_detect(linhas, '^"\\d{6} ')]
  m      <- str_match(dados, '^"(\\d{6}) [^"]*";([^;]+)')
  tibble(id_mun6  = m[, 2],
         ano      = as.integer(str_extract(basename(arq), "\\d{4}")),
         atend_ab = as.numeric(if_else(m[, 3] == "-", "0", m[, 3])))
}

# list.files() acha os 9 arquivos pelo padrao do nome; map() aplica a funcao
# em cada um e list_rbind() empilha os resultados numa tabela so.
# "000000 Ignorado ou exterior" nao e municipio: sai no filter.
arqs_sia <- list.files(file.path(INPDIR, "SIA (DATASUS)"),
                       pattern = "^sia_ab_\\d{4}\\.csv$", full.names = TRUE)
arqs_sia

sia <- map(arqs_sia, ler_tabnet) |>
  list_rbind() |>
  filter(id_mun6 != "000000")
glimpse(sia)

# Conferencia: deve haver 9 anos (2010-2018). O numero de municipios varia
# de ano para ano porque os que tiveram zero atendimento nao aparecem.
# stopifnot() interrompe o script com erro se faltar algum ano.
sia |>
  count(ano)
stopifnot(all(2010:2018 %in% sia$ano))

# ---- 0b. Populacao municipal (IBGE, via basedosdados) -----------------------
# Consulta pequena (a tabela tem ~5 MB). Roda uma vez e guarda em tmp/.
# id_municipio aqui tem 7 digitos; o SIA e o Mais Medicos usam 6. O 7o digito
# e so verificador, entao basta cortar os 6 primeiros para juntar as bases.
arq_pop <- file.path(TMPDIR, "q4_pop.rds")

if (!file.exists(arq_pop)) {
  query <- "
    SELECT ano, sigla_uf, id_municipio, populacao
    FROM `basedosdados.br_ibge_populacao.municipio`
    WHERE ano BETWEEN 2010 AND 2018
    ORDER BY id_municipio, ano
  "
  pop <- read_sql(query)     # read_sql() e do pacote basedosdados
  saveRDS(pop, arq_pop)
}
pop <- readRDS(arq_pop) |>
  mutate(across(where(bit64::is.integer64), as.numeric),   # INT64 -> numero
         id_mun6 = str_sub(id_municipio, 1, 6))
glimpse(pop)

# ---- 0c. Mais Medicos: ano de adesao (serie historica do Ministerio) --------
# Arquivo ppf_mais_medicos_serie_historica.csv. Cada linha e um municipio
# numa data de referencia (dt_referencia), com o numero de medicos
# ativos por tipo. A primeira data e 29/11/2013; 
# Colunas:
#   ibge = codigo IBGE de 6 digitos; nos DSEI (distritos de saude indigena)
#     o codigo tem 1 a 3 digitos e nao e municipio: saem da base.
#   total_prof_ativos = soma de todas as colunas prof_*.
#   prof_provab = medicos do PROVAB, programa anterior (2011) que depois foi
#     incorporado ao Mais Medicos; nao conta como adesao ao Mais Medicos.
pmm_bruto <- read_delim(file.path(INPDIR, "ppf_mais_medicos_serie_historica.csv"),
                        delim = ";", col_types = cols(.default = col_character()))
glimpse(pmm_bruto)

# Limpeza:
#   filter: so codigos de 6 digitos (municipios);
#   data: dt_referencia vem como "29/11/2013"; dmy() (lubridate) le dia/mes/ano;
#   across(starts_with("prof_"), total_...): colunas de contagem viram numero;
#   medicos_pmm = total de ativos menos os do PROVAB.
pmm <- pmm_bruto |>
  filter(str_detect(ibge, "^\\d{6}$")) |>
  mutate(data = dmy(dt_referencia),
         across(c(starts_with("prof_"), total_prof_ativos), as.numeric),
         medicos_pmm = total_prof_ativos - prof_provab)
glimpse(pmm)

# Ano de adesao = ano da PRIMEIRA data em que o municipio aparece com pelo
# menos um medico do programa (medicos_pmm > 0).
# Municipio que nunca teve medico do programa fica com ano_adesao = NA.
# (Ha alguns valores negativos na base original, erros de registro; como a
# regra e "> 0", eles nao contam como medico.)
# if (any(...)) evita o aviso do min() quando o municipio nunca teve medico.
adesao <- pmm |>
  group_by(id_mun6 = ibge) |>
  summarise(ano_adesao = if (any(medicos_pmm > 0))
    year(min(data[medicos_pmm > 0])) else NA_real_)
glimpse(adesao)

# Quantos municipios em cada ano de adesao (NA = nunca teve medico)
adesao |>
  count(ano_adesao)

# ---- 1. Painel municipio x ano ----------------------------------------------
# Junta as tres bases pelo codigo de 6 digitos 
#   pop (todos os municipios x anos) + SIA (atendimentos) + adesao (g).
# Passo a passo do mutate():
#   atend_ab NA vira 0: o municipio existe (tem populacao), mas nao aparece
#             no TabNet naquele ano, ou seja, teve zero atendimento aprovado
#             de atencao basica no SIA
#   atend   = atendimentos da atencao basica por mil habitantes (outcome).
#   g       = ano de adesao; 0 para quem nunca aderiu. 
#   g > 2018 vira 0: quem recebeu o primeiro medico depois do fim do painel
#             nunca aparece tratado entre 2010 e 2018 e entra como controle.
#   id_mun  = codigo como numero, porque o att_gt exige idname numerico.
#   ano_rel = tempo relativo a adesao (ano - g): -1 e o ano anterior a adesao,
#             0 o ano da adesao, 1 o seguinte etc. Os nunca tratados recebem
#             -1000
base <- pop |>
  left_join(sia,    by = c("id_mun6", "ano")) |>
  left_join(adesao, by = "id_mun6") |>
  mutate(atend_ab = replace_na(atend_ab, 0),
         atend    = atend_ab * 1000 / populacao,
         g        = replace_na(ano_adesao, 0),
         g        = if_else(g > 2018, 0, g),
         id_mun   = as.numeric(id_mun6),
         ano_rel  = if_else(g > 0, ano - g, -1000))
glimpse(base)

# Coortes de 2016 a 2018 saem da amostra
# contagem de quantos municipios saem (so mostra no Console):
base |>
  distinct(id_mun6, g) |>
  filter(g %in% 2016:2018) |>
  count(g)

# o corte de fato: "base <-" grava o resultado de volta em base
base <- base |>
  filter(!g %in% 2016:2018)
glimpse(base)

# Conferencia: quantos anos com outcome valido cada municipio tem (de 0 a 9).
# Com o zero reposto, so falta outcome quando o municipio nao existia ainda
base |>
  group_by(id_mun6) |>
  summarise(anos = sum(!is.na(atend) & is.finite(atend))) |>
  count(anos)

# Painel balanceado: so ficam os municipios com os 9 anos (2010-2018).
# group_by() + filter(): a condicao e avaliada dentro de cada municipio, e o
# municipio inteiro (as 9 linhas) sai se a condicao for falsa.
base <- base |>
  group_by(id_mun6) |>
  filter(sum(!is.na(atend) & is.finite(atend)) == 9) |>
  ungroup()
glimpse(base)

# Conferencias do painel final:
# (1) quantos municipios em cada coorte (g = 0 sao os nunca tratados);
base |>
  distinct(id_mun6, g) |>
  count(g)
# (2) quais tempos relativos existem entre os tratados e quantas observacoes
#     ha em cada um. 
base |>
  filter(g > 0) |>
  count(ano_rel)

saveRDS(base, file.path(TMPDIR, "q4_painel.rds"))

# Texto da fonte, repetido embaixo das tabelas e figuras da Q4
# (padrao ABNT combinado: titulo em cima, nota e fonte embaixo)
fonte_q4 <- "Fonte: elaborado pelos autores com dados do SIA-SUS (DATASUS/TabNet), da população municipal do IBGE (Base dos Dados) e da série histórica do Programa Mais Médicos (Ministério da Saúde)."

# ---- 4.1 Event study TWFE ---------------------------------------------------
# feols() (fixest) com:
#   i(ano_rel, ref = c(-1, -1000)): cria uma dummy para cada valor de ano_rel
#     (um coeficiente por ano relativo). ref tira duas categorias:
#       -1    = ano anterior a adesao, a base de comparacao;
#       -1000 = os nunca tratados, que entram so para ajudar a estimar os
#               efeitos fixos de ano (servem de controle) e nao tem coeficiente.
ev <- feols(atend ~ i(ano_rel, ref = c(-1, -1000)) | id_mun + ano,
            cluster = ~ id_mun, data = base)
summary(ev)

# iplot() (fixest) desenha os coeficientes do event study com IC de 95%:
# Argumentos usados:
#   main = "": sem titulo (o titulo vai no \caption do relatorio);
#   xlab / ylab: nomes dos eixos horizontal e vertical; "\n" quebra a linha
#     para o rotulo do eixo vertical nao sair cortado;
#   par(mar = c(baixo, esquerda, cima, direita)): margens em linhas de texto;
#     a de cima fica pequena porque nao ha titulo, e a da esquerda maior por
#     causa do rotulo em duas linhas.
fig_twfe <- function() {
  par(mar = c(4.5, 5.5, 1, 1))
  iplot(ev, main = "",
        xlab = "Anos em relação à adesão",
        ylab = "Atendimentos na atenção básica\npor mil habitantes (IC de 95%)")
}
fig_twfe()

pdf(file.path(FIGDIR, "q4_es_twfe.pdf"), width = 7, height = 4.5)
fig_twfe()
dev.off()
png(file.path(FIGDIR, "q4_es_twfe.png"), width = 7, height = 4.5,
    units = "in", res = 300)
fig_twfe()
dev.off()

# Tabela do event study TWFE: coeficiente, erro-padrao e p-valor.
# Os nomes dos coeficientes vem como "ano_rel::-5". O coef_map troca cada nome
# so pelo numero do ano ("-5") e mantem a ordem do modelo (-5, ..., 5):
# O -1 nao aparece porque e a referencia (nao tem coeficiente); isso vai na nota.
termos_twfe  <- names(coef(ev))
rotulos_twfe <- setNames(
  as.character(parse_number(str_remove(termos_twfe, "ano_rel::"))),
  termos_twfe)

notas_twfe <- c("Nota: event study por TWFE dos atendimentos na atenção básica por mil habitantes, com efeitos fixos de município e de ano; referência: ano anterior à adesão (ano relativo -1). Erros-padrão clusterizados no município entre parênteses e p-valores entre colchetes.",
                fonte_q4)
tab_twfe <- list("TWFE" = ev)

tt_twfe <- modelsummary(tab_twfe, statistic = c("({std.error})", "[{p.value}]"),
                        stars = TRUE, gof_map = "nobs", coef_map = rotulos_twfe,
                        fmt = 3, notes = notas_twfe, output = "tinytable")
colnames(tt_twfe)[1] <- "Ano relativo"
tt_twfe
save_tt(tt_twfe, file.path(TABDIR, "q4_twfe.tex"), overwrite = TRUE)

# Versao .md: sem notas e sem legenda de estrelas (vao no Rmd, abaixo da tabela)
op_antigas <- options(modelsummary_stars_note = FALSE)
tt_twfe_md <- modelsummary(tab_twfe, statistic = c("({std.error})", "[{p.value}]"),
                           stars = TRUE, gof_map = "nobs", coef_map = rotulos_twfe,
                           fmt = 3, output = "tinytable")
options(op_antigas)
colnames(tt_twfe_md)[1] <- "Ano relativo"
save_tt(tt_twfe_md, file.path(TABDIR, "q4_twfe.md"), overwrite = TRUE)

# ---- 4.2 Callaway e Sant'Anna -----------------------------------------------
# att_gt() estima um ATT(g, t) para cada par coorte x ano: compara a variacao
# do outcome da coorte g entre o ano g - 1 e o ano t com a variacao dos nunca
# tratados no mesmo periodo.
# base_period = "universal": todos os anos, inclusive os anteriores a adesao,
#   sao comparados com o ano g - 1 (ano relativo -1), a mesma referencia do
#   TWFE do item 4.1. O padrao ("varying") compararia cada ano pre-adesao com
#   o ano imediatamente anterior, e os pre-periodos nao seriam comparaveis.
# Os erros-padrao vem de bootstrap (sorteio): por isso o set.seed() no topo.
cs <- att_gt(yname = "atend", tname = "ano", idname = "id_mun", gname = "g",
             control_group = "nevertreated", base_period = "universal",
             data = base)
summary(cs)

# aggte(type = "dynamic") junta os ATT(g, t) pelo tempo desde a adesao
# (e = t - g), fazendo a media entre as coortes ponderada pelo tamanho de
# cada uma. O resultado tem o mesmo formato de um event study.
es <- aggte(cs, type = "dynamic")
summary(es)

# Grafico no mesmo estilo do item 4.1. O iplot() so aceita modelos do fixest;
# o coefplot() (tambem do fixest) desenha igual, mas aceita numeros soltos.
# O ano -1 e a referencia: estimativa 0 e erro NA. replace_na(..., 0) poe o
# intervalo dele em zero, para aparecer como um ponto no 0, como no iplot().
lim_inf <- replace_na(es$att.egt - es$crit.val.egt * es$se.egt, 0)
lim_sup <- replace_na(es$att.egt + es$crit.val.egt * es$se.egt, 0)
fig_cs <- function() {
  par(mar = c(4.5, 5.5, 1, 1))
  coefplot(setNames(es$att.egt, es$egt), ci_low = lim_inf, ci_high = lim_sup,
           x = es$egt, main = "",
           xlab = "Anos em relação à adesão",
           ylab = "Atendimentos na atenção básica\npor mil habitantes (IC de 95%)")
}
fig_cs()

pdf(file.path(FIGDIR, "q4_es_cs.pdf"), width = 7, height = 4.5)
fig_cs()
dev.off()
png(file.path(FIGDIR, "q4_es_cs.png"), width = 7, height = 4.5,
    units = "in", res = 300)
fig_cs()
dev.off()

# Tabela do Callaway-Sant'Anna. O objeto do aggte nao e um modelo que o
# modelsummary reconheca, entao os numeros vao num "modelsummary_list":
#   tidy   = uma linha por coeficiente (term, estimate, std.error, p.value);
#   glance = estatisticas de rodape (aqui so o N de observacoes do painel).
# O aggte guarda: egt = ano relativo; att.egt = estimativa; se.egt = erro.
# A ultima linha e o ATT medio depois da adesao (overall.att / overall.se),
# o "Overall" do summary(es). 
# O did nao devolve p-valor por ano relativo; ele e calculado pela normal:
#   p = 2 x P(Z > |estimativa / erro|)  ->  2 * pnorm(-abs(z)).
# Esse p-valor e ponto a ponto, as barras do grafico sao bandas simultaneas (todos os anos juntos), por isso podem nao bater 100%.
cs_ms <- list(
  tidy = tibble(term      = c(as.character(es$egt), "Média (0 a 5)"),
                estimate  = c(es$att.egt, es$overall.att),
                std.error = c(es$se.egt,  es$overall.se)) |>
    filter(!is.na(std.error)) |>   # tira o -1 (referencia), como na tabela do TWFE
    mutate(p.value = 2 * pnorm(-abs(estimate / std.error))),
  glance = tibble(nobs = nrow(base)))
class(cs_ms) <- "modelsummary_list"

notas_cs <- c("Nota: estimador de Callaway e Sant'Anna dos atendimentos na atenção básica por mil habitantes, com municípios que nunca aderiram como controle, agregado por tempo desde a adesão; referência: ano anterior à adesão (ano relativo -1); a última linha é o ATT médio dos anos relativos 0 a 5. Erros-padrão clusterizados no município entre parênteses e p-valores entre colchetes.",
              fonte_q4)
tab_cs <- list("Callaway e Sant'Anna" = cs_ms)

tt_cs <- modelsummary(tab_cs, statistic = c("({std.error})", "[{p.value}]"),
                      stars = TRUE, gof_map = "nobs", fmt = 3,
                      notes = notas_cs, output = "tinytable")
colnames(tt_cs)[1] <- "Ano relativo"
tt_cs
save_tt(tt_cs, file.path(TABDIR, "q4_cs.tex"), overwrite = TRUE)

op_antigas <- options(modelsummary_stars_note = FALSE)
tt_cs_md <- modelsummary(tab_cs, statistic = c("({std.error})", "[{p.value}]"),
                         stars = TRUE, gof_map = "nobs", fmt = 3,
                         output = "tinytable")
options(op_antigas)
colnames(tt_cs_md)[1] <- "Ano relativo"
save_tt(tt_cs_md, file.path(TABDIR, "q4_cs.md"), overwrite = TRUE)
