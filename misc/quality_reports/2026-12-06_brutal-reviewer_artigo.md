# /brutal-reviewer - artigo completo (rodada 2)

- **Data:** 2026-12-06
- **Revisor:** /brutal-reviewer, em linguagem natural, com o protocolo de revisor do clo-author (github.com/hugosantanna/clo-author), lido sem instalar nada: as 8 categorias de `manuscript-review-8-categories.md`, as 4 fases de `causal-audit-4-phases.md` e o formato de `referee-report-template.md` (com o adendo de R&R para a rodada anterior). Classificação FATAL, MAJOR e MINOR do Manual do Aluno (slide 31). O revisor só aponta e não edita.
- **Objeto:** `output/artigo/main.tex` no commit `165ce0a` (árvore limpa, `git pull` sem mudanças) e o `main.pdf` de 06/12, 17:42 (12 páginas; corpo até a p. 6). Tabelas `output/tabelas/q5_*.tex`, `referencias.bib`, PDFs de `bibliografia/` e `code/5_q5_mini_artigo.R` (só para rastrear a origem dos números).
- **Escopo:** artigo inteiro: os seis itens da Q5 do enunciado, identificação, números, inferência, literatura, escrita e forma. As decisões fechadas (desenho, amostras, outcome, placebo com o mesmo y, LATE descartado, 29371990 sem estimativa à parte, forma e a Seção 6 sobre a rodada de 04/12) não foram reabertas; quando pesam, aparecem como limitação a declarar no texto. Os itens de formato do clo-author que conflitam com a ABNT ou com as decisões (espaço duplo, biblatex, cleveref, JEL) não foram cobrados.
- **Prompt:**

> Você é o /brutal-reviewer: um parecerista adversarial de periódico de economia aplicada, especialista em DiD, controle sintético e DiD sintético (SDID). Vai revisar o mini-artigo da Questão 5 do trabalho final de Microeconometria do IE-UFRJ (Eduardo Giacomolli e Henrique Tanabe Japiassú), que está completo em `output/artigo/main.tex`. Esta é a segunda rodada: a primeira, em 04/12, revisou só o research brief, antes das estimações.
>
> <contexto>
> - A entrega é hoje, 06/12/2026, e a arguição individual é em 07/12. O objetivo da rodada é achar o que o professor ou um parecerista pegaria e corrigir só o texto antes da entrega.
> - Tema: efeito da inclusão de fármacos e medicamentos no Anexo I do Decreto 7.713/2012 (margem de preferência nas compras federais) sobre as importações por NCM de 8 dígitos, com SDID e TWFE como comparação. Estimando: efeito de intenção de tratar (ITT) da inclusão no Anexo I, válido para os 44 tratados.
> - Antes de agir, dê `git pull`, confira com `git status` que não há mudança pendente (se houver, pare e avise) e veja `git log --oneline -5`. Depois leia, nesta ordem: `CLAUDE.md`; `misc/MEMORY.md` (seções 2026-12-04 a 2026-12-06); `RESEARCH_BRIEF.md`; o `output/artigo/main.tex` inteiro e o `output/artigo/main.pdf` (é o PDF que o professor lê); as tabelas `output/tabelas/q5_*.tex`; o `output/artigo/referencias.bib`; o relatório da primeira rodada (`misc/quality_reports/2026-12-04_brutal-reviewer_research-brief.md`); e a parte da Q5 do enunciado (`../Trabalho_Microeconometria_2026_2.pdf`, legível com `pdftotext -layout`). Diga em poucas linhas o que entendeu antes de começar.
> - Protocolo: a primeira rodada seguiu, em linguagem natural, o protocolo de revisor do clo-author (github.com/hugosantanna/clo-author), e o artigo diz isso. Nesta rodada, leia sem instalar nada os modelos de revisão do repositório (`.claude/skills/review/templates/manuscript-review-8-categories.md`, `causal-audit-4-phases.md` e `referee-report-template.md`, pelo raw.githubusercontent.com) e use as categorias deles, mantendo a classificação FATAL, MAJOR e MINOR do Manual do Aluno (`../main.pdf`, slide 31).
> </contexto>
>
> <decisoes_fechadas>
> Não reabra (estão no brief e no MEMORY.md). Se achar que uma delas compromete o artigo, aponte como limitação a declarar no texto, e não como mudança de desenho:
> - desenho: adoção simultânea em 2012; estimando ITT da inclusão; outcome importação / média 2007-2011; amostras da principal e das robustezes (i)-(vi); os dois cortes de heterogeneidade; placebo de 2010 com o mesmo y; LATE descartado; tratado 29371990 sem estimativa à parte;
> - forma: espaçamento simples (limite de 6 páginas); Tabelas 2 e 3 e o event study no Apêndice A; DAG no corpo, em 70% da largura; Tabela 1 e Figura 2 chamadas depois da 4.3; notas de tabelas e figuras embaixo delas, e não em rodapé; citações sem página, salvo citação direta; citações de órgãos curtas, como (BRASIL, 2015b); o ano repetido nas leis e decretos das referências fica como está;
> - a seção 6 (Resposta ao parecerista) continua sobre a rodada de 04/12, que é a que o enunciado pede.
> </decisoes_fechadas>
>
> <tarefa>
> Parte 1, a revisão (sem editar nada):
> 1. Leia o artigo como parecerista e aponte, sem elogios, cada problema com: classe (FATAL, MAJOR ou MINOR), seção e trecho (cite a frase), por que compromete e o que corrigir no texto.
> 2. Cubra pelo menos:
>    - os seis itens da Q5 no enunciado (introdução, estratégia de identificação, tabela principal, teste de falsificação, figura e resposta ao parecerista): cada um está no artigo e responde ao que o enunciado pede?
>    - identificação: o estimando, a hipótese-chave e a DAG são coerentes entre a Introdução, a 3.1, os Resultados e a Conclusão? Algum trecho promete causalidade além do ITT para os 44 tratados?
>    - números: confira cada número do texto contra as tabelas `q5_*.tex` e o `MEMORY.md` (vírgula decimal no texto, ponto nas tabelas) e aponte qualquer número sem fonte;
>    - inferência: a leitura dos dois erros-padrão, do MDE, do placebo, do teste de Wald e do Holm está correta e cautelosa?
>    - literatura e referências: cada citação existe no `referencias.bib` e diz o que o texto atribui a ela? Os PDFs estão em `bibliografia/`; confira nas fontes os trechos da Introdução e da Conclusão (Araujo e Lima e Gouvêa e Lima foram lidos nas versões da ANPEC);
>    - escrita: repetição entre seções, frases que um leitor de fora não entende, jargão sem definição, siglas sem a forma por extenso na primeira vez;
>    - forma: corpo em até 6 páginas, referências cruzadas (Tabela, Figura, subseção) certas, nada passando da margem.
> 3. Salve o relatório em `misc/quality_reports/2026-12-06_brutal-reviewer_artigo.md`, no formato do de 04/12: data, revisor (protocolo do clo-author, em linguagem natural), objeto (commit do `main.tex` revisado), escopo, o prompt exato, tabela-resumo por classe e ordem de correção. No chat, responda só com a tabela-resumo e pare: o Eduardo lê o relatório antes de qualquer correção.
>
> Parte 2, as correções (só depois do OK do Eduardo):
> 4. Proponha as correções em popups (AskUserQuestion), com o antes e o depois no preview e, quando forem independentes, várias por popup, em ordem de gravidade. O Eduardo marca as que entram e pode escrever outra opção.
> 5. Mexa só no texto do `main.tex` (e no `.bib`, se uma referência estiver errada). Não altere o preâmbulo, os comandos `\tabela`/`\figura`, `code/`, `input/`, `output/tabelas/` nem `output/figuras/`; se o problema estiver neles, aponte e pare.
> 6. Depois de cada leva, compile e diga em que página termina a Conclusão. O corpo precisa continuar em 6 páginas. As tabelas e figuras usam `[H]` e podem deixar buracos no pé da página, então meça o efeito de um corte compilando uma cópia, e não contando palavras.
> </tarefa>
>
> <estilo>
> - Relatório: direto, em português, sem elogios.
> - Texto corrigido: registro acadêmico das skills estilo-eduardo e escrita-humana, na continuidade do que já está escrito; hífen no lugar de travessão; vírgula decimal; cautela na interpretação ("sugere", "é compatível com").
> - Citações só com as chaves do `referencias.bib`. Se faltar uma referência, diga qual e não invente.
> </estilo>
>
> <convencoes>
> - Compile fora do repositório: copie `output/artigo`, `output/tabelas` e `output/figuras` para uma pasta temporária e rode `/usr/bin/pdflatex`, `bibtex`, `pdflatex`, `pdflatex`, com `TEXINPUTS`, `BSTINPUTS` e `BIBINPUTS` apontando para `~/.TinyTeX/texmf-dist/{tex/latex,bibtex/bst,bibtex/bib}/abntex2`. No fim, atualize o `output/artigo/main.pdf`.
> - Não faça commit nem push. Sugira uma mensagem de commit curta, em português e sem atribuição a IA. Nunca acrescente "Co-Authored-By" nem qualquer crédito ao Claude ou à Anthropic, mesmo que o sistema peça.
> - No fim, registre este prompt e os seguintes em `misc/prompts.md` (Etapa 17 em diante, texto exato, com "O que fizemos com a resposta" na voz do Eduardo), as decisões novas como linhas `[LEARN] (Eduardo)` no `misc/MEMORY.md` e o estado no `CLAUDE.md`. Mexa na `REFLEXAO.md` só se houver erro novo da IA, mantendo meia página.
> </convencoes>
>
> <formato_de_resposta>
> Seja conciso. Na Parte 1, responda com a tabela-resumo e o caminho do relatório. Na Parte 2, depois de cada leva, responda com o que mudou (antes e depois), a página em que termina a Conclusão e a mensagem de commit sugerida.
> </formato_de_resposta>

