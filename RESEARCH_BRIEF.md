# Research Brief: Compras públicas como política industrial: a margem de preferência do Decreto 7.713/2012 e as importações de fármacos e medicamentos

## Pergunta de pesquisa
A inclusão de fármacos e medicamentos no Anexo I do Decreto nº 7.713, de 3/4/2012, que deu margem de preferência a produtos nacionais nas compras federais, reduziu as importações desses produtos? 

## Novidade
- Na busca de 04/12/2026 não encontramos estudo que use dados de comércio exterior no nível do produto (NCM) com DiD ou controle sintético para essa política. A contribuição é olhar o resultado final pretendido (substituição de importações). Como não observamos se cada compra usou a margem, o que se estima é o efeito da inclusão no Anexo I, ou seja, um efeito de intenção de tratar (ITT) em relação ao uso efetivo da margem.

## Dados
- **Outcome principal:** importações em valor FOB (US$) por NCM de 8 dígitos, do Comex Stat (MDIC), divididas pela média pré do próprio NCM (Y_it = M_it / M̄_i,pré). O ATT fica em proporção da média pré e aceita zero.
- **Acesso aos dados:** Base dos Dados via BigQuery (pacote `basedosdados`/`bigrquery`, com o mesmo `BQ_BILLING_ID`), conjunto `br_me_comex_stat`.
- **Painel:** o Comex Stat só registra fluxos positivos, então o painel NCM × ano é completado com zero. Ficam só os NCMs com média de importação em 2007–2011 de pelo menos US$ 10 mil por ano, abaixo do menor tratado (US$ 12,7 mil): sem esse piso, NCMs com comércio esporádico (média pré de dezenas de dólares) geram valores extremos no outcome normalizado. A regra usa só o pré e não tira tratados. Saem 98 NCMs com média pré zero e 276 abaixo do piso; ficam 44 tratados e 1.251 controles.
- **Revisão da NCM em 2012:** a correspondência NCM 2007 → NCM 2012 vem do Rastreador NCM da SE-Camex (rastreadorncm.mdic.gov.br, aba "Download Completo", arquivo `ncm_completa.xlsx`, baixado à mão para `input/`). Ficam só os NCMs com correspondência um para um entre as duas versões; se só o número mudou, o código de 2007 é renomeado para o de 2012. Saem os códigos desdobrados, agrupados ou reutilizados (mesmo número com outra cesta de produtos, caso dos residuais "outros"). 
- **Frequência e janela:** anual, de 2007 a 2016, com pré em 2007–2011 e pós em 2012–2016. Começa em 2007 porque é o primeiro ano da NCM adaptada ao SH2007 (Res. Camex nº 43/2006). Termina em 2016 porque é o último ano inteiro com todos os grupos tratados: pelo Art. 6 do decreto, na redação do Decreto 8.626/2015, a margem vale até 31/12/2016 no Grupo 1 e até 30/3/2017 nos Grupos 2 a 6 (na redação original, o Grupo 1 ia só até 30/3/2014 e foi prorrogado pelos Decretos 8.225/2014 e 8.626/2015).
- **Tratados:** NCMs do Anexo I do Decreto 7.713 nos caps. 29 e 30. O Anexo I tem 66 NCMs únicos: 31 no cap. 30, 28 no cap. 29 e o restante nos caps. 28, 35, 39 e 96, que ficam fora. Cada código tem a faixa de margem do seu grupo no Anexo: 8% no Grupo 1, 20% nos Grupos 2 e 3 e 25% (20% normal + 5% adicional) nos Grupos 5 e 6. Quatro códigos do cap. 30 juntam produtos do Grupo 1 e do Grupo 2 (faixa ambígua). Depois do filtro da NCM ficam 44 dos 59 tratados, que respondem por 31,1% do valor importado em 2012 pelos 59 códigos (o ano em que todos já estão na NCM 2012). O τ̂ vale para esses 44, não para o Anexo todo (ver Mudança da NCM em 2012).
- **Controles:** NCMs dos caps. 29 e 30 que não estão no Anexo I.
- **Robustez:** (i) sem os controles que dividem o SH6 com algum tratado (SUTVA); (ii) só NCMs com exportação brasileira positiva em 2007–2011, como proxy de capacidade nacional (ver Seleção); (iii) só o cap. 30 (tratados e controles), o que tira o transbordamento para IFA do cap. 29 (ver SUTVA); (iv) sem o piso de US$ 10 mil na média pré, só com média pré positiva (1.527 controles); (v) sem os anos de 2011 (possível antecipação) e 2012 (decreto só a partir de abril), com pré em 2007–2010 e pós em 2013–2016 (ver Antecipação e 2012); (vi) sem os códigos residuais, tratados e controles cuja descrição na tabela de NCM do Comex Stat começa com "Outros"/"Outras" (32 tratados e 974 controles), que são os que mais misturam produtos (ver Tratamento diluído). A (v) usa os mesmos NCMs e o mesmo outcome da principal (44 tratados e 1.251 controles), normalizado pela média de 2007–2011, e por isso só muda a janela. Normalizar pela média de 2007–2010 foi descartado: 4 controles ficariam com média zero e o y máximo subiria de 131 para 6.187.

