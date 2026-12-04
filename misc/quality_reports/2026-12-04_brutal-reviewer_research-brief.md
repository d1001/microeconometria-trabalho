# /brutal-reviewer — RESEARCH_BRIEF.md (rodada 1, estratégia)

- **Data:** 2026-12-04
- **Revisor:** /brutal-reviewer. O comando do clo-author não está instalado, então a revisão foi feita em linguagem natural com o mesmo escopo e a mesma classificação (Manual, slide 31).
- **Objeto:** `RESEARCH_BRIEF.md`, rascunho de 04/12 (commit `3fc5c35`). Nenhum dado baixado e nenhum resultado ainda.
- **Escopo:** só o brief: pergunta, dados, estratégia de identificação, inferência e falsificação. O revisor aponta problemas e não edita.
- **Prompt:**
  > O research brief e rode / brutal - reviewer
  > APENAS ele .
  > Sem elogios ; classifique cada
  > falha como FATAL , MAJOR ou MINOR .
  >
  > Salve ao final em quality reports (como o trabalho e o main indicam)

## Resumo

| Classe | Qtde | Itens |
|---|---|---|
| FATAL | 3 | F1 estimando sem identificação (PDP e controles contaminados); F2 seleção dos tratados pela trajetória esperada; F3 quebra da NCM no ano do tratamento |
| MAJOR | 10 | M1 ITT × ATT; M2 2012 parcial e frequência anual; M3 antecipação; M4 garden of forking paths; M5 log(1+x) e zeros; M6 log do saldo; M7 falsificação fora do estimador principal; M8 inferência; M9 heterogeneidade por faixa; M10 poder e primeira etapa |
| MINOR | 7 | m1–m7 |

Ordem de correção: F1 → F2 → F3 antes de baixar dado; depois os MAJOR.

---

## FATAL

### F1. A pergunta de pesquisa não é a quantidade identificada, e o "pacote" do estimando também não é
**Onde:** Pergunta de pesquisa; Estimando; Limitações (PDPs).

**Problema.** A pergunta é se a **margem de preferência** reduziu importações. O próprio brief admite que as PDPs (Portaria GM/MS 837, 18/4/2012) começam no mesmo mês e cobrem produtos "em boa parte coincidentes", e por isso troca o estimando por "o pacote de política industrial associado ao Decreto". A troca não resolve, por dois motivos:
1. Os **controles também recebem o pacote**: o brief diz que medicamentos com PDP fora do decreto ficam no grupo de controle. O "pacote" então não separa tratados de controles. O contraste estimado é "margem + PDP" contra "às vezes PDP, às vezes nada", e não corresponde a nenhum estimando bem definido. Não é o ATT da margem nem o ATT do pacote.
2. O brief não diz o que mais faz parte do "pacote". Sem uma lista fechada (PDP e quais outras ações de política industrial para a saúde vigentes em 2012), o estimando não pode ser escrito em notação potencial, que é a exigência 2 do enunciado.

**Por que compromete.** O enunciado exige fonte de variação, hipótese-chave e estimando. Hoje o título e a pergunta prometem uma coisa e o desenho entrega outra, que nem está definida. Na arguição, "o que o seu τ̂ mede?" não tem resposta.

**O que é preciso para corrigir.**
- Reescrever a pergunta e o título para o que é estimável: "efeito da inclusão no Anexo I (e das políticas que coincidem com ela)". Ou então assumir explicitamente que se estima um limite (por exemplo, um limite superior em módulo para a margem), com o argumento de sinal escrito.
- Definir o tratamento D_i = 1{NCM no Anexo I} e escrever τ = E[Y_it(1) − Y_it(0) | D_i = 1, t ≥ 2012], dizendo o que Y(0) inclui (PDP sim ou não).
- Tratar o controle contaminado: no mínimo, identificar os NCMs de controle com PDP (mesmo uma lista grosseira a partir do anexo da portaria e das listas de produtos estratégicos do MS) e rodar a robustez **sem eles**. Se isso não couber no prazo, o texto precisa dizer, com o sinal do viés, que o controle é parcialmente tratado e que a estimativa é atenuada.

### F2. Os tratados foram escolhidos pela trajetória esperada, e o SDID não resolve isso
**Onde:** Limitações ("Seleção: … por isso o SDiD é usado"); Hipótese-chave.

**Problema.** O brief diz que os NCMs foram escolhidos por serem "estratégicos para o SUS e com capacidade nacional". Produto com capacidade nacional instalada ou em instalação é justamente o produto cuja importação tende a cair **com ou sem** o decreto (produção local entrando, fim de patente com genérico nacional, compras centralizadas do MS crescendo). Isso é seleção sobre o **choque futuro** de Y(0). O SDID repondera unidades e anos para casar níveis e tendências **pré-2012**; ele não corrige uma quebra de tendência em Y(0) que coincide com 2012 e que é a razão da inclusão no Anexo. A frase "por isso o SDiD é usado" afirma uma propriedade que o estimador não tem.