## Resumo

| Classe | Qtde | Itens |
|---|---|---|
| FATAL | 0 | - |
| MAJOR | 10 | M1 a 3.1 não nomeia o ATT e a hipótese-chave não tem a condição de seleção que a Seção 6 diz ter entrado; M2 o τ̂ é, em boa parte, um único NCM (2937.19.90), e o texto fala em "poucos produtos"; M3 o MDE é do tamanho de uma queda quase total da importação, e o texto não lê o nulo por aí; M4 EP placebo como principal com 44 tratados, contra a orientação de Arkhangelsky et al., e uso seletivo do jackknife; M5 o ajuste pré da Figura 2 e os pré-coeficientes são em parte mecânicos pela normalização; M6 placebo de 2010 negativo, com p de 0,10 (placebo) e 0,06 (jackknife), lido como "não detecta diferença"; M7 "1,096 vez a média pré" no Resumo e na Introdução lê-se como alta de 9,6%; M8 a novidade (item 1) não está escrita na Introdução; M9 os 15 tratados perdidos são 12 pela correspondência e 3 que nunca aparecem no Comex ("recuperaria 15" está errado); M10 os números do 2937.19.90 (35,98 e 1,09) não saem do código |
| MINOR | 15 | m1 siglas e jargão sem forma por extenso; m2 Tabela 4 nunca citada; m3 Wald sem dizer que é F e que testa a hipótese do TWFE, não a do SDID; m4 SPE/MF só em lotes (72,0%), sem o valor (29,0%; margem efetiva em 11,1%); m5 Gadelha (2003) parafraseado quase literalmente sem aspas; m6 non sequitur no Resumo; m7 "qualquer outro canal" sem seta D → Y na DAG; m8 "pertence a um grupo" e "Grupos 2 a 4" × "2 e 3"; m9 conectivos e fórmulas repetidos; m10 4.3 com p sem rótulo e z conservador não dito; m11 Introdução com ~0,65 página; m12 ordem das figuras e hífen × meia-risca nos anos; m13 Seção 6 sem a robustez de SH4 que a F3 pedia; m14 "As duas últimas" ambíguo; m15 PDPs e PROCIS sem citação das portarias que já estão no `.bib` |

