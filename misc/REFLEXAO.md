# REFLEXAO.md - Onde a IA errou e o que corrigimos

## Desenho e código (04 e 05/12)

O primeiro brief, montado a partir das sugestões do Claude, tinha três falhas que o /brutal-reviewer classificou como FATAL (`quality_reports/2026-12-04_brutal-reviewer_research-brief.md`). O estimando misturava a margem com as PDPs (F1), e por isso o tratamento passou a ser a inclusão no Anexo I, com as PDPs como confundidor nas Limitações. O brief dizia que o SDID corrigia a seleção dos tratados (F2): a frase saiu, a hipótese de que a escolha dos NCMs não depende de choques futuros entrou na hipótese-chave e criamos uma robustez só com NCMs exportadores. A NCM mudou em 2012 (F3), e ficamos só com os códigos de correspondência um para um. No código, a instalação do `synthdid` removeu o `ggplot2` (passamos a usar `remotes::install_github`, fixado num commit), e o Claude citou "34 SH6" quando a saída do R dava 23. Desde então, todo número é conferido no Console antes de entrar no texto. Faltava também a correção para testes múltiplos na heterogeneidade, e incluímos o p-valor de Holm.

## Texto do artigo (06/12)

A primeira versão da estratégia de identificação veio longa e fora do estilo; descartamos e pedimos outra, e o Henrique ainda reescreveu o esqueleto proposto. O Claude também errou a conta de espaço: previu que o texto passaria pouco do limite de 6 páginas, e a compilação mostrou um excesso bem maior. Por isso, as Tabelas 2 e 3 foram para o apêndice (a DAG ficou no corpo).

## Ainda em aberto

Dois commits de 25/11 creditam o Claude (um como autor e outro com a linha "Co-Authored-By"), erro dele no começo do trabalho.