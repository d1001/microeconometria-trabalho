# =============================================================================
# 5_q5_mini_artigo.R - Questao 5: mini-artigo com IA
# Objetivo : Q5 - efeito da inclusao no Anexo I do Decreto 7.713/2012 sobre as
#            importacoes por NCM-8 (SDID; ver RESEARCH_BRIEF.md)
# Autores  : Eduardo Giacomolli, Henrique Tanabe Japiassú
# Data     : criado em 25/11/2026; ultima revisao em 05/12/2026
# Inputs   : BigQuery basedosdados.br_me_comex_stat (ncm_importacao,
#            ncm_exportacao); basedosdados.br_bd_diretorios_mundo
#            (nomenclatura_comum_mercosul); input/ncm_completa.xlsx
#            (Rastreador NCM)
# Outputs  : tmp/q5_importacao.rds, tmp/q5_exportacao.rds,
#            tmp/q5_ncm_desc.rds, tmp/q5_sdid_<espec>.rds (cache do SDID);
#            output/tabelas/q5_*.tex; output/figuras/q5_*.pdf
# Fluxo IA : prompts em misc/prompts.md; decisoes em misc/MEMORY.md
# =============================================================================

set.seed(20261203)

# ---- 0. Dados ---------------------------------------------------------------

arq_imp <- file.path(TMPDIR, "q5_importacao.rds")
arq_exp <- file.path(TMPDIR, "q5_exportacao.rds")

if (!file.exists(arq_imp)) {
  # Importacoes FOB (US$) por NCM-8 e ano, caps. 29 e 30 de 2007-2016.
  # Soma meses, paises e UFs. Sem sorteio; o ORDER BY fixa a ordem das linhas.
  query_imp <- "
    SELECT ano, id_ncm, SUM(valor_fob_dolar) AS valor_fob
    FROM `basedosdados.br_me_comex_stat.ncm_importacao`
    WHERE ano BETWEEN 2007 AND 2016
      AND SUBSTR(id_ncm, 1, 2) IN ('29', '30')
    GROUP BY ano, id_ncm
    ORDER BY id_ncm, ano
  "
  saveRDS(read_sql(query_imp), arq_imp)
}

if (!file.exists(arq_exp)) {
  # Exportacoes 2007-2011: so para a robustez (ii), capacidade nacional
  query_exp <- "
    SELECT ano, id_ncm, SUM(valor_fob_dolar) AS valor_fob
    FROM `basedosdados.br_me_comex_stat.ncm_exportacao`
    WHERE ano BETWEEN 2007 AND 2011
      AND SUBSTR(id_ncm, 1, 2) IN ('29', '30')
    GROUP BY ano, id_ncm
    ORDER BY id_ncm, ano
  "
  saveRDS(read_sql(query_exp), arq_exp)
}

arq_desc <- file.path(TMPDIR, "q5_ncm_desc.rds")

if (!file.exists(arq_desc)) {
  # Descricao de cada NCM-8 (tabela de NCM do Comex Stat): so para marcar os
  # codigos residuais "Outros" da robustez (vi)
  query_desc <- "
    SELECT id_ncm, nome_ncm_portugues AS nome_ncm
    FROM `basedosdados.br_bd_diretorios_mundo.nomenclatura_comum_mercosul`
    WHERE SUBSTR(id_ncm, 1, 2) IN ('29', '30')
    ORDER BY id_ncm
  "
  saveRDS(read_sql(query_desc), arq_desc)
}

imp  <- readRDS(arq_imp)
exp  <- readRDS(arq_exp)
desc <- readRDS(arq_desc)
glimpse(imp)
glimpse(exp)
glimpse(desc)

# ---- 0b. Tratados: Anexo I do Decreto 7.713/2012 ----------------------------
# Fonte: Anexo I do Decreto 7.713, de 3/4/2012 (planalto.gov.br), coluna
# "Codigo TIPI" (= NCM 2012), Grupos 1 a 6. Codigos unicos dos caps. 29 e 30;
# os dos caps. 28, 35, 39 e 96 ficam fora (sem controle comparavel).
tratados <- c(
  # Cap. 29 (28 codigos)
  "29225050", "29225099", "29332121", "29332919", "29333915", "29333999",
  "29334990", "29335340", "29335904", "29335919", "29335941", "29335949",
  "29339122", "29339932", "29339939", "29339949", "29349910", "29349922",
  "29349927", "29349931", "29349939", "29349993", "29349999", "29350025",
  "29371100", "29371990", "29411020", "29419033",
  # Cap. 30 (31 codigos)
  "30012090", "30019010", "30019090", "30021023", "30021029", "30021036",
  "30021038", "30021039", "30029090", "30029092", "30041012", "30042051",
  "30042052", "30043100", "30043911", "30043912", "30043926", "30043927",
  "30043981", "30049019", "30049039", "30049042", "30049061", "30049064",
  "30049068", "30049069", "30049072", "30049077", "30049078", "30049079",
  "30049099"
)
#Trava o script se alguém apagar ou duplicar um código por engano. Exige 59 
#códigos, nenhum repetido, todos com 8 dígitos
stopifnot(length(tratados) == 59, !anyDuplicated(tratados),
          all(nchar(tratados) == 8))
table(substr(tratados, 1, 2))

# Faixa de margem (Anexo I): Grupo 1 = 8%; Grupos 2 e 3 = 20%; Grupos 5 e 6 =
# 20% normal + 5% adicional (25%). Quatro codigos do cap. 30 juntam produtos
# do Grupo 1 e do Grupo 2 (margem ambigua): continuam tratados, mas ficam fora
# da heterogeneidade por faixa.
faixa_8  <- c("30043100", "30043927", "30043981", "30049042")
faixa_25 <- c("29371100", "30012090", "30019010", "30019090", "30021023",
              "30021029", "30021036", "30021038", "30021039", "30029090",
              "30029092", "30043911", "30043912", "30049019")
faixa_conflito <- c("30049039", "30049068", "30049069", "30049099")
stopifnot(all(c(faixa_8, faixa_25, faixa_conflito) %in% tratados))