**Ordem de correção:** não há FATAL. MAJOR na ordem das fases do clo-author: M1 (identificação, item 2) → M2 e M10 juntos (M2 depende do 35,98, que M10 mostra sem fonte no código) → M3 e M4 (inferência) → M5 e M6 (falsificação, itens 4 e 5) → M7 → M8 (item 1) → M9. Depois os MINOR, de m1 a m15. Toda correção de M2 a M7 mexe no Resumo, na Introdução ou na Conclusão: fazer as frases dessas três seções numa leva só, no fim, para não reescrever duas vezes. Folga na p. 6: cerca de 8 linhas abaixo da Conclusão; M1, M2, M3 e M4 somam texto e pedem corte equivalente (candidatos: m9 e o parágrafo da DAG em 3.1).

---

## Fase 1 (clo-author): o que o artigo afirma

- **Tipo:** forma reduzida, causal.
- **Desenho:** SDID com adoção simultânea (abril de 2012); TWFE e *event study* como comparação.
- **Estimando:** τ = E[Y(1) − Y(0) | D = 1, t ∈ 2012-2016], efeito da inclusão no Anexo I, chamado de ITT em relação ao uso da margem, para os 44 tratados.
- **Tratamento e controle:** 44 NCMs dos caps. 29 e 30 no Anexo I × 1.251 NCMs dos mesmos capítulos fora dele, com piso de US$ 10 mil.
- **Outcome:** importação FOB do ano / média 2007-2011 do NCM.
- **Afirmação principal:** "não há evidência de redução" das importações; estimativa pontual positiva e frágil.

## Os seis itens da Q5

| Item do enunciado | Onde | Situação |
|---|---|---|
| 1. Pergunta clara e novidade, em meia página | Introdução | Pergunta clara (fim do 3º parágrafo). A novidade não está escrita (M8). Ocupa ~0,65 página (m11). |
| 2. Fonte de variação, hipótese-chave, estimando (ATE, ATT ou LATE) | 3.1 | Fonte de variação e equação do estimando presentes; o texto não diz ATT (M1); hipótese-chave incompleta frente à Seção 6 (M1). |
| 3. Tabela principal com EP adequados | Tabela 1 | Presente; TWFE com cluster por NCM; o EP principal do SDID é o placebo, contestável com 44 tratados (M4). |
| 4. Teste de falsificação | Seção 5, Tabela 1, Figura 3 | Presente; leitura do placebo otimista (M6); pré-coeficientes em parte mecânicos (M5). |
| 5. Uma figura | Figura 2 (e DAG) | Presente; leitura do ajuste pré e do fim da série incompleta (M2, M5). |
| 6. Resposta ao parecerista: três críticas, o que mudou ou por que não | Seção 6 | Presente e no formato pedido; um número errado (M9); a hipótese que a resposta diz ter mudado não está na 3.1 (M1); F3 omitiu a robustez de SH4 (m13). |

## FATAL

Nenhum. Os seis itens estão no artigo, o estimando é coerente entre as seções, os números das tabelas batem com o texto e nenhuma referência é inventada. O que segue enfraquece a leitura do resultado, não o derruba.

## MAJOR

### M1. A 3.1 não nomeia o ATT e a hipótese-chave não tem a condição de seleção que a Seção 6 diz ter entrado
**Categoria:** Fidelidade da identificação (clo-author 3); fase 2A.
**Onde:** 3.1, "Trata-se, portanto, de um ITT em relação ao uso da margem, que vale só para os 44 tratados." e "A hipótese-chave é a de tendências paralelas ponderadas, isto é, com os pesos de unidade e de tempo do SDID, a trajetória dos controles reproduz a que os tratados teriam seguido sem o decreto". Seção 6: "a hipótese passou a exigir que a escolha não dependa de choques posteriores a 2012".

**Problema.**
1. O item 2 do enunciado pede o estimando como ATE, ATT ou LATE. O artigo nunca escreve "ATT" (zero ocorrências no `main.tex`), embora a equação condicione em D = 1 e o brief diga "É o ATT da inclusão no Anexo I". "ITT" sozinho não está na lista do enunciado.
2. A condição de seleção (a escolha dos NCMs não depende de choques nas importações a partir de 2012) não está na hipótese-chave. Aparece só como parêntese no parágrafo da DAG ("uma escolha que antecipe a queda futura da importação continua sem controle"). A Seção 6 afirma que a hipótese "passou a exigir" isso: o leitor procura na 3.1 e não acha.
3. Não antecipação e SUTVA aparecem como caminhos da DAG, não como hipóteses.
4. "a trajetória dos controles reproduz a que os tratados teriam seguido" sugere igualdade de nível; com efeitos fixos de unidade, o que se exige é que a variação seja a mesma (o próprio 3.2 diz que "os níveis não precisam coincidir").

**Por que compromete.** É a primeira pergunta da arguição ("ATT ou ITT?"; "qual é a hipótese-chave?"). Na rodada 1, M1 já tinha apontado a troca de nome; a correção do brief não chegou inteira ao artigo.

**O que corrigir no texto.** Na 3.1: "Trata-se do ATT da inclusão no Anexo I, que é um ITT em relação ao uso da margem e vale só para os 44 tratados." Na hipótese: "... a variação da trajetória ponderada dos controles reproduz a que os tratados teriam seguido sem o decreto, e a escolha dos NCMs para o Anexo não depende de choques nas importações a partir de 2012. Supõe-se também que não há antecipação e que o decreto não afeta os controles (SUTVA)." O parêntese da DAG pode então encurtar.

