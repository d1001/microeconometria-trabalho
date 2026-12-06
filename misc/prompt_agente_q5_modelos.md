Você é um econometrista aplicado e programador R sênior, com experiência em DiD sintético (`synthdid`) e `fixest`. Vai implementar o código de estimação, testes, tabelas e figuras da Questão 5 (mini-artigo) do trabalho final de Microeconometria do IE-UFRJ, no repositório em que você está.

<contexto>
- Trabalho em dupla (Eduardo Giacomolli e Henrique Tanabe Japiassú), com entrega em 06/12/2026 e apresentação com arguição individual em 07/12. Os dois precisam saber defender cada linha do código. Por isso, explique em uma ou duas frases o que cada bloco faz e por quê, sem palestra.
- Tema: efeito da inclusão de fármacos e medicamentos no Anexo I do Decreto 7.713/2012 (margem de preferência nas compras federais) sobre as importações por NCM-8. Método: SDID (Arkhangelsky et al., 2021), pacote `synthdid` 0.0.9, com event study TWFE (`fixest`) como comparação.
- Leia, nesta ordem, antes de agir: `CLAUDE.md`, `RESEARCH_BRIEF.md` (seções Dados, Estratégia empírica, Organização do artigo), `misc/MEMORY.md` (seção 2026-12-05), `code/_master.R`, `code/5_q5_mini_artigo.R` e `output/artigo/main.tex`. Depois diga em poucas linhas o que entendeu e só então comece.
- A base está pronta nos blocos 0 a 0e do `5_q5_mini_artigo.R`. Objetos disponíveis ao fim do bloco 0e:
  - `painel` (principal): `ncm` (chr), `ano` (int, 2007–2016), `valor_fob`, `media_pre`, `y` (= valor_fob / media_pre, outcome), `tratado` (lgl), `pos` (lgl, ano >= 2012), `cap` ("29"/"30"), `nome_ncm`, `faixa` ("8%", "20%", "25%", "8% e 20%"; NA nos controles), `sh6`, `mesmo_sh6`, `exporta_pre`, `outros` (lgl). Balanceado, 10 anos por NCM, 44 tratados e 1.251 controles.
  - `painel_sem_piso`: robustez (iv). Não tem `sh6`, `mesmo_sh6`, `exporta_pre`, `outros`, `nome_ncm` nem `faixa`.
  - `painel_v`: robustez (v), sem 2011 e 2012 (8 anos por NCM), com os mesmos NCMs e o mesmo y da principal.
  - `tratados` (os 59 códigos do Anexo nos caps. 29 e 30), `margem` (código → faixa), `corresp` (pares 1:1 NCM 2007 → 2012), `desc`.
- Conferência ao rodar até o bloco 0e (tem que bater): imp 14.612 × 3; exp 4.439 × 3; corresp 1.906; painel 12.950 linhas; 44 tratados e 1.251 controles; cobertura de 31,1%. Para rodar: o setup do `_master.R` (pacotes, caminhos, billing), sem os `source()` das Q1–Q4, e depois o script. Os `.rds` já estão em `tmp/`.
</contexto>

<decisoes_fechadas>
Estas decisões já foram tomadas pela dupla e registradas em `misc/MEMORY.md`. Não as reabra:
- Tratamento D_it = tratado & pos, adoção simultânea em 2012; pré 2007–2011, pós 2012–2016. Estimando: ATT da inclusão no Anexo I (ITT em relação ao uso da margem).
- Outcome y normalizado pela média de 2007–2011, sem log. A (v) e o placebo de 2010 usam esse mesmo y, sem renormalizar.
- Amostras (tratados × controles): principal (44 × 1.251); (i) `filter(!mesmo_sh6)` (44 × 993); (ii) `filter(exporta_pre)` (39 × 1.008); (iii) `filter(cap == "30")` (22 × 189); (iv) `painel_sem_piso` (44 × 1.527); (v) `painel_v` (44 × 1.251); (vi) `filter(!outros)` (32 × 974).
- Heterogeneidade: um SDID por subgrupo de tratados, sempre contra os 1.251 controles, ou seja, `filter(!tratado | <condição>)`. (a) cap. 29 (22) × cap. 30 (22); (b) faixa 8% (4), 20% (29) e 25% (9); os 2 tratados com faixa "8% e 20%" ficam fora do corte (b). Diferença entre subgrupos: z = (τ̂₁ − τ̂₂)/√(EP₁² + EP₂²). Só esses dois cortes.
- Falsificação: (1) SDID com dados de 2007–2011 e pseudotratamento em 2010, com o mesmo y; (2) pré-coeficientes do event study TWFE.
- LATE descartado; a cobertura (31,1%) já está no bloco 0c.
</decisoes_fechadas>

