# REFLEXAO.md - Onde a IA errou e o que corrigimos

O Claude errou cedo. O primeiro brief, montado com as sugestões dele, tinha três falhas que o /brutal-reviewer classificou como FATAL em 04/12. A mais séria era o estimando, que misturava a margem de preferência com as Parcerias para o Desenvolvimento Produtivo (PDPs); passamos a estimar só o efeito da inclusão no Anexo I. O brief também dizia que o DiD sintético (SDID) corrigia a seleção dos tratados, o que ele não faz, e ignorava a mudança da NCM em 2012.

No código, instalar o `synthdid` apagou o `ggplot2`, e o Claude escreveu "34 SH6" quando o R mostrava 23. Desde então, conferimos cada número no Console antes de usá-lo.

No artigo, ele calculou mal o espaço duas vezes (numa delas, a Tabela 1 deixava 18 linhas em branco). Também atribuiu ao Estado um trecho de Gadelha (2003) que fala dos serviços de saúde e errou a página da tabela da SPE/MF. Achamos os dois erros relendo as fontes em `bibliografia/`.

A segunda rodada viu o que nós não tínhamos visto. Um único NCM responde por 0,70 a 0,82 do efeito de 1,096, e o desenho só detectaria uma queda quase total das importações. O revisor também errou ao contar 8 linhas livres na p. 6; a compilação mostrou que não havia nenhuma.

Quando as sugestões conflitavam, venceram as decisões já fechadas e, depois, o limite de 6 páginas. Por isso o EP jackknife mudou a leitura do resultado, mas a tabela, que sai do código, continuou com o placebo.

Ainda em aberto: dois commits de 25/11 creditam o Claude.