## Estratégia empírica

### Estratégia de identificação (item 2 do enunciado)
- **Fonte de variação:** inclusão do NCM no Anexo I do decreto (abril de 2012, adoção simultânea para todos os tratados).
- **Estimando:** D_i = 1{NCM no Anexo I}; τ = E[Y_it(1) − Y_it(0) | D_i = 1, t ∈ 2012–2016]. Y(1) é a importação com o NCM no Anexo I (margem de preferência disponível nas compras federais) e Y(0) é a importação sem ele. As PDPs não fazem parte do estimando (ver Limitações). É o ATT da inclusão no Anexo I.
- **Hipótese-chave:** condicional aos pesos do SDID, a trajetória ponderada dos controles reproduz a dos tratados sem o decreto (tendências paralelas ponderadas), e a escolha dos NCMs para o Anexo não depende de choques futuros nas importações. Supõe-se também que não há antecipação (ver Limitações), que o tratamento não afeta os controles (SUTVA) e que nenhuma outra política (PDPs, PROCIS) afeta tratados e controles de forma diferente a partir de 2012 (ver Limitações). O SDID só reproduz trajetórias que uma combinação dos controles consegue imitar, então a figura de ajuste pré entra no texto.
- **DAG (gerada no R):** desenhada com `ggplot2` (nós e setas em coordenadas fixas, sem pacote novo), em preto e branco, e salva em `output/figuras/q5_dag.pdf`; entra no artigo como Figura 1, na subseção Estratégia de identificação.
  ```
  D (inclusão no Anexo I) ──> G (compras federais de produto nacional com a margem; não observado) ──> Y (importação)
  S (seleção: estratégico para o SUS, capacidade nacional) ──> D  e  S ──> Y
  P (outras políticas: PDPs, PROCIS) ──> Y   e   P ┄┄ D (atingem produtos parecidos ao mesmo tempo)
  A (Lei 12.349/2010: margens anunciadas) ──> Y em 2011 (antecipação)
  ```
  O estimando é o efeito total de D sobre Y (ITT), que inclui o caminho por G e qualquer outro canal do decreto (por exemplo, produtor nacional que investe por causa da margem). Como G não é observado por NCM, não condicionamos nele, o que também evita viés por controlar um mediador. O que fecha cada caminho:
  - **D ← S → Y:** os pesos do SDID casam a trajetória pré, o que fecha esse caminho se o efeito de S já aparece no pré; a robustez (ii) fecha em parte o canal da capacidade nacional. O que S faz só depois de 2012 continua aberto (ver Seleção).
  - **D ┄ P → Y:** continua aberto, e é a ameaça principal (ver PDPs e outras políticas); *a posteriori*, tirar os NCMs com PDP.
  - **A → Y:** a robustez (v) tira 2011 e 2012, e o placebo de 2010 ajuda a detectar antecipação.
  - **Fora da DAG:** o transbordamento de D para os controles (IFA do Grupo 1) viola SUTVA e não é um caminho de confusão; as robustezes (i) e (iii) tratam desse caso.

