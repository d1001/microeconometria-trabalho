# CLAUDE.md — Trabalho final de Microeconometria (Grupo Eduardo Giacomolli e Henrique Tanabe Japiassú, IE-UFRJ 2026.2)

## Objetivo
Trabalho em dupla com cinco questões. A IA participa de forma diferente em cada parte:

- **Q1–Q4:** a IA só ajuda com sintaxe de R e explicação de erros.
- **Q5:** mini-artigo de inferência causal com fluxo assistido por IA. Tema (04/12): margem de preferência a medicamentos do Decreto 7.713/2012 e importações por NCM, com SDID. Desenho em `RESEARCH_BRIEF.md`.

## Estrutura de pastas
Só as cinco pastas do enunciado na raiz: `code/` `input/` `tmp/` `output/` `misc/`. Os textos ficam em `output/relatorio/` (Q1–Q4) e `output/artigo/` (Q5). Os scripts seguem a ordem de `code/_master.R`.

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
- [25/11] Repositório criado; scripts com esqueleto. Nenhum dado baixado.
- [25/11] Tema da Q5 ainda não definido.
- [04/12] Q1-Q4 feitas e respostas escritas no relatório.
- [04/12] Tema da Q5 fechado (Decreto 7.713/2012 × importações por NCM, SDID); `RESEARCH_BRIEF.md` em rascunho. Nenhum dado da Q5 baixado e `5_q5_mini_artigo.R` ainda sem código.
- [04/12] Pendências do brief: outcome principal (FOB ou kg), "log saldo" com saldo negativo, Grupo 4 nas faixas, tratamento de 2012 (ano parcial), zeros no painel, `synthdid` fora do CRAN e do `_master.R`.
