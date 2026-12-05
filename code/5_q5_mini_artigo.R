# =============================================================================
# 5_q5_mini_artigo.R — Questao 5: mini-artigo com IA
# Objetivo : [definir quando o tema estiver escolhido; ver RESEARCH_BRIEF.md]
# Autores  : Eduardo Giacomolli, Henrique Tanabe Japiassú
# Inputs   : [ ]
# Outputs  : output/tabelas/q5_*.tex; output/figuras/q5_*.pdf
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

imp <- readRDS(arq_imp)
exp <- readRDS(arq_exp)
glimpse(imp)
glimpse(exp)

# ---- 1. Tabela principal (erros robustos ou clusterizados) -----------------

# ---- 2. Teste de falsificacao ----------------------------------------------

# ---- 3. Figura --------------------------------------------------------------