margem <- tibble(ncm = tratados) %>%
  mutate(faixa = case_when(ncm %in% faixa_8        ~ "8%",
                           ncm %in% faixa_25       ~ "25%",
                           ncm %in% faixa_conflito ~ "8% e 20%",
                           TRUE                    ~ "20%"))
count(margem, faixa)

# Lista tratados que nao aparecem nas importacoes (antes e depois de 2012)
setdiff(tratados, imp$id_ncm[imp$ano <= 2011])
setdiff(tratados, imp$id_ncm[imp$ano >= 2012])

# ---- 0c. Correspondencia NCM 2007 -> 2012 (Rastreador NCM, SE-Camex) -------
# input/ncm_completa.xlsx: baixado a mao (ver README). Cada linha liga um
# codigo as versoes da NCM de 1996 a 2022. Ficam so os pares 1:1 entre 2007
# e 2012 (nem desdobrados, nem agrupados); 95 mudam so de numero.
ncm <- read_excel(file.path(INPDIR, "ncm_completa.xlsx"), col_types = "text")
glimpse(ncm)

corresp <- ncm %>%
  transmute(ncm07 = str_remove_all(NCM_2007, fixed(".")),
            ncm12 = str_remove_all(NCM_2012, fixed("."))) %>%
  distinct() %>%
  add_count(ncm07, name = "n07") %>%
  add_count(ncm12, name = "n12") %>%
  filter(n07 == 1, n12 == 1) %>%
  select(ncm07, ncm12) %>%
  filter(str_sub(ncm12, 1, 2) %in% c("29", "30"))
glimpse(corresp)

sum(corresp$ncm07 != corresp$ncm12)   # mudam so de numero
sum(tratados %in% corresp$ncm12)      # tratados que ficam
setdiff(tratados, corresp$ncm12)      # tratados que saem

# Cobertura (descritivo, nao entra no tau): parcela do valor importado em 2012
# pelos 59 codigos do Anexo (ja na NCM 2012) que fica nos tratados com par 1:1
imp %>%
  mutate(ano = as.integer(ano), valor_fob = as.numeric(valor_fob)) %>%
  filter(ano == 2012, id_ncm %in% tratados) %>%
  summarise(cobertura = sum(valor_fob[id_ncm %in% corresp$ncm12]) /
                        sum(valor_fob))

# ---- 0d. Painel NCM x ano (2007-2016) ---------------------------------------

# Antes de 2012 o Comex usa a NCM 2007: traduz pelo par 1:1. De 2012 em diante
# ja esta na NCM 2012 (vale ate 2016). Anos sem registro viram zero.
# Outcome: y = importacao / media 2007-2011 do proprio NCM (aceita zero).
imp_pre <- imp %>%
  mutate(ano = as.integer(ano), valor_fob = as.numeric(valor_fob)) %>%
  filter(ano <= 2011) %>%
  inner_join(corresp, by = c("id_ncm" = "ncm07")) %>%
  transmute(ncm = ncm12, ano, valor_fob)

imp_pos <- imp %>%
  mutate(ano = as.integer(ano), valor_fob = as.numeric(valor_fob)) %>%
  filter(ano >= 2012, id_ncm %in% corresp$ncm12) %>%
  transmute(ncm = id_ncm, ano, valor_fob)

painel <- bind_rows(imp_pre, imp_pos) %>%
  complete(ncm, ano = 2007:2016, fill = list(valor_fob = 0)) %>%
  group_by(ncm) %>%
  mutate(media_pre = mean(valor_fob[ano <= 2011])) %>%
  ungroup()

n_distinct(painel$ncm)                          # NCMs antes do filtro
n_distinct(painel$ncm[painel$media_pre == 0])   # saem: media pre zero

painel <- painel %>%
  filter(media_pre > 0) %>%
  mutate(y       = valor_fob / media_pre,
         tratado = ncm %in% tratados,
         pos     = ano >= 2012,
         cap     = str_sub(ncm, 1, 2)) %>%
  arrange(ncm, ano)

stopifnot(all(count(painel, ncm)$n == 10))      # painel balanceado
glimpse(painel)
painel %>% distinct(ncm, tratado, cap) %>% count(tratado, cap)

# Principal: piso de US$ 10 mil/ano na media pre (decidido em 05/12, antes de
# estimar). Abaixo do menor tratado (US$ 12,7 mil): nenhum tratado sai.
# Robustez (iv): painel_sem_piso (so media pre positiva).
painel_sem_piso <- painel
painel <- painel_sem_piso %>% filter(media_pre >= 10000)

stopifnot(sum(distinct(painel, ncm, tratado)$tratado) == 44)
n_distinct(painel_sem_piso$ncm) - n_distinct(painel$ncm)   # saem pelo piso
painel %>% distinct(ncm, tratado, cap) %>% count(tratado, cap)

# ---- 0e. Marcas das robustezes ----------------------------------------------
# (i) controle no mesmo SH6 de algum codigo do Anexo (os 59, inclusive os que
#     sairam pela NCM: continuam tratados). SH6 = 6 primeiros digitos da NCM.
# (ii) exportacao positiva em 2007-2011 (proxy de capacidade nacional); exp
#     esta na NCM 2007 e passa pela mesma correspondencia 1:1.
# (iii) so o cap. 30: usa a coluna cap.
# (v) sem 2011 (antecipacao) e 2012 (decreto so a partir de abril): painel_v,
#     criado abaixo. Mesmos NCMs e mesmo y da principal (media 2007-2011).
# (vi) sem codigos residuais (tratados e controles): descricao do NCM comeca
#     com "Outros"/"Outras". Sao os codigos que mais misturam produtos.
# Heterogeneidade: um tau por subgrupo de tratados, sempre contra todos os
#     controles: (a) cap. 29 x cap. 30; (b) faixa de margem 8%, 20% e 25%.
sh6_tratados <- unique(str_sub(tratados, 1, 6))