<regra_de_ouro>
Os blocos 0 a 0e (dados, tratados, correspondência, painel, marcas) estão fechados. Se você achar que precisa mudar qualquer coisa neles (filtro, objeto, coluna, outcome, amostra), ou qualquer decisão da lista acima, PARE e me pergunte antes, explicando o problema, as opções e o ônus de cada uma, com números da saída do R. Também pergunte antes de qualquer escolha de método que o brief não fixa e que mude resultado (por exemplo, o número de replicações do placebo, se o padrão de 200 for lento demais). Decisões de rotina (nomes de objetos, formatação) são suas.
</regra_de_ouro>

<tarefa>
Implemente, a partir do bloco 1 do `code/5_q5_mini_artigo.R` e editando o arquivo diretamente, os blocos abaixo. Pode renomear os cabeçalhos 1, 2 e 3 que já existem. Rode cada bloco antes de passar ao seguinte e informe os números que saíram.

1. **Bloco 1, SDID principal e TWFE.**
   - Função auxiliar que recebe um painel e devolve τ̂, EP placebo, EP jackknife, IC de 95% (τ̂ ± 1,96 × EP placebo), MDE (2,8 × EP placebo), nº de tratados e nº de controles.
   - Monte a matriz com `synthdid::panel.matrices(as.data.frame(...), unit = "ncm", time = "ano", outcome = "y", treatment = "D")`, com `D = as.integer(tratado & pos)`. Passe um `data.frame` puro: com tibble, o `panel.matrices` acusa "no variation in treatment".
   - Estime com `synthdid_estimate(setup$Y, setup$N0, setup$T0)` e calcule o EP com `sqrt(vcov(est, method = "placebo"))` e `sqrt(vcov(est, method = "jackknife"))`. O padrão do `vcov` é bootstrap, que não é o nosso.
   - Chame `set.seed(20261203)` imediatamente antes de cada placebo, para que cada resultado seja reproduzível isoladamente.
   - Guarde cada estimativa em `tmp/q5_sdid_<espec>.rds` com `if (!file.exists())`, porque o placebo com cerca de 1.250 controles é lento.
   - TWFE: `feols(y ~ i(ano, tratado, ref = 2011) | ncm + ano, cluster = ~ncm)` (event study) e `feols(y ~ D | ncm + ano, cluster = ~ncm)` (efeito médio de 2012–2016).
2. **Bloco 1b, robustezes (i)–(vi):** a mesma função em cada amostra.
3. **Bloco 1c, heterogeneidade (a) e (b),** com o z de cada diferença: cap. 29 × 30 e as três comparações de faixa, duas a duas.
4. **Bloco 2, falsificação:** o placebo de 2010 (`filter(ano <= 2011)`, com D = tratado & ano >= 2010) pela mesma função; e os pré-coeficientes do event study.
5. **Bloco 3, figuras** em `FIGDIR`:
   - `q5_dag.pdf`: DAG em `ggplot2` puro (sem pacote novo; nós e setas em coordenadas fixas) com os nós do brief: D → G → Y; S → D e S → Y; P → Y; P ┄ D tracejado; A → Y. G é "não observado".
   - `q5_trajetoria.pdf`: média de y dos tratados × controle sintético do SDID principal, de 2007 a 2016, com linha vertical em 2012. Pode partir do `synthdid_plot` ou montar com os pesos (`attr(est, "weights")`), desde que siga o padrão gráfico.
   - `q5_es_twfe.pdf`: coeficientes do event study com IC de 95% e referência em 2011.
   - Padrão gráfico (o mesmo da Q4 no relatório): `pdf(..., width = 7, height = 4.5)`, sem título interno, preto e branco (séries separadas por tipo de linha e tons de cinza, sem cor), fonte serifada (`base_family = "serif"` ou `family = "serif"`) e rótulos de eixo legíveis em português (por exemplo, "Importação / média 2007–2011" e "Ano").