**Por que compromete.** É o clássico regressor endógeno não reconhecido: a regra de atribuição do tratamento depende do resultado potencial pós-tratamento. Um ajuste pré bom não é evidência contra isso.

**O que é preciso para corrigir.**
- Apagar a frase "por isso o SDiD é usado" e escrever a hipótese de verdade: condicional aos pesos, a seleção para o Anexo não depende de choques em Y(0) a partir de 2012.
- Defender a hipótese com algo além do ajuste pré. Opções: (a) um grupo de controle de **candidatos não escolhidos**, isto é, produtos de listas de produtos estratégicos do SUS anteriores ao decreto que não entraram no Anexo I (conferir as portarias do MS antes de citar); (b) um proxy de "capacidade nacional" (exportação brasileira positiva do NCM antes de 2012) usado como corte, comparando tratados e controles com capacidade parecida; (c) no mínimo, discutir explicitamente fim de patente e compras centralizadas como confundidores, com o sinal do viés.

### F3. A NCM muda de definição exatamente no ano do tratamento
**Onde:** Limitações ("Revisões NCM"); Dados (janela 2007–2016).

**Problema.** A adaptação ao SH2012 entra em vigor em 1/1/2012, que é o primeiro ano pós-tratamento numa adoção simultânea. A solução do brief (excluir os NCMs que mudaram de código) é insuficiente:
1. **Códigos que sobrevivem com conteúdo diferente.** Quando uma subposição nova é criada, o código residual ("outros") perde mercadorias sem mudar de número. A série desse NCM tem uma quebra mecânica em 2012 que o SDID vai ler como efeito, em tratados ou em controles.
2. **Tratados sem pré-período.** O Anexo I é de abril de 2012, logo está escrito na NCM já adaptada ao SH2012. O brief não verificou se os 59 NCMs tratados existem com o mesmo código e o mesmo conteúdo em 2007–2011. Um tratado criado em 2012 não tem pré-período.
3. **Mudanças nacionais.** Além das revisões do SH, a NCM de 8 dígitos muda por resolução da Camex ao longo do tempo. O brief fala em "uma revisão", sem ter conferido a tabela de correlação.
4. **Seleção.** Excluir códigos alterados é uma seleção da amostra correlacionada com o momento do tratamento, e o brief não diz quantos NCMs saem.

**Por que compromete.** Com adoção simultânea, qualquer quebra de medida em 2012 se confunde perfeitamente com o tratamento. É erro de dado no sentido do Manual.

**O que é preciso para corrigir.**
- Baixar a correlação NCM do Comex Stat/MDIC e listar, para os caps. 29 e 30, todo código criado, extinto, desdobrado ou com conteúdo alterado entre 2007 e 2016.
- Para cada tratado, confirmar série contínua em 2007–2011 e reportar quantos sobram.
- Ou agregar a SH6 estável (ou a grupos de concordância) nos códigos afetados, ou excluir também os **residuais** afetados, e reportar o número de NCMs perdidos por grupo.
- Robustez: rodar sem qualquer NCM do SH4 que teve alteração em 2012.

---

## MAJOR

### M1. O estimando muda de nome no meio do brief (ITT na Novidade, ATT na Estratégia)
**Onde:** Novidade; Estimando.

A Novidade diz que "analisando [o uso efetivo das margens], a nossa análise obteria o ITT". É o contrário: estimar o efeito da **inclusão** no Anexo, sem olhar se a margem foi usada, já é o ITT (intenção de tratar), ou um ATT da **elegibilidade**. A Estratégia fala em ATT sem dizer de qual tratamento. **Correção:** uma frase única e igual nas duas seções, por exemplo: "ATT da inclusão no Anexo I, que é um efeito de intenção de tratar em relação ao uso efetivo da margem". Sem isso, a pergunta "isso é ATT ou ITT?" na arguição derruba os dois.

### M2. Frequência anual cria o problema de 2012 sem necessidade
**Onde:** Dados (frequência e janela); pendência "tratamento de 2012".

O decreto é de 3/4/2012 e o painel é anual. Se 2012 entra como pós, um quarto do ano não é tratado (atenuação); se entra como pré, contamina o ajuste dos pesos. O Comex Stat é **mensal**. **Correção:** decidir e escrever antes de estimar. Opções: (a) excluir 2012 da estimação; (b) usar trimestre ou semestre, com abril/2012 como início; (c) definir o ano fiscal de abril a março. Reportar a alternativa como robustez.

