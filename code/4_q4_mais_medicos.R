# =============================================================================
# 4_q4_mais_medicos.R — Questao 4: DiD moderno (Mais Medicos)
# Objetivo : event study TWFE e Callaway-Sant'Anna (adesao escalonada 2013-2015).
# Autores  : Eduardo Giacomolli (responsavel) — revisao: Henrique Tanabe Japiassú
# Data     : 25/11/2026
# Inputs   : SIA-SUS 2010-2018 (basedosdados); input/mais_medicos_adesao.csv
# Outputs  : tmp/q4_painel.rds; output/figuras/q4_es_twfe.pdf, q4_es_cs.pdf
# =============================================================================

# ---- 0. Montagem do painel municipio x ano ---------------------------------
# Outcome: atendimentos na atencao primaria por mil habitantes, 2010-2018.
# g = ano de adesao (0 para nunca aderiu, convencao do pacote did).
# TODO: achar a fonte do ano de adesao por municipio (risco principal da Q4).
# atend  <- read_sql("SELECT ... FROM `basedosdados.br_ms_sia....` ...")
# adesao <- read_csv(file.path(INPDIR, "mais_medicos_adesao.csv"))
# base <- atend |> left_join(adesao, by = "id_municipio") |>
#   mutate(g = replace_na(g, 0),
#          ano_rel = if_else(g > 0, ano - g, -1000))   # nunca tratados fora do event study
# saveRDS(base, file.path(TMPDIR, "q4_painel.rds"))
# glimpse(base)

# ---- 4.1 Event study TWFE --------------------------------------------------
# ev <- feols(atend ~ i(ano_rel, ref = c(-1, -1000)) | municipio + ano,
#             cluster = ~ municipio, data = base)
# iplot(ev)

# ---- 4.2 Callaway e Sant'Anna ----------------------------------------------
# cs <- att_gt(yname = "atend", tname = "ano", idname = "id_mun", gname = "g",
#              control_group = "nevertreated", data = base)
# es <- aggte(cs, type = "dynamic"); ggdid(es)