exporta <- exp %>%
  mutate(valor_fob = as.numeric(valor_fob)) %>%
  inner_join(corresp, by = c("id_ncm" = "ncm07")) %>%
  group_by(ncm = ncm12) %>%
  summarise(exp_pre = sum(valor_fob)) %>%
  filter(exp_pre > 0)

painel <- painel %>%
  left_join(desc, by = c("ncm" = "id_ncm")) %>%
  left_join(margem, by = "ncm") %>%                         # faixa: NA nos controles
  mutate(sh6         = str_sub(ncm, 1, 6),
         mesmo_sh6   = !tratado & sh6 %in% sh6_tratados,   # (i)
         exporta_pre = ncm %in% exporta$ncm,                # (ii)
         outros      = str_detect(nome_ncm,                 # (vi)
                                  regex("^outr[ao]s?\\b", ignore_case = TRUE)))
stopifnot(!anyNA(painel$nome_ncm), nrow(painel) == 12950)
glimpse(painel)

# NCMs em cada robustez (tratados e controles)
u <- painel %>% distinct(ncm, tratado, cap, mesmo_sh6, exporta_pre, outros, faixa)
u %>% filter(!mesmo_sh6) %>% count(tratado)     # (i)
u %>% filter(exporta_pre) %>% count(tratado)    # (ii)
u %>% filter(cap == "30") %>% count(tratado)    # (iii)
u %>% filter(!outros) %>% count(tratado)        # (vi)

# Tratados em cada subgrupo da heterogeneidade (controles: os 1.251)
u %>% filter(tratado) %>% count(cap)            # (a)
u %>% filter(tratado) %>% count(faixa)          # (b)

# (v) pre 2007-2010 e pos 2013-2016. O y nao e renormalizado pela media
# 2007-2010: 4 controles teriam media zero e o y maximo iria de 131 a 6.187.
painel_v <- painel %>% filter(!ano %in% c(2011, 2012))
stopifnot(all(count(painel_v, ncm)$n == 8))     # painel balanceado
glimpse(painel_v)
painel_v %>% distinct(ncm, tratado) %>% count(tratado)   # (v)

# ---- 1. SDID principal e TWFE -----------------------------------------------
# Ideia do SDID (DiD sintetico) em palavras simples:
#   - Queremos saber o que teria acontecido com a importacao dos tratados se o
#     decreto nao existisse. Isso nao se observa, entao fabricamos um
#     "controle sintetico": uma media ponderada dos NCMs de controle, com
#     pesos (omega) escolhidos para que a media dos controles ande junto com
#     a media dos tratados antes de 2012.
#   - Alem dos pesos nos NCMs, o SDID da pesos aos anos pre (lambda): escolhe
#     quais anos de 2007-2011 servem melhor de "antes" na comparacao.
#   - O efeito (tau) e uma diferenca-em-diferencas: (tratados depois - antes)
#     menos (sintetico depois - antes). Se tau = 0,5, a importacao dos
#     tratados ficou 0,5 vez a media pre deles acima do que o sintetico preve.
#
# Erro-padrao (EP): mede quanto o tau mudaria por puro acaso. Duas contas:
#   - Placebo (EP principal): finge que alguns controles, sorteados, sao os
#     "tratados" e recalcula o tau; repete 200 vezes. Como esses falsos
#     tratados nao receberam o decreto, a variacao desses taus falsos mostra
#     o tamanho do acaso. Por ser sorteio, o set.seed() vem logo antes: assim
#     o mesmo sorteio se repete sempre que alguem rodar o codigo.
#   - Jackknife (conferencia): tira um NCM por vez, recalcula o tau e ve
#     quanto ele mexe. Se um NCM sozinho muda muito o tau, o EP sobe.
# IC de 95% = tau +- 1,96 x EP: faixa de valores compativeis com os dados.
# MDE = 2,8 x EP: menor efeito que o desenho conseguiria detectar na maioria
#   das vezes (80% de poder, teste de 5%). Serve para ler um resultado nulo.

# sdid_q5(): funcao que fazemos uma vez e usamos em todas as amostras.
# Entra: um painel (colunas ncm, ano, y, tratado), um nome curto (espec) e o
#   ano em que o tratamento comeca (2012; no placebo no tempo, 2010).
# Sai: uma linha com tau, os dois EPs, o IC, o MDE e quantos NCMs entraram.
sdid_q5 <- function(dados, espec, ano_trat = 2012) {
  # Arquivo onde o resultado fica guardado (cache). O placebo e lento (~1 s
  # por repeticao, ~4 min por amostra): roda uma vez e depois so le.
  arq <- file.path(TMPDIR, paste0("q5_sdid_", espec, ".rds"))
  # D = 1 quando o NCM e tratado E o ano ja e de tratamento; 0 no resto.
  # as.data.frame(): o synthdid nao entende tibble (acusa "no variation in
  # treatment"), entao convertemos para data.frame comum.
  df <- dados %>%
    transmute(ncm, ano, y, D = as.integer(tratado & ano >= ano_trat)) %>%
    as.data.frame()
  # panel.matrices() vira a tabela "longa" numa matriz Y: uma linha por NCM,
  # uma coluna por ano, com os tratados nas ultimas linhas. Tambem devolve
  # N0 (numero de controles) e T0 (numero de anos antes do tratamento).
  setup <- panel.matrices(df, unit = "ncm", time = "ano",
                          outcome = "y", treatment = "D")
  # So calcula se o arquivo ainda nao existe
  if (!file.exists(arq)) {
    # synthdid_estimate(): acha os pesos omega e lambda e calcula o tau
    est <- synthdid_estimate(setup$Y, setup$N0, setup$T0)
    # vcov() devolve a variancia; a raiz quadrada e o EP. O padrao do vcov()
    # e outro metodo (bootstrap), por isso dizemos qual queremos.
    set.seed(20261203)
    ep_placebo <- sqrt(vcov(est, method = "placebo"))
    ep_jack    <- sqrt(vcov(est, method = "jackknife"))
    saveRDS(list(est = est, ep_placebo = ep_placebo, ep_jack = ep_jack), arq)
  }
  res <- readRDS(arq)
  # Trava de seguranca: o arquivo guardado tem que ser da mesma amostra (a
  # mesma matriz Y). Se alguem mudar a amostra e esquecer de apagar o .rds,
  # o script para aqui em vez de usar um resultado velho.
  stopifnot(identical(attr(res$est, "setup")$Y, setup$Y))
  # Monta a linha de resultado. Em tibble(), uma coluna pode usar a anterior
  # (o IC e o MDE usam o tau e o ep_placebo calculados logo acima).
  tibble(espec,
         tau        = as.numeric(res$est),
         ep_placebo = as.numeric(res$ep_placebo),
         ep_jack    = as.numeric(res$ep_jack),
         ic_inf     = tau - 1.96 * ep_placebo,
         ic_sup     = tau + 1.96 * ep_placebo,
         mde        = 2.8 * ep_placebo,
         n_trat     = nrow(setup$Y) - setup$N0,   # linhas da matriz - controles
         n_ctrl     = setup$N0)
}