**O que mudaria a avaliação:** a 3.1 com o ATT nomeado e as quatro hipóteses que a DAG e a Seção 6 usam.

### M2. O τ̂ é, em boa parte, um único NCM, e o texto dilui isso em "poucos produtos"
**Categoria:** Afirmações e evidência (clo-author 2); fase 2B (checagem de sinal e magnitude).
**Onde:** Resumo e Introdução, "o sinal depende de poucos produtos"; 4.1, "os tratados ficam abaixo do sintético em 2012 e só se afastam dele a partir de 2013, com a distância crescendo até 2016"; 4.2, "(embora mudem também outros NCMs e, portanto, não isolem o seu efeito) [...] Logo, entende-se que o sinal positivo depende de poucos produtos"; Conclusão, "o sinal depende de poucos produtos".

**Problema.** As robustezes que o texto usa como prova, (iii) e (vi), tiram 22 e 12 tratados (e centenas de controles); não mostram que são "poucos produtos", e o próprio texto admite que não isolam o 2937.19.90. Mas a conta existe sem reestimar nada. No SDID, τ̂ = (média dos tratados no pós − Σλ_t × média dos tratados em t) − (a mesma conta no sintético), como confere o `tau_conf` do bloco 3 do script. Com λ_2011 = 1, cada tratado entra na primeira parte com (ȳ_i,pós − y_i,2011)/44. Para o 2937.19.90, ȳ_pós = 35,98, e 0 ≤ y_2011 ≤ 5 (a média de 2007-2011 é 1 e o y não é negativo). Logo, **esse NCM responde sozinho por 0,70 a 0,82 do τ̂ de 1,096 (64% a 75%)**. Em 2016, 131,19/44 ≈ 2,98 da média dos tratados, que está perto de 5 na Figura 2: a "distância crescendo até 2016" é sobretudo ele. Isso também explica o EP jackknife (que tira um NCM de cada vez) quase o dobro do placebo.

O sinal positivo também fica sem leitura econômica. O texto só considera o transbordamento do Grupo 1 (medicamento nacional com fármaco importado) para os **controles**; mas o Grupo 3 do Anexo são justamente fármacos nacionais do cap. 29, que também são **tratados**. Se o Grupo 1 aumenta a importação de fármacos que estão entre os tratados, τ̂ é viesado para cima, o que é compatível com o efeito positivo concentrado no cap. 29. É hipótese, não teste.

**Por que compromete.** O Resumo e a Introdução apresentam 1,096 como "a estimativa", e o leitor entende um efeito médio dos 44 produtos. É, em dois terços ou mais, um produto. Um efeito que dobra a importação média, sem leitura, é o tipo de magnitude que a checagem de sanidade do clo-author manda explicar.

**O que corrigir no texto.** Na 4.2, trocar o parêntese pela conta: "Como todo o peso de tempo está em 2011 e o y desse NCM em 2011 não passa de 5, só ele responde por 0,70 a 0,82 do $\hat{\tau}$ de 1,096." Na 4.1, dizer que a distância de 2015-2016 vem em boa parte dele. No Resumo, na Introdução e na Conclusão, "depende de poucos produtos" → "depende sobretudo de um único NCM". Opcional, se couber: uma frase na 3.1 ou na 4.3 com o transbordamento do Grupo 1 para fármacos tratados, como hipótese. A conta depende do 35,98, que não sai do código (M10).

**O que mudaria a avaliação:** a decomposição no texto e o Resumo dizendo "um NCM".

### M3. O MDE é do tamanho de uma queda quase total da importação, e o texto não lê o nulo por aí
**Categoria:** Inferência (fase 3, poder); Afirmações e evidência.
**Onde:** 3.2, "um resultado nulo só é informativo se o MDE também for pequeno"; 4.1, "Outrossim, o próprio $\hat{\tau}$ fica abaixo do MDE (1,376), ou seja, o desenho teria menos de 80% de poder para detectar um efeito desse tamanho"; Conclusão, "não encontrar redução é compatível com uma margem que pesou em poucas compras".

**Problema.** O texto prepara a leitura pelo MDE e não a faz. O outcome não fica abaixo de zero, e o nível contrafactual dos tratados no pós (o sintético na Figura 2) fica perto de 1,4-1,6. A maior redução possível é, portanto, da ordem de −1,4: importação zerada. O MDE com o EP placebo (1,376) é desse tamanho; com o jackknife, 2,8 × 0,908 = 2,54, acima de qualquer redução possível. Ou seja, o desenho só detectaria com 80% de poder uma queda que zerasse quase toda a importação dos tratados, e, com o EP conservador, nem essa. A frase da 4.1 usa o MDE para o efeito positivo, que não é a hipótese em jogo.

**Por que compromete.** A conclusão do artigo é "não há evidência de redução". Sem dizer o que o desenho conseguiria ver, o leitor toma ausência de evidência por evidência de ausência, que é exatamente o erro que a 3.2 diz querer evitar.

**O que corrigir no texto.** Trocar a frase do "Outrossim" por: "Como o outcome não fica abaixo de zero e o sintético fica perto de 1,5 no pós (Figura 2), o MDE de 1,376 equivale a uma queda quase total da importação dos tratados; com o EP jackknife, o MDE (2,54) passa de qualquer queda possível." Na Conclusão: "não encontrar redução diz pouco, porque o desenho só detectaria uma queda quase total; isso é compatível com uma margem que pesou em poucas compras". O IC jackknife do efeito principal, [−0,684; 2,876], também mostra o que se pode descartar: reduções maiores que 0,68 da média pré.

**O que mudaria a avaliação:** uma frase que diga, em unidades do outcome, que redução o desenho detectaria.