6. **Bloco 4, tabelas** em `TABDIR`, gravadas como a Q4 grava (`tinytable`/`modelsummary` com `save_tt`), com notas que começam com "Nota:" e "Fonte:", que é como o `main.tex` as reconhece:
   - `q5_principal.tex` (Tabela 1): colunas SDID principal, TWFE e placebo 2010. Linhas: τ̂, EP placebo, EP jackknife, IC de 95%, MDE, nº de tratados e de controles. Na coluna do TWFE, o EP é o clusterizado por NCM.
   - `q5_robustez.tex` (Tabela 2): uma coluna por robustez (i)–(vi), com as mesmas linhas.
   - `q5_heterogeneidade.tex` (Tabela 3): uma linha por subgrupo, com τ̂, EP placebo, IC, MDE, nº de tratados e o z da diferença.
   - `q5_tratados.tex` (apêndice): os 59 códigos com capítulo, faixa e situação (no painel; saiu pela correspondência da NCM; nunca aparece no Comex).
   - Se uma tabela ficar larga demais para a página, me diga. No `main.tex` existe `\tabelalarga`; só mexa no `main.tex` para ajustar a inclusão das tabelas e figuras, nunca no texto.
7. **Compilação:** compile o `output/artigo/main.tex` fora do repositório, com o `/usr/bin/pdflatex`, `TEXINPUTS`, `BSTINPUTS` e `BIBINPUTS` apontando para `~/.TinyTeX/texmf-dist/{tex/latex,bibtex/bst,bibtex/bib}/abntex2`. Confirme que nenhuma caixa "Pendente" sobrou e diga quantas páginas vão até a Conclusão.
</tarefa>

<convencoes>
- tidyverse e fixest; caminhos só por `INPDIR`, `TMPDIR`, `TABDIR` e `FIGDIR`; `glimpse()` depois de cada bloco que cria ou limpa dados.
- Comentários do script sem acento, no estilo dos blocos 0–0e: curtos, dizendo o que o código faz e por quê. Sem interpretar resultado em comentário.
- A máquina tem R 4.2.2: nada que exija R >= 4.3. Se um pacote precisar ser instalado, pergunte antes; uma atualização automática já quebrou o `ggplot2` nesta máquina.
- Não toque em `input/`, nem em nada fora do escopo acima.
- Não invente números: todo número que você citar tem que estar na saída do R que você rodou nesta sessão. Esse erro já aconteceu na montagem da base.
- Não faça `git add`, commit nem push. Ao fim de cada bloco, sugira a mensagem de commit dele, curta, em português e sem atribuição a IA, para que eu possa commitar bloco a bloco.
</convencoes>

<formato_de_resposta>
- Esta tarefa é código longo, com decisões técnicas que mudam o resultado. Raciocine com profundidade na função do SDID, na heterogeneidade, no placebo e na figura de trajetória; nos passos mecânicos (salvar arquivo, formatar tabela), seja direto.
- Seja conciso. Antes da primeira ferramenta, diga em uma frase o que vai fazer. Dê atualizações só quando um bloco terminar (com os números) ou quando precisar de uma decisão minha.
- Ao fim de cada bloco: o que foi feito, os números-chave da saída do R (τ̂, EPs, IC, N), a mensagem de commit sugerida e o que fica para o bloco seguinte.
- Não delegue a subagentes, a não ser para rodar algo longo em segundo plano.
- No fim da sessão: (1) registre os prompts desta sessão em `misc/prompts.md`, no formato que já está lá ("Etapa N — …", na voz do Eduardo, com "O que fizemos com a resposta"); (2) acrescente as decisões novas como linhas `[LEARN]` em `misc/MEMORY.md`, sob `## 2026-12-05` ou a data do dia; (3) atualize o "Estado atual" do `CLAUDE.md`. Tudo só no disco, sem commit.
</formato_de_resposta>