# Especificacao principal: 44 tratados e 1.251 controles, pre 2007-2011
res_principal <- sdid_q5(painel, "principal")
res_principal

# Le o objeto guardado para olhar os pesos (usado tambem na Figura 2):
#   lambda: peso de cada ano pre (soma 1);
#   omega: peso de cada controle; mostramos os 10 maiores.
est_principal <- readRDS(file.path(TMPDIR, "q5_sdid_principal.rds"))$est
round(attr(est_principal, "weights")$lambda, 3) %>%
  setNames(2007:2011)
summary(est_principal)$controls %>% head(10)

# TWFE (regressao com efeitos fixos), o metodo "classico", para comparar.
#   | ncm + ano: efeitos fixos. O de NCM tira o nivel proprio de cada produto;
#     o de ano tira choques que atingem todos no mesmo ano (ex.: cambio).
#   cluster = ~ncm: o EP considera que os 10 anos do mesmo NCM nao sao
#     independentes entre si (erros "agrupados" por NCM).
# (1) Event study: um coeficiente por ano para os tratados, sempre medido
#     contra 2011 (ultimo ano antes do decreto, ref = 2011). Os anos antes de
#     2011 servem de teste: se o decreto nao tinha comecado, deveriam ser ~0.
es_twfe <- feols(y ~ i(ano, tratado, ref = 2011) | ncm + ano,
                 cluster = ~ncm, data = painel)
summary(es_twfe)

# (2) Efeito medio: um coeficiente so, para D = 1 nos tratados em 2012-2016
twfe <- feols(y ~ D | ncm + ano, cluster = ~ncm,
              data = mutate(painel, D = as.integer(tratado & pos)))
summary(twfe)

# Poe o TWFE no mesmo formato da sdid_q5(), para entrar na Tabela 1. Aqui o
# EP e o clusterizado por NCM (fica na coluna ep_placebo so para a tabela
# ter a mesma estrutura) e nao existe jackknife (NA).
res_twfe <- tibble(espec      = "twfe",
                   tau        = unname(coef(twfe)["D"]),
                   ep_placebo = unname(se(twfe)["D"]),
                   ep_jack    = NA_real_,
                   ic_inf     = tau - 1.96 * ep_placebo,
                   ic_sup     = tau + 1.96 * ep_placebo,
                   mde        = 2.8 * ep_placebo,
                   n_trat     = n_distinct(painel$ncm[painel$tratado]),
                   n_ctrl     = n_distinct(painel$ncm[!painel$tratado]))
res_twfe

# ---- 1b. Robustezes (i)-(vi) ------------------------------------------------
# Robustez = repetir a mesma conta mudando a amostra, para ver se o tau
# depende de uma escolha nossa. Usa a mesma sdid_q5(); cada amostra tem seu
# proprio arquivo de cache. filter() fica so com as linhas que cumprem a
# condicao (as marcas foram criadas no bloco 0e):
#   (i)   !mesmo_sh6: tira controles "parentes" de um tratado (mesmo SH6);
#   (ii)  exporta_pre: so NCMs que o Brasil ja exportava (tem producao aqui);
#   (iii) cap == "30": so medicamentos (cap. 30);
#   (iv)  painel_sem_piso: sem o piso de US$ 10 mil na media pre;
#   (v)   painel_v: sem 2011 e 2012. A regra D = tratado & ano >= 2012 passa
#         a marcar 2013-2016, porque as linhas de 2011 e 2012 ja sairam;
#   (vi)  !outros: tira os codigos residuais "Outros/Outras".
# bind_rows() empilha as seis linhas numa tabela so.
res_robustez <- bind_rows(
  sdid_q5(filter(painel, !mesmo_sh6),  "rob_i"),
  sdid_q5(filter(painel, exporta_pre), "rob_ii"),
  sdid_q5(filter(painel, cap == "30"), "rob_iii"),
  sdid_q5(painel_sem_piso,             "rob_iv"),
  sdid_q5(painel_v,                    "rob_v"),
  sdid_q5(filter(painel, !outros),     "rob_vi"))
res_robustez

# ---- 1c. Heterogeneidade ----------------------------------------------------
# Heterogeneidade = o efeito e diferente entre tipos de tratado? Calcula um
# tau so com um subgrupo de tratados, sempre contra os mesmos 1.251 controles.
# filter(!tratado | condicao) le-se "fica se NAO e tratado OU se cumpre a
# condicao": todos os controles ficam, e dos tratados so os do subgrupo.
# (Nos controles a faixa e NA, mas como !tratado ja e TRUE, eles ficam.)
#   (a) cap. 29 (farmacos) x cap. 30 (medicamentos);
#   (b) faixa de margem 8%, 20% e 25%. Os 2 tratados com faixa "8% e 20%"
#       nao entram em nenhum grupo do corte (b).
res_het <- bind_rows(
  sdid_q5(filter(painel, !tratado | cap == "29"),    "het_cap29"),
  sdid_q5(filter(painel, !tratado | cap == "30"),    "het_cap30"),
  sdid_q5(filter(painel, !tratado | faixa == "8%"),  "het_f08"),
  sdid_q5(filter(painel, !tratado | faixa == "20%"), "het_f20"),
  sdid_q5(filter(painel, !tratado | faixa == "25%"), "het_f25"))