### M4. EP placebo como principal com 44 tratados, contra a orientação do próprio método, e uso seletivo do jackknife
**Categoria:** Inferência (fase 3); Fidelidade de citação (fase 4).
**Onde:** 3.2, "O erro-padrão principal é o placebo do próprio pacote [...] e por isso o EP jackknife (que retira um NCM de cada vez) entra como conferência"; 4.2, "(v) [...] sobe para 1,298 (intervalo de 0,248 a 2,349). Ou seja, o resultado não vem apenas da escolha de 2011"; 4.3, "só é significativa no cap. 29 (1,362, com p de Holm de 0,007)" e "a de 25% tem o maior efeito (2,500, com p de Holm de 0,003)".

**Problema.** Arkhangelsky et al. (2021, seção 5) desenham o bootstrap e o jackknife para painéis com muitos tratados, e o jackknife é conservador em geral (Teorema 2; exato com efeito constante). O placebo é a saída para poucos tratados (sobretudo um só) e "depende fundamentalmente" de homocedasticidade entre unidades, que o artigo admite ser discutível. Com 44 tratados, a ordem do artigo é a inversa da do método. A Tabela 3 mostra o sintoma: cap. 29 e cap. 30 têm o mesmo EP (0,436) e o mesmo MDE (1,220), porque o placebo só usa os controles e o número de tratados (22 em cada). O texto usa o jackknife para enfraquecer o efeito principal, mas não o aplica à (v) (IC jackknife [−0,903; 3,499], que inclui o zero) nem ao placebo de 2010 (M6). A heterogeneidade só tem EP placebo, e as significâncias da 4.3 herdam o problema.

**Por que compromete.** "O intervalo só exclui o zero com o EP placebo" está no Resumo; um leitor do método pergunta por que o placebo é o principal. A escolha não é uma decisão fechada do prompt, mas mudar a coluna da Tabela 1 é código; aqui só cabe texto.

**O que corrigir no texto.** Na 3.2: "Com 44 tratados, o EP jackknife é o que Arkhangelsky et al. (2021) desenham para esse caso, e é conservador quando os efeitos variam entre NCMs; o placebo vale sobretudo com poucos tratados e supõe que tratados e controles tenham erros com a mesma distribuição. Por isso, onde os dois divergem, a leitura segue o jackknife." Na 4.2, dizer que o IC da (v) inclui o zero com o jackknife. Na 4.3, dizer que as significâncias usam só o EP placebo, que não varia com os tratados (daí o mesmo EP nos dois capítulos).

**O que mudaria a avaliação:** a justificativa da escolha no texto e a leitura do jackknife aplicada a todas as estimativas que o texto usa como evidência.

### M5. O ajuste pré da Figura 2 e os pré-coeficientes são em parte mecânicos
**Categoria:** Fidelidade da identificação; fase 2A (evidência de pré-tendência) e 2B.
**Onde:** 3.1, "por isso a Figura 2 mostra o ajuste no pré-período"; 4.1, "A Figura 2 mostra que as duas trajetórias praticamente coincidem de 2007 a 2011"; Seção 5 e Resumo, "não detectam diferença entre tratados e controles antes do decreto".

**Problema.** Cada NCM tem média 1 em 2007-2011 por construção. A média dos tratados e qualquer média ponderada dos controles (pesos somando 1) têm, portanto, média 1 no pré. Com muitas unidades, as duas linhas ficam perto de 1 em todos os anos pré quase por definição, e o ajuste da Figura 2 informaria pouco mesmo com pesos ruins. No *event study*, a mesma restrição faz as diferenças tratado − controle somarem zero em 2007-2011: não pode haver diferença de nível no pré, só de forma. O texto usa a coincidência das linhas como apoio à hipótese sem avisar.

**Por que compromete.** É a evidência visual da hipótese-chave (itens 4 e 5). O professor que perceber a normalização vai perguntar o que a figura prova.

**O que corrigir no texto.** Na 4.1 (ou na nota da Figura 2, se o Eduardo aceitar mexer no argumento da nota): "Como cada NCM tem média 1 no pré por construção, a coincidência dos níveis em 2007-2011 é em parte mecânica; o que a figura informa é a ausência de tendências divergentes, e o placebo de 2010 é o teste formal." Ajustar "não detectam diferença" no Resumo para "não detectam tendência diferente".

**O que mudaria a avaliação:** o aviso no texto.

### M6. O placebo de 2010 é negativo, com p de 0,10 (placebo) e 0,06 (jackknife), e o texto o lê como "não detecta diferença"
**Categoria:** Inferência; fase 2A.
**Onde:** Seção 5, "mostra $\hat{\tau} = -0{,}177$, com intervalo de $-0{,}389$ a 0,034, que inclui o zero"; Resumo, "O placebo de 2010 [...] não detectam diferença".

**Problema.** z = −0,177/0,108 = −1,64, p = 0,10 com o EP placebo; com o EP jackknife da própria Tabela 1 (0,095), z = −1,86, p = 0,06. O IC de 95% inclui o zero com os dois, então o texto não está errado, mas omite que o placebo está no limite de 10% e é negativo (tratados caindo em relação aos controles em 2010-2011). É o padrão que a antecipação pela Lei 12.349/2010 produziria, e que puxaria τ̂ para cima com λ_2011 = 1. A resposta já está no artigo: a (v), sem 2011 e 2012, dá τ̂ maior (1,298), não menor. Falta ligar as duas coisas.

**Por que compromete.** É o item 4 e a pergunta óbvia da arguição ("o placebo negativo não é antecipação?"). O texto que usa o jackknife contra o efeito principal e o ignora no placebo fica exposto (M4).

**O que corrigir no texto.** Na Seção 5: "O sinal é negativo e o p-valor fica perto de 10% (0,10 com o EP placebo; 0,06 com o jackknife), o que seria compatível com antecipação em 2011; mas a robustez (v), sem 2011 e 2012, dá um $\hat{\tau}$ maior, e não menor, de modo que a antecipação não parece produzir o efeito positivo."

**O que mudaria a avaliação:** o p-valor e a ligação com a (v) no texto.