### Estimação e inferência
- **Método:** DiD sintético (SDID; Arkhangelsky et al., 2021, *AER*), pacote `synthdid`. O event study TWFE (`fixest::feols`) serve de comparação.
- **Especificação principal:** um único SDID com tratados e controles dos caps. 29 e 30 juntos, outcome principal, braço único. A robustez (iii) repete a estimação só no cap. 30.
- **Erros-padrão:** placebo do `synthdid`, com o jackknife como conferência; no `feols`, cluster por NCM.
- **Poder:** reportar o IC de 95% e o efeito mínimo detectável (MDE ≈ 2,8 × erro-padrão, para 5% e 80% de poder), para que um nulo possa ser lido.

### Falsificação, robustez e heterogeneidade
- **Teste de falsificação:** placebo no tempo dentro do SDID, com pseudotratamento em 2010 e só os dados de 2007–2011 (um placebo diferente de zero pode vir da antecipação em 2011); coeficientes pré-2012 do event study como apoio. O placebo usa o mesmo y da principal, normalizado pela média de 2007–2011, que inclui o pseudo-pós (2010–2011); isso só muda a escala de cada NCM, como na (v). Normalizar pela média de 2007–2009 foi descartado porque tende a trazer de volta os valores extremos (na (v), a média de 2007–2010 já levava o y máximo a 6.187).
- **Robustez:** as seis especificações (i)–(vi) estão em Dados.
- **Heterogeneidade:** um τ̂ por subgrupo de tratados, sempre contra os 1.251 controles: (a) cap. 29 (fármacos, 22 tratados) × cap. 30 (medicamentos, 22); (b) faixa de margem: 8% (4 tratados), 20% (29) e 25% (9); os 2 códigos de faixa ambígua ficam fora desse corte. A diferença entre subgrupos é testada com z = (τ̂₁ − τ̂₂) / √(EP₁² + EP₂²), que ignora a covariância criada pelos controles comuns. Os dois cortes foram fixados aqui antes de estimar, e nenhum outro será feito. A faixa vem junto com o tipo de produto (8% = medicamento com IFA importado, 20% = sintético nacional, 25% = biológico), então o corte (b) não separa o efeito do tamanho da margem do efeito do tipo de produto. Com 4 e 9 tratados, as faixas de 8% e 25% têm MDE grande, e um nulo nelas não é informativo.

### Tabelas e figuras
- **Tabela 1 (principal, item 3 do enunciado):** colunas SDID principal, TWFE (`feols`, efeito médio de 2012–2016) e placebo de 2010 (SDID, item 4). Linhas: τ̂, EP placebo, EP jackknife, IC de 95%, MDE e nº de NCMs tratados e de controle; na coluna do TWFE, o EP é o clusterizado por NCM.
- **Tabela 2 (robustez, Apêndice A):** uma tabela com todas as robustezes (i)–(vi), uma coluna por especificação e as mesmas linhas da Tabela 1.
- **Tabela 3 (heterogeneidade, Apêndice A):** uma tabela com os subgrupos dos cortes (a) e (b), com τ̂, EP placebo, IC de 95%, MDE, nº de tratados e o z da diferença.
- **Figura 1:** DAG (Estratégia de identificação). **Figura 2 (item 5 do enunciado):** trajetória tratado × sintético do SDID na especificação principal.
- **Apêndice:** o que não fizer sentido na Tabela 1 ou não couber nas 6 páginas vai para o apêndice e é só mencionado no texto: as Tabelas 2 e 3 (decisão de 06/12, para caber nas 6 páginas; a DAG ficou no corpo), a figura do event study TWFE (pré-coeficientes da falsificação) e a lista dos tratados com faixa de margem e situação na correspondência da NCM.
- **Padrão gráfico (o mesmo da Q4 no relatório):** PDF de 7 × 4,5 polegadas, sem título interno, em preto e branco (séries separadas por tipo de linha e tons de cinza), fonte serifada (Times, `base_family = "serif"`), eixos legíveis. No `.tex`, título em cima no `\caption`, e fonte e nota embaixo (ABNT).