# Correcao de Holm para testes multiplos. Quando se fazem varios testes, a
# chance de pelo menos um dar "significativo" por puro acaso cresce (com 5
# testes independentes a 5%, passa de 20%). O Holm ordena os p-valores do
# menor para o maior, multiplica o menor pelo numero de testes (5), o
# segundo por 4, e assim por diante, sem deixar um p corrigido ficar menor
# que o anterior nem passar de 1. p.adjust(p, method = "holm") faz a conta.
# Duas familias de testes, corrigidas cada uma por si:
#   (1) cada subgrupo contra zero (5 testes): z = tau / EP placebo, o mesmo
#       teste que esta por tras do IC de 95%;
#   (2) as diferencas entre subgrupos (4 testes), logo abaixo.
res_het <- res_het %>%
  mutate(z      = tau / ep_placebo,
         p      = 2 * pnorm(-abs(z)),
         p_holm = p.adjust(p, method = "holm"))
res_het

# Os taus de dois subgrupos sao diferentes de verdade ou so por acaso?
#   z = (tau1 - tau2) / raiz(EP1^2 + EP2^2): a diferenca dividida pelo seu
#   EP. Se |z| > 1,96, a diferenca e significativa a 5%. O p-valor vem da
#   normal: 2 * pnorm(-|z|). A conta supoe os dois taus independentes, o que
#   nao e exato porque os controles sao os mesmos (limitacao no brief).
# tribble() escreve a tabela dos pares a comparar linha por linha; os
# left_join() trazem o tau e o EP de cada lado do par.
dif_het <- tribble(
  ~g1,         ~g2,
  "het_cap29", "het_cap30",
  "het_f08",   "het_f20",
  "het_f08",   "het_f25",
  "het_f20",   "het_f25") %>%
  left_join(select(res_het, g1 = espec, tau1 = tau, ep1 = ep_placebo), by = "g1") %>%
  left_join(select(res_het, g2 = espec, tau2 = tau, ep2 = ep_placebo), by = "g2") %>%
  mutate(dif    = tau1 - tau2,
         ep_dif = sqrt(ep1^2 + ep2^2),
         z      = dif / ep_dif,
         p      = 2 * pnorm(-abs(z)),
         p_holm = p.adjust(p, method = "holm"))   # Holm nas 4 diferencas
dif_het

# ---- 2. Teste de falsificacao ----------------------------------------------
# Falsificacao = procurar "efeito" onde nao deveria haver nenhum. Se aparecer,
# o metodo esta captando outra coisa (tendencia previa, antecipacao).
#
# (1) Placebo no tempo: usa so 2007-2011 (antes do decreto) e finge que o
#     tratamento comecou em 2010. Pre falso = 2007-2009; pos falso =
#     2010-2011. O y e o mesmo da principal (dividido pela media 2007-2011).
#     Como o decreto so veio em 2012, o tau deveria ser ~0. Um tau diferente
#     de zero pode vir de antecipacao em 2011 (Lei 12.349/2010).
res_placebo10 <- sdid_q5(filter(painel, ano <= 2011), "placebo2010",
                         ano_trat = 2010)
res_placebo10

# (2) Coeficientes pre do event study TWFE (2007-2010, todos contra 2011).
#   coef() pega as estimativas e se() os EPs. parse_number() tira o ano do
#   nome do coeficiente ("ano::2007:tratado" -> 2007). add_row() poe 2011
#   com valor 0, porque e a referencia (nao tem coeficiente proprio). IC de
#   95% = coef +- 1,96 x EP, como nas tabelas. coef_es tambem vai para a
#   figura do apendice.
coef_es <- tibble(ano  = parse_number(names(coef(es_twfe))),
                  coef = unname(coef(es_twfe)),
                  ep   = unname(se(es_twfe))) %>%
  add_row(ano = 2011, coef = 0, ep = 0) %>%
  arrange(ano) %>%
  mutate(ic_inf = coef - 1.96 * ep,
         ic_sup = coef + 1.96 * ep)
coef_es %>% filter(ano <= 2011)

# Teste de Wald conjunto: os quatro coeficientes pre (2007-2010) sao todos
# zero ao mesmo tempo? Um p-valor baixo indicaria diferenca de tendencia
# entre tratados e controles antes do decreto. keep escolhe os coeficientes
# pelo nome (expressao regular: anos 2007, 2008, 2009 e 2010).
wald(es_twfe, keep = "^ano::20(07|08|09|10):")

# ---- 3. Figuras -------------------------------------------------------------
# Padrao grafico da Q4: PDF de 7 x 4,5 polegadas, sem titulo (vai no
# \caption do LaTeX), preto e branco (series separadas por tipo de linha e
# tons de cinza) e fonte serifada (Times). tema_q5 guarda esse visual para
# reaproveitar em todas as figuras.
tema_q5 <- theme_bw(base_size = 12, base_family = "serif") +
  theme(panel.grid.minor = element_blank(),
        legend.position  = "bottom",
        legend.title     = element_blank())