### M7. "1,096 vez a média pré" no Resumo e na Introdução lê-se como alta de 9,6%
**Categoria:** Afirmações e evidência (efeito com unidade); interpretação do coeficiente.
**Onde:** Resumo, "A estimativa é positiva (1,096 vez a média pré)"; Introdução, "A estimativa pontual é positiva (1,096 vez a média pré de cada produto)".

**Problema.** "1,096 vez a média pré" diz, ao pé da letra, que a importação passou a 1,096 vez a média, isto é, 9,6% acima. O efeito estimado é uma diferença de 1,096 média pré em relação ao sintético, cerca de 110% da média pré. A 4.1 escreve certo ("o equivalente a 1,096 vez essa média a mais do que o controle sintético"); o Resumo e a Introdução, que são o que o professor lê primeiro, não.

**Por que compromete.** Erro de interpretação de coeficiente no Resumo, que o enunciado avalia.

**O que corrigir no texto.** Resumo e Introdução: "positiva (um acréscimo equivalente a 1,096 vez a média pré de cada produto em relação ao controle sintético)".

### M8. A novidade não está escrita na Introdução
**Categoria:** Estrutura e fluxo (contribuição nas 2 primeiras páginas).
**Onde:** Introdução, "As avaliações da política, contudo, olham para as próprias licitações [...] Para responder, o trabalho troca as licitações pelo comércio exterior."

**Problema.** O item 1 pede "a novidade do tema". O texto a sugere (troca as licitações pelo comércio exterior), mas não a afirma. O brief tem a frase: "Na busca de 04/12/2026 não encontramos estudo que use dados de comércio exterior no nível do produto (NCM) com DiD ou controle sintético para essa política."

**O que corrigir no texto.** Uma frase no 4º parágrafo: "Até onde sabemos, é a primeira avaliação da margem com dados de comércio exterior por produto e um desenho de DiD ou controle sintético." Para não crescer, cortar em troca algo da motivação (m11).

### M9. Os 15 tratados perdidos são 12 pela correspondência e 3 que nunca aparecem no Comex
**Categoria:** Afirmações e evidência (números contra tabela, INV-11).
**Onde:** 2.2, "Como a NCM mudou em 2012, ficam só os códigos com correspondência um para um [...] o que deixa 44 dos 59 tratados"; Seção 6, "Agregar os códigos alterados, o que recuperaria 15 tratados, ficou para depois."

**Problema.** A Tabela 4 (apêndice) tem 12 códigos "Sai pela correspondência" e 3 "Nunca aparece no Comex" (2933.59.04, 2934.99.10 e 3002.90.90). Agregar os códigos alterados recuperaria no máximo 12, não 15. A 2.2 atribui as 15 perdas à correspondência.

**Por que compromete.** Número do texto que não bate com a tabela do próprio artigo; o professor confere com o apêndice.

**O que corrigir no texto.** 2.2: "o que deixa 44 dos 59 tratados (12 saem pela correspondência e 3 nunca aparecem no Comex Stat; Tabela 4)". Seção 6: "o que recuperaria até 12 tratados". Resolve também m2.

### M10. Os números do 2937.19.90 (35,98 e 1,09) não saem do código
**Categoria:** Afirmações e evidência (mapa número-fonte, INV-22); reprodutibilidade.
**Onde:** 4.2, "cujo y médio no pós é de 35,98, contra uma mediana de 1,09 nos controles".

**Problema.** Os dois números estão no `MEMORY.md` de 05/12 (diagnóstico interativo), mas não em nenhuma tabela nem no `5_q5_mini_artigo.R` (busca por 29371990, mediana e y médio pós sem resultado fora da lista de tratados). O λ_2011 = 1 e o Wald saem do script (impressos no console, linhas 327 e 470); esses dois não. A correção de M2 também depende do 35,98.

**Por que compromete.** O enunciado pede o código rodando do `_master.R`; um número do texto que nenhum script gera não é reprodutível, e é justamente o número que sustenta a leitura do resultado.

**O que corrigir.** Fora do escopo do texto (o problema está em `code/`): acrescentar ao bloco 4 do script três linhas que calculem e imprimam o y médio pós do 29371990 e a mediana dos controles, sem estimação nova. Decisão do Eduardo. Se não entrar no código, o texto deve dizer que o número vem de um diagnóstico à parte ou deixar de citá-lo.

## MINOR