### M3. A hipótese de não antecipação é afirmada e contrariada no mesmo documento
**Onde:** Hipótese-chave; Limitações (choques comuns).

A hipótese-chave supõe ausência de antecipação. As Limitações dizem que a Lei 12.349/2010 "já anunciava as margens". Se houve antecipação, 2011 (e talvez parte de 2010) não serve como pré, e o SDID vai dar peso de tempo justamente a anos contaminados. **Correção:** tratar 2011 como janela de antecipação (excluir do pré ou estimar com tratamento começando em 2011) e mostrar a robustez. Escrever no texto qual é o primeiro ano limpo.

### M4. O brief diz que o outcome e a especificação estão fixados, mas não estão (garden of forking paths)
**Onde:** Testes múltiplos; Dados (outcome); Especificação principal.

"O outcome principal (importações) e a especificação principal ficam fixados antes da estimação." Ao mesmo tempo continuam em aberto: FOB **ou** kg; dois capítulos rodados "separadamente", que geram dois testes principais; o tratamento de 2012; os zeros; log(1+x) ou outra forma; com ou sem a versão SH6. São pelo menos 2 × 2 × 2 × 2 caminhos. E a correção de Holm é aplicada "por capítulo", o que contradiz o capítulo ser parte da especificação principal. **Correção:** antes de baixar o dado, gravar numa linha `[LEARN]` datada uma única estimativa principal (um capítulo **ou** o empilhado com efeito fixo de capítulo, uma medida, uma forma funcional, uma regra para 2012). Todo o resto é secundário e entra com Holm. Exportações precisam de hipótese escrita (o que se espera e por quê); sem ela, viram um outcome a mais para garimpar.

### M5. log(1 + x) em US$ não tem interpretação e depende da escala
**Onde:** Limitações (forma funcional); Dados (outcome).

Com zeros, o ATT de log(1 + x) depende da unidade (US$, mil US$) e não é uma variação percentual. Chen e Roth (2024, *QJE*, "Logs with zeros? Some problems and solutions") mostram que esse tipo de estimando é arbitrário quando há zeros. Além disso, o Comex Stat só registra fluxos positivos: os zeros não "aparecem", é preciso **criar** o painel completo NCM × ano e decidir o que é zero e o que é código inexistente. E o ATT em log é a média entre NCMs (um NCM de US$ 10 mil pesa o mesmo que um de US$ 100 milhões), não o efeito sobre o volume importado, que é o que a pergunta sobre substituição de importações pede. **Correção:** (a) principal: PPML (`fixest::fepois`) no TWFE ou o SDID em nível normalizado pela média pré do NCM; ou (b) manter log, mas restringir aos NCMs com importação positiva em todo o pré e reportar a margem extensiva à parte. Em qualquer caso, documentar a construção do painel balanceado e quantos NCMs caem por isso.

### M6. "log saldo" não existe
**Onde:** Dados (outcomes secundários).

Os caps. 29 e 30 são deficitários: o saldo é negativo na maioria dos NCMs e o log não está definido. **Correção:** retirar o outcome ou trocar por algo definido (saldo/(X + M), ou X e M em separado).

### M7. A falsificação e o gráfico pré não testam a hipótese do estimador principal
**Onde:** Método; Teste de falsificação; Figura.

O gráfico de tendências pré e os "coeficientes pré-2012" vêm do TWFE **sem pesos**. A hipótese-chave do brief é a das tendências paralelas **ponderadas** do SDID. Um pré-teste do TWFE não diz nada sobre ela (e pré-testes têm pouco poder: Roth, 2022, *AER: Insights*). O placebo em 2009 deixa só 2007–2008 para ajustar os pesos e coincide com a crise de 2008–2009, um choque grande de comércio: se der significativo, não se sabe se é falha de identificação ou a crise. A janela começa em 2007 sem justificativa, embora o Comex Stat tenha NCM desde 1997. **Correção:** (a) falsificação principal dentro do SDID: placebo no tempo (pseudo-tratamento em 2010 ou 2011, estimado só com o pré) e placebo nas unidades (sortear tratados entre os controles); (b) figura principal com a trajetória tratado × sintético do SDID; o event study do TWFE vira apêndice; (c) justificar o início em 2007 (provavelmente a revisão SH2007) ou estender o pré com concordância.

### M8. Inferência: a hipótese do placebo do `synthdid` e o nível do cluster não foram discutidos
**Onde:** Erros-padrão.

