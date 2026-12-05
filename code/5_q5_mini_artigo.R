# =============================================================================
# 5_q5_mini_artigo.R — Questao 5: mini-artigo com IA
# Objetivo : Q5 - efeito da inclusao no Anexo I do Decreto 7.713/2012 sobre as
#            importacoes por NCM-8 (SDID; ver RESEARCH_BRIEF.md)
# Autores  : Eduardo Giacomolli, Henrique Tanabe Japiassú
# Inputs   : BigQuery basedosdados.br_me_comex_stat (ncm_importacao,
#            ncm_exportacao); basedosdados.br_bd_diretorios_mundo
#            (nomenclatura_comum_mercosul); input/ncm_completa.xlsx
#            (Rastreador NCM)
# Outputs  : tmp/q5_importacao.rds, tmp/q5_exportacao.rds,
#            tmp/q5_ncm_desc.rds;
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

# ---- 1. Tabela principal (erros robustos ou clusterizados) -----------------

# ---- 2. Teste de falsificacao ----------------------------------------------

# ---- 3. Figura --------------------------------------------------------------