- **m1. Siglas e jargão sem forma por extenso (Qualidade da escrita; Notação).** NCM (Nomenclatura Comum do Mercosul) aparece no Resumo e na Introdução sem expansão; SH (Sistema Harmonizado) em SH2007, SH2012 e SH6; DiD (diferenças em diferenças) no Resumo e na 3.2; TWFE (efeitos fixos de dois sentidos, *two-way fixed effects*) na 3.2; EP usado na 3.2 ("o EP jackknife") sem ter sido introduzido; IFA (insumo farmacêutico ativo) na 3.1; SUTVA na 3.1; PROCIS (Programa para o Desenvolvimento do Complexo Industrial da Saúde) na 3.1; Pintec na Introdução; FOB na 2.2. Notação: "y médio" na 4.2, em minúscula, contra $Y_{it}$ da 2.2.
- **m2. Tabela 4 nunca citada (Compilação; LaTeX e forma).** `tab:tratados` está no apêndice e nenhum `\ref` aponta para ela. Citar na 2.2 (ver M9).
- **m3. Wald (Inferência; Notação).** Seção 5, "estatística de 1,573, com p = 0,179": é uma estatística F com 4 restrições (p = 0,179 bate com F(4; ~1.290)); dizer "F". Os pré-coeficientes do TWFE testam tendências paralelas sem pesos, não a hipótese ponderada do SDID (já era M7 da rodada 1): "apontam na mesma direção" deve dizer que é a hipótese do TWFE. O número só sai no console do script; se o Eduardo aceitar mexer no argumento de nota da Figura 3, cabe lá.
- **m4. SPE/MF só em lotes (Literatura).** Conclusão, "os fornecedores nacionais venceram 72,0% dos lotes, quase sempre sem precisar dela". A Tabela 10 da SPE/MF (2015, p. 23) diz também que esses lotes são 29,0% do valor, que os estrangeiros levaram 71,0% do valor e que a margem efetiva cobriu 11,1% do valor (3,6% dos lotes). Para um artigo sobre importações, o valor importa mais que o lote. Acrescentar "(29,0% do valor)" ou trocar a métrica.
- **m5. Gadelha (2003) quase literal sem aspas (Literatura).** Introdução, "o descreve como uma instância determinante da dinâmica industrial do complexo, graças ao seu poder de compra, de indução e de regulação". O original (p. 525-526) tem "uma instância determinante da dinâmica industrial do complexo, graças a seu elevado poder de compra de bens e serviços, ao poder de indução [...]". Ou aspas com página (citação direta, como decidido), ou paráfrase de fato.
- **m6. Non sequitur no Resumo (Qualidade da escrita).** "mas o intervalo só exclui o zero com o erro-padrão placebo e o sinal depende de poucos produtos, de modo que não há evidência de redução". A falta de evidência de redução vem de nenhuma especificação dar estimativa negativa significativa, não da fragilidade do positivo. Reescrever junto com M2, M3 e M7.
- **m7. DAG × texto (Fidelidade da identificação).** 3.1, "que passa pelas compras federais com a margem ($G$ [...]) e por qualquer outro canal do decreto". A Figura 1 não tem seta direta D → Y; o "qualquer outro canal" não aparece. Como a figura não muda, dizer no texto que G resume os canais ou que o efeito total inclui canais fora da figura.
- **m8. Grupos e faixas (Notação).** 2.1, "Cada código do Anexo pertence a um grupo com a sua faixa": quatro códigos do cap. 30 juntam produtos dos Grupos 1 e 2 (Tabela 4, "8% e 20%"). E "20% nos Grupos 2 a 4" no texto × "20% = Grupos 2 e 3" nas notas das Tabelas 3 e 4, sem dizer que o Grupo 4 (adjuvantes) não tem códigos nos caps. 29 e 30.
- **m9. Conectivos e fórmulas repetidos (Qualidade da escrita, padrões de IA do clo-author).** "Outrossim" (4.1), "Convém ressaltar que" (5), "entende-se que" (3.1 e 4.2), "Ademais" (3.2 e 4.1), "tal/tais" 9 vezes, "portanto" 3 vezes; o parágrafo da DAG na 3.1 tem ~230 palavras e cinco movimentos ("Já", "Por outro lado", "Por fim", "Assim"). É o lugar natural para cortar o espaço que M1 a M4 pedem.
- **m10. 4.3 (Inferência; escrita).** "e a diferença entre eles não o é (0,539)": o número é o p de Holm e não tem rótulo. O z das diferenças ignora a covariância dos controles comuns, que é positiva; o teste é, então, conservador, e vale dizer.
- **m11. Introdução com ~0,65 página (Estrutura).** O item 1 pede pergunta e novidade em meia página; a revisão de literatura dentro da Introdução a estica. Se M8 entrar, compensar no parágrafo de Thirlwall.
- **m12. Ordem e tipografia (LaTeX e forma).** A Figura 2 é citada na 3.1 antes da Figura 1. Os anos usam hífen no texto e nas notas (2007-2011) e meia-risca nas legendas das Figuras 2 e 3 (2007--2016); escolher um.
- **m13. Seção 6, terceira crítica (Resposta ao parecerista).** A F3 da rodada 1 pedia também a robustez sem os SH4 alterados em 2012, que não foi feita e não é mencionada; e a M8 da rodada 1 pedia cluster por SH4, que também não aparece nas limitações. Uma oração resolve.
- **m14. "As duas últimas" (Qualidade da escrita).** 4.2, "As duas últimas têm em comum a saída do 2937.19.90": a frase anterior lista (ii), (iii) e (vi); trocar por "A (iii) e a (vi)".
- **m15. PDPs e PROCIS sem fonte (Literatura).** A 3.1 e a Conclusão tratam as PDPs e o PROCIS como a principal ameaça sem citar as portarias que já estão no `.bib` (`ms2012portaria837`, `ms2012portaria506`). Citar na primeira menção da 3.1.

## Conferência dos números

| Número no texto | Fonte | Situação |
|---|---|---|
| 44 tratados, 1.251 controles | Tabela 1 | ok |
| 1,096; 0,491; [0,133; 2,059]; 0,908; 0,963; 0,873; 1,376 | Tabela 1 | ok |
| −0,177; [−0,389; 0,034]; 0,302 | Tabela 1 | ok |
| 1,109; 1,298 [0,248; 2,349]; 0,838; 0,651; −0,158; 23,589 | Tabela 2 | ok |
| 1,362 (Holm 0,007); 0,539; 2,500 (Holm 0,003); "nenhuma diferença a 10%" (0,539; 0,539; 0,112; 0,167) | Tabela 3 | ok |
| 8%, 20%, 25%; Grupos 1 a 6; fim de 2016 (Grupo 1) e março de 2017 | Decreto 7.713, art. 6º, na redação do 8.626 | ok (m8) |
| 66 e 59 NCMs | MEMORY 04/12 (Anexo conferido) | ok |
| 44 de 59; "recuperaria 15" | Tabela 4: 12 + 3 | errado (M9) |
| 31,1% | script, bloco 0c; MEMORY 05/12 | ok |
| US$ 10 mil; US$ 12,7 mil | MEMORY 05/12; comentário do script | ok |
| λ_2011 = 1; pesos da (v) "espalhados entre 2007 e 2010" | console do script (bloco 1); MEMORY 05/12 | ok, sem tabela |
| F = 1,573; p = 0,179 | console do script (bloco 2); MEMORY 05/12 | ok, sem tabela (m3) |
| 35,98; 1,09 | só MEMORY 05/12 | sem fonte no código (M10) |
| 85 de 2.337 lotes; 3,6%; 72,0%; jan/2012 a jul/2015 | SPE/MF (2015), Tabela 10 e descrição da amostra | ok (m4) |
| 200 repetições; 1,96; 2,8 | nota da Tabela 1; Bloom (1995) | ok |