# Figura 1: DAG (diagrama das relacoes causais), feita so com ggplot2.
# Cada no e um circulo numa posicao fixa (x, y) escolhida a mao; cada seta
# liga dois nos. Tabelas usadas:
#   nos: letra, posicao, texto explicativo e onde o texto fica (xl, yl, hj e
#     vj dizem o lado: hj = 1 encosta a direita, 0 a esquerda, 0,5 centra).
#   circulos: 100 pontos em volta de cada no, para desenhar o circulo como
#     poligono (assim o raio r fica na mesma unidade dos eixos).
#   arestas: de onde sai e onde chega cada ligacao. As setas sao encurtadas
#     em r nas duas pontas para parar na borda do circulo, e nao no centro.
# G tem fundo cinza porque nao e observado. P - D e tracejada e sem ponta:
# andam juntas, mas uma nao causa a outra.
r <- 0.32
nos <- tribble(
  ~no, ~x, ~y,   ~rotulo,                                             ~xl,   ~yl,   ~hj, ~vj,
  "D", 0,  0,    "Inclusão no\nAnexo I",                               -0.45, 0,     1,   0.5,
  "G", 2,  0,    "Compras federais com a\nmargem (não observado)",     2,     -0.45, 0.5, 1,
  "Y", 4,  0,    "Importação",                                         4.45,  0,     0,   0.5,
  "S", 2,  1.8,  "Seleção dos produtos\n(SUS, capacidade nacional)",   2,     2.25,  0.5, 0,
  "P", 2,  -1.8, "Outras políticas\n(PDPs, PROCIS)",                   2,     -2.25, 0.5, 1,
  "A", 4,  1.8,  "Lei 12.349/2010\n(antecipação em 2011)",             4.45,  1.8,   0,   0.5)

circulos <- nos %>%
  mutate(t = list(seq(0, 2 * pi, length.out = 100))) %>%
  unnest(t) %>%
  mutate(cx = x + r * cos(t), cy = y + r * sin(t))

arestas <- tribble(
  ~de, ~para, ~tipo,
  "D", "G",   "causal",
  "G", "Y",   "causal",
  "S", "D",   "causal",
  "S", "Y",   "causal",
  "P", "Y",   "causal",
  "A", "Y",   "causal",
  "P", "D",   "associacao") %>%
  left_join(select(nos, de = no, x0 = x, y0 = y), by = "de") %>%
  left_join(select(nos, para = no, x1 = x, y1 = y), by = "para") %>%
  mutate(d  = sqrt((x1 - x0)^2 + (y1 - y0)^2),        # comprimento da ligacao
         xa = x0 + r * (x1 - x0) / d, ya = y0 + r * (y1 - y0) / d,
         xb = x1 - r * (x1 - x0) / d, yb = y1 - r * (y1 - y0) / d)

fig_dag <- ggplot() +
  geom_segment(data = filter(arestas, tipo == "causal"),
               aes(x = xa, y = ya, xend = xb, yend = yb),
               arrow = arrow(length = unit(0.1, "inches"), type = "closed"),
               linewidth = 0.4) +
  geom_segment(data = filter(arestas, tipo == "associacao"),
               aes(x = xa, y = ya, xend = xb, yend = yb),
               linetype = "dashed", linewidth = 0.4) +
  geom_polygon(data = circulos, aes(cx, cy, group = no, fill = no == "G"),
               colour = "black", linewidth = 0.4) +
  scale_fill_manual(values = c(`FALSE` = "white", `TRUE` = "grey85"),
                    guide = "none") +
  geom_text(data = nos, aes(x, y, label = no), family = "serif", size = 5.5) +
  geom_text(data = nos, aes(xl, yl, label = rotulo, hjust = hj, vjust = vj),
            family = "serif", size = 4, lineheight = 0.9) +
  coord_fixed(xlim = c(-1.9, 5.9), ylim = c(-2.8, 2.8), clip = "off") +
  theme_void(base_family = "serif")
fig_dag

pdf(file.path(FIGDIR, "q5_dag.pdf"), width = 7, height = 4.5)
print(fig_dag)
dev.off()

# Figura 2: trajetoria dos tratados x controle sintetico (SDID principal).
#   Y: matriz NCM x ano usada na estimacao; as N0 primeiras linhas sao os
#     controles e as ultimas, os tratados.
#   tratados: media simples de y dos 44 tratados em cada ano (colMeans).
#   sintetico: media dos controles ponderada por omega em cada ano
#     (t(Y) %*% omega multiplica cada controle pelo seu peso e soma). E a
#     mesma serie que o synthdid_plot() desenha.
# Conferencia: refazendo a diferenca-em-diferencas com essas duas series e
# os pesos lambda nos anos pre, o resultado tem que ser o tau do SDID.
setup_p <- attr(est_principal, "setup")
pesos_p <- attr(est_principal, "weights")
Y_p     <- setup_p$Y
N0_p    <- setup_p$N0

traj <- tibble(ano       = as.integer(colnames(Y_p)),
               tratados  = colMeans(Y_p[-(1:N0_p), ]),
               sintetico = as.vector(t(Y_p[1:N0_p, ]) %*% pesos_p$omega))
traj

pre_p <- traj$ano < 2012
tau_conf <- (mean(traj$tratados[!pre_p])  - sum(pesos_p$lambda * traj$tratados[pre_p])) -
            (mean(traj$sintetico[!pre_p]) - sum(pesos_p$lambda * traj$sintetico[pre_p]))
stopifnot(isTRUE(all.equal(tau_conf, as.numeric(est_principal))))

# pivot_longer() poe as duas series uma embaixo da outra (coluna serie), que
# e o formato que o ggplot usa para desenhar uma linha por serie.
fig_traj <- traj %>%
  pivot_longer(-ano, names_to = "serie", values_to = "y") %>%
  mutate(serie = factor(serie, levels = c("tratados", "sintetico"),
                        labels = c("Tratados (média)",
                                   "Controle sintético (SDID)"))) %>%
  ggplot(aes(ano, y, linetype = serie, colour = serie, shape = serie)) +
  geom_vline(xintercept = 2012, linetype = "dotted", colour = "grey40") +
  geom_line(linewidth = 0.6) +
  geom_point(size = 1.8) +
  scale_colour_manual(values = c("black", "grey45")) +
  scale_linetype_manual(values = c("solid", "dashed")) +
  scale_shape_manual(values = c(16, 1)) +
  scale_x_continuous(breaks = 2007:2016) +
  labs(x = "Ano", y = "Importação / média 2007-2011") +
  tema_q5
fig_traj