## Limitações (honestas)
- **PDPs e outras políticas (principal):** as PDPs ficam fora do estimando, mas podem confundir a estimativa. A Portaria GM/MS nº 837, de 18/4/2012, só define as diretrizes e os critérios das PDPs; parcerias desse tipo já existiam antes (a própria portaria cita a RDC Anvisa nº 2/2011, sobre medicamentos produzidos mediante parcerias), então podem afetar tanto o pré-período 2007–2011 quanto o pós. Na mesma janela começa o PROCIS (Portaria GM/MS nº 506, de 21/3/2012). As PDPs atingem produtos parecidos com os do Anexo e podem estar em tratados e em controles. Se reduzem importações e se concentram nos tratados a partir de 2012, τ̂ exagera a redução causada pela inclusão no Anexo; se se concentram nos controles, τ̂ fica mais perto de zero. *A posteriori:* mapear cada PDP (produto e data de assinatura) para NCM, comparar a presença de PDP entre tratados e controles para saber a direção do viés e repetir a estimação sem os NCMs com PDP.
- **Primeira etapa fraca:** segundo a SPE/MF (relatório "Avaliação de Impacto das Margens de Preferência nas Compras Governamentais", 15/12/2015), nas compras federais de fármacos e medicamentos de jan/2012 a jul/2015 a margem foi aplicada em 85 de 2.337 lotes (3,6%). Além disso, ela vale só para compras federais. Um efeito nulo é plausível, daí o MDE. Não estimamos um LATE: a parcela de tratados que sai pela mudança da NCM é perda de amostra (muda a quem o τ̂ se aplica), não falta de adesão, e dividir o ITT por ela não dá o efeito do uso da margem. O denominador certo seria a taxa de uso da margem por NCM; o dado da SPE/MF é agregado (lotes, todos os fármacos e medicamentos) e não vale para isso. *A posteriori:* estimar a parcela das compras federais nas importações dos tratados.
- **Tratamento diluído:** um mesmo NCM pode juntar produtos do Anexo com outros que não estão nele (caso comum nos códigos residuais "outros"), o que atenua o efeito; a robustez (vi) tira os códigos residuais. Os exemplos entram no texto só depois de fechada a amostra final (ver Mudança da NCM em 2012).
- **Seleção:** os NCMs foram escolhidos por serem estratégicos para o SUS e terem capacidade nacional. A importação desses produtos poderia cair mesmo sem o decreto (produção local entrando, fim de patente, compras centralizadas do MS), o que exagera a redução estimada. O SDID casa a trajetória pré e não corrige isso; a robustez (ii) ajuda em parte. *A posteriori:* usar como controle os produtos da lista de estratégicos do SUS (Portaria GM/MS nº 978, de 16/5/2008, com o anexo alterado pela Portaria GM/MS nº 1.284, de 26/5/2010) que ficaram fora do Anexo I.
- **Antecipação e 2012:** a Lei 12.349, de 15/12/2010, já previa as margens, então 2011 (no pré) pode ter efeito antecipado. Além disso, 2012 entra como pós, mas o decreto só vale a partir de abril. Os dois casos puxam τ̂ para zero (atenuação). A robustez (v) tira 2011 e 2012 da estimação; o denominador do outcome continua com 2011, o que só muda a escala de cada NCM. *A posteriori:* usar dados mensais, com abril de 2012 como início.
- **Mudança da NCM em 2012:** a adaptação ao SH2012 (Res. Camex nº 94/2011) entrou em vigor no primeiro ano pós. O filtro do Rastreador NCM tira os códigos alterados, mas a amostra perde 15 dos 59 tratados, que respondiam por 68,9% do valor importado em 2012 pelos códigos do Anexo, e a tabela só cobre as revisões do SH, sem as mudanças feitas pela Camex entre uma revisão e outra. Três códigos do Anexo (2933.59.04, 2934.99.10 e 3002.90.90) não aparecem na tabela nem no Comex Stat de 2007 a 2016 e ficam fora da amostra; podem ser erro de digitação do Anexo (a toxina botulínica é 3002.90.92 no Grupo 5 e 3002.90.90 no Grupo 6). O Anexo usa o "Código TIPI", já na NCM de 2012. *A posteriori:* agregar os códigos alterados em grupos de correspondência (ou no SH6) em vez de tirá-los.
- **SUTVA:** o Grupo 1 (medicamento nacional com IFA importado) pode aumentar a importação de IFA no cap. 29. Se esses IFAs estão entre os controles, a estimativa principal, que inclui o cap. 29, exagera a redução; a robustez (iii), só com o cap. 30, tira esse canal. A robustez SH6 não cobre esse caso, porque IFA e medicamento não dividem SH6.
- **Câmbio:** a depreciação de 2012–2015 só viesa τ̂ se tratados e controles reagirem diferente ao câmbio. O pré inclui a volatilidade de 2008–2009, então a figura de ajuste mostra se os pesos reproduzem essa reação.
- **Inferência:** o placebo do `synthdid` supõe que tratados e controles têm erros parecidos, o que é discutível com tratados escolhidos. *A posteriori:* cluster por SH4 no `feols`.
- **O que fica para depois:** marcações de *A posteriori* (não coube no escopo do trabalho).

