# CLAUDE.md — Trabalho final de Microeconometria (Grupo Eduardo Giacomolli e Henrique Tanabe Japiassú, IE-UFRJ 2026.2)

## Objetivo
Trabalho em dupla com cinco questões. A IA participa de forma diferente em cada parte:

- **Q1–Q4:** a IA só ajuda com sintaxe de R e explicação de erros.
- **Q5:** mini-artigo de inferência causal com fluxo assistido por IA. Tema (04/12): margem de preferência a medicamentos do Decreto 7.713/2012 e importações por NCM, com SDID. Desenho em `RESEARCH_BRIEF.md`.

## Estrutura de pastas
As cinco pastas do enunciado na raiz (`code/` `input/` `tmp/` `output/` `misc/`), mais `bibliografia/`, com os PDFs das referências da Q5 (decisão do Eduardo em 06/12). Os textos ficam em `output/relatorio/` (Q1–Q4) e `output/artigo/` (Q5). Os scripts seguem a ordem de `code/_master.R`.

## Regras (NÃO faça)
- Não modifique nada em `input/`.
- **Q1–Q4:** não escreva respostas, interpretações de coeficientes nem análise em prosa. Só código, sintaxe e explicação de erros. Se pedirem, recuse e lembre esta regra.
- Não invente dados, resultados, números ou referências. Se não souber, diga.
- Não mude a estratégia empírica, o outcome ou a amostra sem perguntar. Decisões tomadas estão em `misc/MEMORY.md`.
- Não mexa nas seções listadas como FINAIS no `RESEARCH_BRIEF.md`.

## Convenções
- Responda em português.
- Use tidyverse e fixest. Tabelas com modelsummary. Carregue o tidyverse por último.
- `set.seed(20261203)` em todo script com sorteio.
- Caminhos sempre pelas variáveis do `_master.R` (`INPDIR`, `TMPDIR`, `TABDIR`, `FIGDIR`).
- Rode `glimpse()` depois de cada bloco de limpeza.
- Figuras sem título interno (o título vai no `\caption`) e com rótulos de eixo legíveis.
- Explique o raciocínio antes de mudar código.

## Rotina de sessão
- **Início:** leia CLAUDE.md, RESEARCH_BRIEF.md e misc/MEMORY.md e diga o que entendeu antes de agir.
- **Durante:** as linhas marcadas com `[LEARN]` são decisões e vão para `misc/MEMORY.md`.

## Revisão adversarial
As saídas do /brutal-reviewer e do "Revisor 2 do inferno" vão para `misc/quality_reports/AAAA-MM-DD_<revisor>_<secao>.md`. Classifique cada falha como FATAL, MAJOR ou MINOR. O revisor só aponta problemas e não edita.

## Estado atual do projeto (ATUALIZAR a cada sessão)
- [04/12] Q1-Q4 feitas e respostas escritas no relatório.
- [04/12] Brief revisado depois do /brutal-reviewer: SDID com os caps. 29 e 30 juntos (robustez só com o cap. 30), outcome FOB normalizado pela média pré, pré 2007–2011 e pós 2012–2016, filtro da NCM pelo Rastreador NCM. Decisões em `misc/MEMORY.md`.
- [05/12] Base da Q5 pronta (blocos 0–0e do `5_q5_mini_artigo.R`): painel NCM × ano 2007–2016; principal com piso de US$ 10 mil na média pré (44 tratados, 1.251 controles); marcas das robustezes (i)–(iv). `input/ncm_completa.xlsx` baixado à mão (ver README).
- [05/12] Robustez (v) sem 2011 e 2012 no brief e no bloco 0e (`painel_v`, mesmos NCMs e mesmo y da principal).
- [05/12] Heterogeneidade (cap. 29 × 30; faixa 8/20/25%), robustez (vi) sem "Outros" e cobertura dos tratados (31,1% do valor de 2012) no brief e no bloco 0e; LATE descartado.
- [05/12] Placebo 2010 com o mesmo y da principal (sem renormalizar pela média 2007–2009).
- [05/12] Brief com a organização do artigo; `main.tex` no formato do relatório (Times 12, ABNT, espaçamento simples), compilando com caixas "Pendente".
- [05/12] Blocos 1-4 da Q5 prontos: SDID principal e TWFE, robustezes (i)-(vi), heterogeneidade, placebo 2010 e pré-coeficientes, DAG, trajetória, event study e quatro tabelas. O `main.tex` compila sem caixas "Pendente" (Conclusão na p. 4, ainda sem texto).
- [05/12] Holm na heterogeneidade (coluna "p Holm" na Tabela 3); `referencias.bib` com 18 entradas conferidas; Data nos preâmbulos; README e REFLEXAO atualizados. O `_master.R` inteiro roda numa cópia limpa (com `tmp/`) em 3,5 min.
- [05/12] Pendências da Q5: texto do `main.tex` com o Henrique em 06/12 (prompt em `misc/prompt_agente_q5_texto.md`); decidir o tratado 29371990; decidir se reescrevem os 2 commits de 25/11 que creditam o Claude; conferir a entrada de 05/12 do `misc/prompts.md`; enxugar a REFLEXAO para meia página.
- [06/12] Texto do artigo: seções 3 a 6 prontas (commits 9771436 e 45ab882); Tabelas 2 e 3 no Apêndice A e DAG no corpo; 6 referências de método no `.bib`; prompt registrado na Etapa 12 do `prompts.md`. Compilação: Conclusão na p. 5, 9 páginas com o apêndice.
- [06/12] Texto do artigo completo (tarde, Eduardo): Contexto e dados, Introdução com a revisão de literatura, Conclusão, Resumo e título; 10 referências novas no `.bib`, com os arquivos em `bibliografia/`. Corpo em 6 páginas (Conclusão termina na p. 6; 12 páginas no total); Tabela 1 e Figura 2 chamadas depois da 4.3; Resposta ao parecerista em tom de artigo, citando o clo-author (Sant'Anna, 2026). Decisões em `misc/MEMORY.md`; prompts nas Etapas 13 a 16 do `prompts.md`.
- [06/12] Segunda rodada do /brutal-reviewer no artigo completo (commit 165ce0a), com as categorias do clo-author: relatório em `misc/quality_reports/2026-12-06_brutal-reviewer_artigo.md`, prompt na Etapa 17 do `prompts.md`. Nenhum FATAL, 10 MAJOR e 15 MINOR; decisões em `misc/MEMORY.md`.
- [06/12] Pendências da Q5: correções só no texto do `main.tex`, por popup (M1-M10 antes dos MINOR, corpo em 6 páginas); decidir o M10 (35,98 e 1,09 da 4.2 não saem do código); REFLEXAO depois das correções; decidir os 2 commits de 25/11.
- [06/12] Correções da rodada 2 aplicadas só no texto do `main.tex` (noite, Eduardo): 10 MAJOR (M10 em parte) e os MINOR, menos a tipografia dos anos do m12 e parte do m11; leitura pelo EP jackknife; Portarias 506 e 837 com citação curta no `.bib`; marcas de IA retiradas. Corpo em 6 páginas (Conclusão na p. 6; 12 páginas no total). README, brief, Etapa 17 do `prompts.md`, REFLEXAO (meia página) e MEMORY atualizados; nada commitado.
- [06/12] Pendências da Q5: o bloco 4 do `5_q5_mini_artigo.R` imprimir o 35,98 e o 1,09 da 4.2 (M10); camada A da remove-ai-marks quando o serviço estiver no ar; commit das correções; decidir os 2 commits de 25/11.