O erro-padrão por placebo do SDID (Arkhangelsky et al., 2021) supõe que os erros dos tratados e dos controles têm a mesma distribuição. Isso é implausível quando os tratados são selecionados (ver F2) e tendem a ser produtos de maior volume. O método exige N_co > N_tr, o que o brief não confere para o cap. 30. No `feols`, o cluster por NCM ignora a correlação entre NCMs do mesmo SH4/SH6, que dividem choques de preço e de demanda, e os tratados se concentram em poucas posições. **Correção:** reportar placebo **e** jackknife (há 31 e 28 tratados, o que permite jackknife); contar N_co por capítulo depois do balanceamento; no `feols`, cluster por SH4 (ou dois níveis, NCM e SH4) como robustez, dizendo quantos clusters há.

### M9. Heterogeneidade por faixa não identifica o efeito do tamanho da margem
**Onde:** Pergunta ("O efeito muda com a faixa?"); Heterogeneidade.

As faixas não foram sorteadas: o Grupo 1 é medicamento com IFA importado, e os Grupos 5 e 6 têm outro critério. A diferença de ATT entre faixas mistura tamanho da margem e tipo de produto. O brief ainda omite o Grupo 4 sem explicação, exclui os NCMs com faixas conflitantes sem dizer quantos são e não diz quantos tratados ficam por faixa. Com poucos NCMs por célula, o SDID e o Holm não têm poder. **Correção:** tirar "o efeito muda com a faixa?" da pergunta principal; apresentar as faixas como descritivas ("heterogeneidade por grupo do Anexo, que mistura margem e tipo de produto"); explicar o Grupo 4; tabela com N por faixa; não rodar faixa com menos de cerca de 5 tratados.

### M10. Primeira etapa fraca e tratamento diluído sem cálculo de poder: um nulo não vai ser informativo
**Onde:** Limitações (primeira etapa; tratamento diluído).

"A literatura traz informações que margem em poucos lotes": a frase está sem referência e sem número. O número que a dupla já levantou (SPE/MF, 15/12/2015: margem aplicada em 85 de 2.337 lotes, 3,6%) mostra que a exposição efetiva é ínfima. Além disso, a margem vale só para **compras federais**, que são uma fração das importações do NCM (há compras de estados, municípios e do setor privado), e os códigos residuais diluem o tratamento. O efeito esperado sobre importações agregadas do NCM é próximo de zero por construção. Sem efeito mínimo detectável calculado **antes**, um nulo é indistinguível de falta de poder. **Correção:** citar a fonte da primeira etapa; calcular o MDE com a variância pré dos dados (por exemplo, distribuição dos placebos do SDID no pré) e dizer no texto qual efeito o desenho consegue detectar; se possível, estimar a participação das compras federais nas importações dos tratados (mesmo grosseira).

---

## MINOR

- **m1. Fim da janela.** "2016 (fim da vigência do decreto)" sem fonte, e a vigência levantada no brainstorm é diferente por grupo (Grupo 1 até 31/12/2016; os demais até 30/03/2017). Citar o artigo do decreto e conferir se decretos posteriores incluíram ou retiraram NCMs do Anexo, o que tornaria a adoção escalonada.
- **m2. SUTVA no cap. 29.** O mecanismo do Grupo 1 (medicamento nacional com IFA importado) é citado nas Limitações, mas a robustez SH6 não o cobre, porque IFA e medicamento não dividem SH6. Dizer explicitamente que a estimativa do cap. 29 tem viés por transbordamento e qual é o sinal, ou retirar do controle do cap. 29 os IFAs dos medicamentos tratados.
- **m3. Câmbio.** A depreciação de 2012–2015 só vira problema se as elasticidades forem diferentes entre tratados e controles. Dizer por que seriam ou não; o mais simples é mostrar que o ajuste pré do SDID cobre anos de câmbio volátil.
- **m4. "O SDID ajusta as diferenças de nível e de tendência".** Só ajusta tendências que uma combinação convexa dos controles consiga reproduzir. Se os tratados forem os maiores NCMs do capítulo, ficam fora do envelope dos controles e o ajuste pré é ruim. Reportar o RMSE pré e a figura de ajuste.
- **m5. Implementação.** O `synthdid` não está no CRAN nem no `_master.R`; com R 4.2.2, a instalação via `remotes::install_github` precisa ser testada num clone limpo antes de 06/12. O brief também não diz qual versão do pacote será usada.
- **m6. Escopo.** 2 capítulos × 3 outcomes × 2 medidas × faixas × SH6 × placebos não cabe em 6 páginas nem no prazo de dois dias. Cortar no brief o que não vai para o texto.
- **m7. Texto.** "e e log saldos"; "SDiD" e "SDID" misturados; "a literatura traz informações que margem em poucos lotes" está sem verbo; "Revisões NCM**:" com a formatação quebrada; "Seções em revisão" manda fechar itens [DECIDIR] que não existem mais no arquivo; "Figura:" lista duas figuras, então dizer qual é a figura do enunciado.