pdf(file.path(FIGDIR, "q5_trajetoria.pdf"), width = 7, height = 4.5)
print(fig_traj)
dev.off()

# Figura do apendice: event study TWFE (coef_es, do bloco 2). Cada ponto e o
# coeficiente do ano e a barra vertical e o IC de 95%. 2011 e a referencia
# (vale 0 por construcao). A linha tracejada separa antes e depois do decreto.
fig_es <- ggplot(coef_es, aes(ano, coef)) +
  geom_hline(yintercept = 0, colour = "grey50") +
  geom_vline(xintercept = 2011.5, linetype = "dashed", colour = "grey50") +
  geom_errorbar(aes(ymin = ic_inf, ymax = ic_sup), width = 0.2) +
  geom_point(size = 2) +
  scale_x_continuous(breaks = 2007:2016) +
  labs(x = "Ano",
       y = "Coeficiente sobre importação / média\n2007-2011 (IC de 95%)") +
  tema_q5
fig_es

pdf(file.path(FIGDIR, "q5_es_twfe.pdf"), width = 7, height = 4.5)
print(fig_es)
dev.off()

# ---- 4. Tabelas -------------------------------------------------------------
# Tabelas montadas como data frames de texto e gravadas com tinytable
# (tt() + save_tt()), como na Q4. O main.tex le as notas: a que comeca com
# "Nota:" aparece embaixo da tabela, e a que comeca com "Fonte:" e trocada
# pela fonte padrao do artigo.
# Detalhe de LaTeX: % e $ sao caracteres especiais, por isso aparecem como
# \\% e \\$ nos textos; "$\\hat{\\tau}$" vira o simbolo tau com chapeu.
fonte_q5 <- "Fonte: elaborado pelos autores com dados do Comex Stat (MDIC), via Base dos Dados, e do Anexo I do Decreto nº 7.713/2012."

# f3(): numero com 3 casas decimais; NA vira "-" (sem valor)
f3 <- function(x) if_else(is.na(x), "-", sprintf("%.3f", x))

# coluna_q5(): transforma uma linha de resultado (da sdid_q5() ou do TWFE)
# numa coluna de texto, na ordem das linhas da tabela (linhas_q5)
linhas_q5 <- c("$\\hat{\\tau}$", "Erro-padrão", "EP jackknife", "IC de 95\\%",
               "MDE", "Tratados", "Controles")
coluna_q5 <- function(res) {
  c(f3(res$tau), f3(res$ep_placebo), f3(res$ep_jack),
    sprintf("[%.3f, %.3f]", res$ic_inf, res$ic_sup), f3(res$mde),
    as.character(res$n_trat), as.character(res$n_ctrl))
}
nota_ic <- "IC de 95\\% = $\\hat{\\tau}$ $\\pm$ 1,96 $\\times$ erro-padrão; MDE (efeito mínimo detectável) = 2,8 $\\times$ erro-padrão, para 5\\% de significância e 80\\% de poder. Tratados e controles: número de NCMs."

# Tabela 1: SDID principal, TWFE e placebo de 2010
tab_principal <- tibble(` `            = linhas_q5,
                        `SDID`         = coluna_q5(res_principal),
                        `TWFE`         = coluna_q5(res_twfe),
                        `Placebo 2010` = coluna_q5(res_placebo10))
tab_principal

nota_principal <- paste(
  "Nota: variável dependente = importação FOB do NCM-8 no ano dividida pela sua média de 2007-2011.",
  "SDID = DiD sintético com os caps. 29 e 30 juntos, pré 2007-2011 e pós 2012-2016;",
  "TWFE = efeito médio de 2012-2016 com efeitos fixos de NCM e de ano;",
  "placebo 2010 = SDID só com 2007-2011 e pseudotratamento a partir de 2010.",
  "Erro-padrão: placebo do \\texttt{synthdid} (200 repetições) no SDID e no placebo 2010; clusterizado por NCM no TWFE.",
  "EP jackknife: conferência do erro-padrão do SDID.", nota_ic)

tt_principal <- tt(tab_principal, notes = c(nota_principal, fonte_q5))
tt_principal
save_tt(tt_principal, file.path(TABDIR, "q5_principal.tex"), overwrite = TRUE)

# Tabela 2: robustezes (i)-(vi), uma coluna por especificacao. map() aplica
# coluna_q5() em cada linha de res_robustez; setNames() da o nome da coluna.
cols_rob <- map(seq_len(nrow(res_robustez)), ~ coluna_q5(res_robustez[.x, ])) %>%
  setNames(c("(i)", "(ii)", "(iii)", "(iv)", "(v)", "(vi)"))
tab_robustez <- bind_cols(tibble(` ` = linhas_q5), as_tibble(cols_rob))
tab_robustez

nota_robustez <- paste(
  "Nota: SDID com o mesmo outcome da Tabela 1 e erro-padrão placebo (200 repetições).",
  "(i) sem os controles que dividem o SH6 com algum código do Anexo I;",
  "(ii) só NCMs com exportação brasileira positiva em 2007-2011;",
  "(iii) só o cap. 30;",
  "(iv) sem o piso de US\\$ 10 mil na média pré (só média pré positiva);",
  "(v) sem 2011 e 2012 (pré 2007-2010, pós 2013-2016);",
  "(vi) sem os códigos residuais (descrição começa com ``Outros'' ou ``Outras'').",
  nota_ic)

tt_robustez <- tt(tab_robustez, notes = c(nota_robustez, fonte_q5))
tt_robustez
save_tt(tt_robustez, file.path(TABDIR, "q5_robustez.tex"), overwrite = TRUE)

# Tabela 3: heterogeneidade. Uma linha por subgrupo e, embaixo de cada
# corte, as diferencas com o z. Nas linhas de diferenca, as colunas de
# tau, EP e IC mostram a diferenca, o EP dela e o IC dela. A coluna z [p]
# traz o teste sem correcao e a p Holm, o p-valor corrigido (bloco 1c).
rot_het <- c(het_cap29 = "Cap. 29 (fármacos)",
             het_cap30 = "Cap. 30 (medicamentos)",
             het_f08   = "Faixa de 8\\%",
             het_f20   = "Faixa de 20\\%",
             het_f25   = "Faixa de 25\\%")