## Organização do artigo (`output/artigo/main.tex`)
Formato do relatório das Q1–Q4: `article` em 12 pt, Times (`newtxtext`), margens ABNT (3 cm sup./esq., 2 cm inf./dir.), títulos de seção em negrito e caixa-alta, citações `abntex2cite`, legendas em cima e fonte/nota embaixo, tabelas do `tinytable` lidas de `output/tabelas/` e figuras de `output/figuras/`. Espaçamento simples, por causa do limite de 6 páginas (sem referências e apêndice). O `.tex` só lê tabelas e figuras prontas.
Numeração das seções como no `main.tex` (texto completo em 06/12; corpo em 6 páginas):
- **Resumo** e palavras-chave.
- **1 Introdução** (item 1): motivação (lei de Thirlwall e sua versão multissetorial, só como motivação; CEIS e o Estado como comprador), avaliações das margens de preferência, pergunta, novidade e resultado principal. A revisão de literatura fica dentro da Introdução.
- **2 Contexto institucional e dados:** 2.1 o Decreto 7.713/2012 e o Anexo I (grupos, faixas, vigência); 2.2 Comex Stat, painel NCM × ano, correspondência 1:1 da NCM, cobertura dos tratados (31,1%), piso e outcome.
- **3 Estratégia empírica:** 3.1 Estratégia de identificação (item 2: fonte de variação, estimando, hipótese-chave e DAG, Figura 1); 3.2 Estimação e inferência (SDID, TWFE, EPs, MDE).
- **4 Resultados:** 4.1 efeito principal; 4.2 robustez (Tabela 2, apêndice); 4.3 heterogeneidade (Tabela 3, apêndice). A Tabela 1 e a Figura 2 são chamadas depois da 4.3, porque a Tabela 1 (fixa no lugar) não cabia no pé da página da 4.1.
- **5 Teste de falsificação** (item 4): placebo de 2010 (coluna da Tabela 1) e pré-coeficientes do event study (apêndice).
- **6 Resposta ao parecerista** (item 6): as três críticas mais graves da revisão adversarial de 04/12 sobre a estratégia de identificação, com o que mudou ou por que não mudou, em texto corrido. A revisão seguiu o protocolo de revisor do clo-author (Sant'Anna, 2026).
- **7 Conclusão**, com as limitações principais (PDPs, primeira etapa fraca, cobertura).
- **Referências** (ABNT) e **Apêndice A** (tabelas e figuras complementares).

## Seções em revisão (TRABALHE UMA DE CADA VEZ)
1. RESEARCH_BRIEF.md: revisado em 04/12 depois do /brutal-reviewer (rodada 1).
2. RESEARCH_BRIEF.md: revisado em 05/12 depois da extração e limpeza da base de 
dados.
3. RESEARCH_BRIEF.md: atualizado em 06/12 com o título definitivo e a organização final do artigo.
4. main.tex: texto completo em 06/12; segunda rodada do /brutal-reviewer no rascunho completo pendente.

## Seções FINAIS (não mexer)
- (nenhuma ainda)