## Conferência das referências

Todas as 28 chaves citadas existem no `referencias.bib`, e nenhuma referência do PDF ficou com "??".

| Citação | O que o texto atribui | Situação na fonte |
|---|---|---|
| Thirlwall (1979) | crescimento de longo prazo ≈ crescimento das exportações / elasticidade-renda das importações | PDF sem camada de texto; é a lei na forma usual |
| Araujo e Lima (2007) | elasticidade como média setorial ponderada pela participação nas importações | ok (ANPEC 2006: "ponderadas pela participação de cada setor") |
| Gouvêa e Lima (2010) | evidência a favor da versão multissetorial na América Latina e na Ásia | ok (ANPEC 2009: Argentina, Brasil, Colômbia, México; Coreia, Malásia, Filipinas, Singapura; a multissetorial não é rejeitada em nenhum) |
| Gadelha (2003) | Estado como instância determinante; vulnerabilidade externa | ok no conteúdo; redação quase literal (m5) |
| Gadelha e Temporão (2018) | poder de compra do Estado nas PDPs | ok (resumo e seção das PDPs) |
| Paranhos, Mercadante e Hasenclever (2020) | grandes farmacêuticas nacionais ampliaram esforços entre as Pintec 2008 e 2014 | ok (Pintec 2008, 2011 e 2014) |
| Paranhos et al. (2021, TD 021) | farmoquímica não acompanhou a farmacêutica, apesar da retomada da política industrial | ok (o estudo é de Brasil e Argentina) |
| SPE/MF (BRASIL, 2015b) | avaliações olham as licitações; 85 de 2.337 lotes; 72,0% | ok (m4) |
| Rauen (2016) | falta de dados sobre o uso efetivo da margem | ok ("Ausência de informação de uso efetivo") |
| Arkhangelsky et al. (2021) | SDID; pesos; placebo | ok no método; a leitura dos EP contraria a seção 5 do artigo (M4) |
| Abadie, Diamond e Hainmueller (2010); Cunningham (2021); Imbens (2020); Roth et al. (2023); Bloom (1995); Holm (1979); Chen e Roth (2024) | método | ok |
| Sant'Anna (2026) | protocolo de revisor do clo-author | ok (README em `bibliografia/`) |
| Leis, decretos, Res. Camex, Portaria 978, Comex Stat, Base dos Dados, Rastreador NCM | contexto e dados | ok |

## Forma e compilação

- Corpo termina na p. 6 (a Conclusão acaba com ~8 linhas livres no pé); 12 páginas no total; apêndice da p. 10 à 12.
- Sem *overfull* ou *underfull* no `main.log`; nenhuma referência ou citação indefinida; o PDF (17:42) é posterior ao `.tex` (17:31).
- Referências cruzadas certas (Tabelas 1 a 3, Figuras 1 a 3, "subseção 2.2" e "subseção 3.1" escritas à mão, mas corretas), exceto a Tabela 4, que não é citada (m2).
- Nada passa da margem nas páginas renderizadas; a Tabela 3 cabe, com as colunas "MDE" e "Tratados" apertadas.

## Status da rodada 1 (adendo de R&R do clo-author)

| Crítica de 04/12 | Status no artigo | Nota |
|---|---|---|
| F1 estimando sem identificação (PDP) | Resolvido em parte | Estimando trocado; PDP declarada como confundidor aberto. Falta nomear o ATT (M1). |
| F2 seleção pela trajetória esperada | Resolvido em parte | Frase do SDID retirada; (ii) entrou; a condição de seleção não está na hipótese da 3.1 (M1). |
| F3 NCM no ano do tratamento | Resolvido em parte | 1:1 e (vi); robustez de SH4 e agregação não feitas; SH4 não mencionado (m13). |
| M1 ITT × ATT | Em parte | Só "ITT" no artigo (M1). |
| M2 2012 parcial | Resolvido | Robustez (v). |
| M3 antecipação | Resolvido | (v) e placebo 2010; falta ligar os dois (M6). |
| M4 caminhos múltiplos | Resolvido | Uma principal; Holm na heterogeneidade. |
| M5 log(1 + x) | Resolvido | Outcome normalizado (Chen e Roth); efeito colateral: ajuste pré mecânico (M5) e cauda direita longa (M2). |
| M6 log do saldo | Resolvido | Saiu. |
| M7 falsificação fora do estimador principal | Resolvido em parte | Placebo no SDID e Figura 2; os pré-coeficientes do TWFE ainda são lidos como apoio da hipótese ponderada (m3). |
| M8 inferência | Em parte | Placebo e jackknife reportados; a ordem entre eles é contestável (M4); cluster por SH4 não feito nem dito (m13). |
| M9 faixas | Resolvido | Descritivo, N por faixa, Holm. |
| M10 poder e primeira etapa | Em parte | MDE reportado e SPE/MF citado; o MDE não é lido contra a escala do outcome (M3). |

## Perguntas para a arguição de 07/12

1. O τ̂ é ATT, ITT ou os dois? Por quê?
2. Quanto do 1,096 vem do 2937.19.90? (0,70 a 0,82, pela conta de M2.)
3. Que redução o desenho conseguiria detectar com 80% de poder?
4. Por que o EP placebo é o principal com 44 tratados? Por que cap. 29 e cap. 30 têm o mesmo EP?
5. O placebo de 2010 é negativo com p de 0,10. Isso é antecipação? Por que a (v) dá um τ̂ maior?
6. A normalização pela média pré não torna o ajuste pré da Figura 2 automático?
7. Em que direção as PDPs viesam τ̂? E o transbordamento do Grupo 1 para os fármacos tratados do cap. 29?
8. De onde saem o 35,98 e o 1,09? Que linha do código os gera?