rot_curto <- c(het_cap29 = "29", het_cap30 = "30", het_f08 = "8\\%",
               het_f20 = "20\\%", het_f25 = "25\\%")

linhas_sub <- res_het %>%
  transmute(chave = espec,
            Subgrupo = rot_het[espec],
            tau = f3(tau), ep = f3(ep_placebo),
            ic  = sprintf("[%.3f, %.3f]", ic_inf, ic_sup),
            mde = f3(mde), n = as.character(n_trat),
            z = sprintf("%.2f [%.3f]", z, p), holm = sprintf("%.3f", p_holm))

linhas_dif <- dif_het %>%
  transmute(chave = paste0("dif_", g1),
            Subgrupo = paste0("Diferença ", rot_curto[g1], " $-$ ", rot_curto[g2]),
            tau = f3(dif), ep = f3(ep_dif),
            ic  = sprintf("[%.3f, %.3f]", dif - 1.96 * ep_dif, dif + 1.96 * ep_dif),
            mde = "", n = "", z = sprintf("%.2f [%.3f]", z, p),
            holm = sprintf("%.3f", p_holm))

# Ordem: corte (a) = 3 linhas; corte (b) = 6 linhas
tab_het <- bind_rows(linhas_sub[1:2, ], linhas_dif[1, ],
                     linhas_sub[3:5, ], linhas_dif[2:4, ]) %>%
  select(-chave) %>%
  rename(`$\\hat{\\tau}$` = tau, `EP placebo` = ep, `IC de 95\\%` = ic,
         MDE = mde, Tratados = n, `z [p]` = z, `p Holm` = holm)
tab_het

nota_het <- paste(
  "Nota: um SDID por subgrupo de tratados, sempre contra os 1.251 controles, com o outcome da Tabela 1 e erro-padrão placebo (200 repetições).",
  "Faixa de margem do Anexo I: 8\\% = Grupo 1; 20\\% = Grupos 2 e 3; 25\\% = Grupos 5 e 6 (20\\% mais 5\\% adicional);",
  "os 2 tratados com produtos dos Grupos 1 e 2 ficam fora do corte por faixa.",
  "Subgrupo: $z = \\hat{\\tau}/EP$. Diferença: $z = (\\hat{\\tau}_1 - \\hat{\\tau}_2)/\\sqrt{EP_1^2 + EP_2^2}$, que ignora a covariância criada pelos controles comuns.",
  "Entre colchetes, p-valor bicaudal sem correção. p Holm: p-valor corrigido para testes múltiplos pelo método de Holm, em duas famílias (os 5 subgrupos contra zero; as 4 diferenças).",
  nota_ic)

tt_het <- tt(tab_het, notes = c(nota_het, fonte_q5)) %>%
  group_tt(i = list("(a) Capítulo" = 1, "(b) Faixa de margem" = 4))
tt_het
save_tt(tt_het, file.path(TABDIR, "q5_heterogeneidade.tex"), overwrite = TRUE)

# Tabela do apendice: os 59 codigos do Anexo nos caps. 29 e 30, com
# capitulo, faixa e o que aconteceu com cada um. case_when() testa as
# condicoes em ordem e para na primeira verdadeira:
#   no painel -> entra na estimacao;
#   nunca aparece nas importacoes de 2007-2016 -> "Nunca aparece no Comex";
#   sem par 1:1 na correspondencia da NCM -> "Sai pela correspondência".
# O stopifnot garante que nenhum codigo caiu fora das tres situacoes.
situacao <- margem %>%
  mutate(cap = str_sub(ncm, 1, 2),
         situacao = case_when(
           ncm %in% painel$ncm      ~ "No painel",
           !ncm %in% imp$id_ncm     ~ "Nunca aparece no Comex",
           !ncm %in% corresp$ncm12  ~ "Sai pela correspondência",
           TRUE                     ~ "Outro"))
stopifnot(nrow(situacao) == 59, !any(situacao$situacao == "Outro"))
glimpse(situacao)
count(situacao, situacao)

# 59 linhas nao cabem numa pagina: a tabela vai em duas metades lado a lado
# (30 + 29 codigos; a ultima linha da direita fica em branco). O codigo
# ganha os pontos (29335904 -> 2933.59.04) e a faixa ganha o \\%.
tab_trat <- situacao %>%
  transmute(`Código` = str_replace(ncm, "(\\d{4})(\\d{2})(\\d{2})", "\\1.\\2.\\3"),
            `Cap.`   = cap,
            Faixa    = str_replace_all(faixa, "%", "\\\\%"),
            `Situação` = situacao)
metade_1 <- tab_trat[1:30, ]
metade_2 <- bind_rows(tab_trat[31:59, ],
                      tibble(`Código` = "", `Cap.` = "", Faixa = "", `Situação` = ""))
tab_tratados <- bind_cols(metade_1, metade_2, .name_repair = "minimal")
tab_tratados

nota_trat <- paste(
  "Nota: códigos únicos do Anexo I do Decreto 7.713/2012 nos caps. 29 e 30, na NCM 2012.",
  "Faixa de margem: 8\\% = Grupo 1; 20\\% = Grupos 2 e 3; 25\\% = Grupos 5 e 6 (20\\% mais 5\\% adicional);",
  "``8\\% e 20\\%'' = código com produtos dos Grupos 1 e 2.",
  "Situação: no painel = entra na estimação; sai pela correspondência = sem par 1:1 entre a NCM 2007 e a NCM 2012 no Rastreador NCM;",
  "nunca aparece no Comex = sem importação registrada no Comex Stat em 2007-2016.")

tt_tratados <- tt(tab_tratados, notes = c(nota_trat, fonte_q5))
tt_tratados
save_tt(tt_tratados, file.path(TABDIR, "q5_tratados.tex"), overwrite = TRUE)
