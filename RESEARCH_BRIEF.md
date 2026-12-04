# Research Brief: Compras públicas como política industrial: a margem de preferência para medicamentos (Decreto 7.713/2012) e as importações brasileiras **[TÍTULO PROVISÓRIO]**

## Pergunta de pesquisa
A inclusão de fármacos e medicamentos no Anexo I do Decreto nº 7.713, de 3/4/2012, que deu margem de preferência a produtos nacionais nas compras federais, reduziu as importações desses produtos? O efeito muda com a faixa de margem (8%, 20% ou 20% + 5%)?

## Novidade
- Na busca de 04/12/2026 não encontramos estudo que use dados de comércio exterior no nível do produto (NCM) com DiD ou controle sintético para essa política. A contribuição é olhar o resultado final pretendido (substituição de importações) a partir da inclusão no Anexo I, sem analisar o efeito efetivo das compras terem utilizado efetivamente essas margens (analisando isso, a nossa analise obteria o ITT). 

## Dados
- **Outcome:** log importações (valor FOB em US$ e kg) por NCM de 8 dígitos, do Comex Stat (MDIC). Log exportações e e log saldos entram como outcomes secundários.
- **Acesso aos dados:** Base dos Dados via BigQuery (pacote `basedosdados`/`bigrquery`, com o mesmo `BQ_BILLING_ID` das Q2–Q4), conjunto `br_me_comex_stat`. 
- **Frequência e janela:** anual, de 2007 a 2016 (fim da vigência do decreto). Não testamos o pós-tratamento nem a continuidade depois do fim da vigência. 
- **Tratados:** NCMs do Anexo I do Decreto 7.713 nos caps. 29 e 30. O Anexo I tem 66 NCMs únicos: 31 no cap. 30, 28 no cap. 29 e o restante nos caps. 28, 35, 39 e 96, que ficam fora da análise principal.
- **Controles:** NCMs dos caps. 29 e 30 que não estão no Anexo I. Os capítulos 29 (IFA) e 30 (medicamentos) são analisados separadamente.
- **Robustez dos controles:** uma versão que retira do grupo de controle os NCMs que dividem o mesmo SH6 (6 primeiros dígitos) com algum NCM tratado. São os candidatos mais fortes a substituição e transbordamento (SUTVA).

## Estratégia empírica
- **Método:** DiD sintético (SDID; Arkhangelsky et al., 2021, AER) como estimador principal, com o pacote `synthdid`. O DiD com event study (TWFE em `fixest::feols`) serve de comparação, e o gráfico de tendências pré vem dele.
- **Fonte de variação:** inclusão do NCM no Anexo I do decreto (abril de 2012, adoção simultânea para todos os tratados).
- **Especificação principal:** um braço único (NCMs do Anexo I contra os não listados), rodado separadamente no cap. 30 e no cap. 29.
- **Heterogeneidade** por faixa de margem: 8% (Grupo 1), 20% (Grupos 2 e 3) e 20% + 5% (Grupos 5 e 6). Os NCMs com faixas conflitantes (que aparecem em 8% e em 20%) ficam fora dessa parte.
- **Hipótese-chave:** depois dos pesos de unidade e de tempo do SDID, a trajetória dos controles reproduz o contrafactual dos tratados (tendências paralelas ponderadas). Também se supõe que não há antecipação e que o tratamento não afeta os controles (SUTVA). O SDID ajusta as diferenças de nível e de tendência anteriores a 2012. 
- **Estimando:** ATT da inclusão no Anexo I do Decreto 7.713 sobre as importações dos NCMs listados. 
- **Erros-padrão:** inferência por placebo no `synthdid`; no `feols`, cluster por NCM.
- **Testes múltiplos:** o outcome principal (importações) e a especificação principal (braço único) ficam fixados antes da estimação. Os resultados por faixa e por capítulo recebem correção dos p-valores (Holm).
- **Teste de falsificação:** coeficientes pré-2012 no event study; data placebo (por exemplo, 2009) só com dados pré-tratamento. 
- **Figura:** event study, trajetórias tratado × sintético do SDID.

## Limitações (honestas)
- **PDPs (principal):** começam no mesmo mês e atingem produtos parecidos. O efeito estimado inclui o efeito delas nos produtos sobrepostos. Além disso, medicamentos com PDP que não estão no decreto ficam entre os controles (se as PDPs reduzem importações, isso empurra a estimativa para zero). Separar margem e PDP exige mapear cada PDP para NCM (IFA e medicamento, com o ano de aprovação), o que fica como extensão futura. Formulação para o texto: *"Estimamos o efeito do pacote de política industrial associado ao Decreto 7.713/2012 sobre as importações dos produtos listados. Como as Parcerias para o Desenvolvimento Produtivo (PDPs) foram regulamentadas no mesmo mês (Portaria GM/MS nº 837, de 18/4/2012) e cobrem produtos em boa parte coincidentes, não identificamos separadamente a parcela do efeito atribuível à margem de preferência."*
- **Primeira etapa fraca:** a literatura traz informações que margem em poucos lotes. Um efeito nulo é plausível, então é preciso reportar o efeito mínimo detectável ou o intervalo de confiança.
- **Tratamento diluído:** códigos residuais incluem medicamentos não beneficiados, o que atenua o efeito.
- **Seleção:** os produtos foram escolhidos por estudos prévios (estratégicos para o SUS e com capacidade nacional), não ao acaso, por isso o SDiD é usado.
- **SUTVA:** o Grupo 1 (medicamento nacional com IFA importado) pode aumentar a importação de IFA no cap. 29, onde estão os controles.
- **Choques comuns:** a depreciação cambial de 2012–2015 pode afetar tratados e controles de forma diferente; a Lei 12.349/2010 já anunciava as margens (antecipação).
- **Forma funcional:** MQO em log descarta zeros e pode ser viesado. A análise principal é log(1 + x).
- **Revisões NCM**: a janela atravessa uma revisão da NCM: a adaptação ao SH2012, em vigor desde 1/1/2012 (Resolução Camex nº 94, de 8/12/2011). Os NCMs que mudaram de código nessa revisão são excluídos do painel. 

## Seções em revisão (TRABALHE UMA DE CADA VEZ)
1. RESEARCH_BRIEF.md: rascunho de 04/12; falta fechar os itens [DECIDIR]

## Seções FINAIS (não mexer)
- (nenhuma ainda)
