# REFLEXAO.md — Onde a IA errou e o que corrigimos 

> Escrever no fim, a partir de `MEMORY.md` e `quality_reports/`. Pontos a cobrir:
> 1. Erros concretos da IA (código, identificação, interpretação, referências) e como foram detectados.
> 2. O que os revisores adversariais pegaram que nós não tínhamos visto.
> 3. Como escolhemos entre sugestões conflitantes.

## Brief e instalação do synthdid (04/12)

O primeiro rascunho do `RESEARCH_BRIEF.md`, montado a partir das sugestões do Claude no brainstorm, tinha três falhas que o /brutal-reviewer classificou como FATAL (`quality_reports/2026-12-04_brutal-reviewer_research-brief.md`). A pergunta falava do efeito da margem, mas o estimando era um "pacote" com as PDPs, que também atingiam os controles (F1). Redefinimos o tratamento como a inclusão no Anexo I, escrevemos o estimando em notação potencial e deixamos as PDPs fora dele, como confundidor nas Limitações. O brief dizia que o SDID corrigia a seleção dos tratados, o que ele não faz (F2). A frase saiu, a hipótese de que a escolha dos NCMs não depende de choques futuros entrou na hipótese-chave e criamos a robustez só com NCMs que já exportavam antes de 2012. A NCM foi adaptada ao SH2012 justo no primeiro ano pós (F3); passamos a manter só os códigos com correspondência um para um entre a NCM 2007 e a de 2012, pelo Rastreador NCM. Pelo prazo, o que era caro de corrigir foi para as Limitações, com o que fazer depois. No código, o Claude instalou o `synthdid` com `pacman::p_load_gh`, que tentou atualizar dependências no R 4.2.2 e acabou removendo o `ggplot2`. Reinstalamos o `ggplot2` e trocamos a instalação por `remotes::install_github`, fixada num commit e com `upgrade = "never"`.

## Base de dados (05/12)

Quando perguntamos para o Claude sobre os 44 tratados, ele disse que ocupavam "34 SH6", número que não estava na saída do R; ao rodar de novo, o certo era 23. Desde então conferimos no Console todo número antes de usá-lo. Decidimos entre as opções levantadas pelo CLaude para atacar o problema dos outliers no grupo de controle (sem piso, piso na média pré, winsorizar), escolhemos o piso de US$ 10 mil porque usa só dado pré e não tira tratados; a versão sem piso ficou como robustez.
