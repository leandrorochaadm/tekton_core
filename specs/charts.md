# Gráficos

Origem: pedido do dono, 2026-12, versão 0.21.0. Desenho próprio com `CustomPainter` (sem `fl_chart`); ideias
de eixo, toque e balão tiradas do código do `fl_chart` 1.3.2.

Widgets: `AppBarChart` (barras verticais), `AppLineChart` (tendência), `AppDonutChart` (parte do todo) e
`AppRankingBars` (ranking horizontal). Todos recebem `List<AppChartEntry>` (rótulo + valor).

## REQ-1150 Cor, fonte e tamanho só do tema

Fonte: pedido do dono (white label); `CLAUDE.md` do projeto, "White label — nada fixo".

O sistema deve desenhar todo gráfico só com o tema do app onde ele roda (`Theme.of(context)`): cores do
`ColorScheme`, estilos do `TextTheme`, movimento do `AppMotion` e tokens de `tokens.dart`, sem cor, fonte ou
tamanho fixos e sem depender do `AppTheme` do pacote.

Onde o app definir `AppChartTheme` nas extensões do tema, o sistema deve usar as cores dele (destaque,
opacidade do apagado, grade e cores das fatias); o que ficar sem valor vem do `ColorScheme`.

Cenários:
- app com `ThemeData` próprio (sem `AppTheme` nem `AppMotion`): o gráfico desenha com o `primary` dele e o
  movimento padrão do pacote
- app com `AppChartTheme(series: [a, b])`: a 1ª fatia em `a`, a 2ª em `b`, a 3ª em `a`
- mesmo gráfico com a paleta `financialSober` e com outra paleta: a cor de destaque é o `primary` de cada uma
- tema escuro: rótulos em `onSurfaceVariant` do escuro, grade em `outlineVariant` do escuro

## REQ-1151 Formato do valor pelo app

Fonte: pedido do dono, pergunta "Formato".

Onde o app informar `valueFormat`, o sistema deve usar essa função em todo valor mostrado (eixo, balão, centro
da rosca, linha do ranking e resumo para leitor de tela).

Enquanto o app não informar `valueFormat`, o sistema deve mostrar o número no padrão brasileiro (vírgula
decimal, ponto de milhar).

Cenários:
- valor 1234,5 sem formato: "1.234,5"
- valor 4990 com `valueFormat: (v) => formatPrice(v.round())`: "R$ 49,90"

## REQ-1152 Entrada animada por padrão

Fonte: pedido do dono (delight brincalhão); `CLAUDE.md` do projeto, "Delight em todo widget".

Quando o gráfico for exibido pela primeira vez, o sistema deve animar a entrada: barras crescem do zero em
cascata com a curva de mola do `AppMotion` (`pressRelease`), a linha se desenha da esquerda para a direita, os
arcos da rosca giram até o lugar e as barras do ranking enchem em cascata.

Quando os valores mudarem, o sistema deve animar do valor desenhado até o novo, sem salto.

Cenários:
- gráfico de barras montado: 100 ms depois há animação em andamento; ao fim, cada barra na altura do valor
- valores trocados de [2, 4] para [6, 1]: a barra 0 passa por valores entre 2 e 6

## REQ-1153 Reduzir movimento

Fonte: glossário, "Reduzir movimento".

Enquanto reduzir movimento estiver ligado, o sistema deve desenhar o gráfico no estado final na hora, sem
entrada, sem pulso e sem animação de seleção.

Enquanto reduzir movimento estiver ligado, o sistema deve manter a vibração do toque.

Quando reduzir movimento for ligado no meio de uma animação (entrada, contagem do centro da rosca e do ranking,
cascata da legenda e das linhas, pulo do balão), o sistema deve mostrar na hora o estado final.

Cenários:
- reduzir movimento ligado, gráfico montado: 0 animações em andamento depois de um quadro

## REQ-1154 Tocar e arrastar mostra o valor

Fonte: pedido do dono, pergunta "Toque".

Quando a pessoa tocar num item (barra, ponto, fatia), o sistema deve destacá-lo com um pulo, mostrar um balão
com o rótulo e o valor formatado e vibrar com `AppHaptic.selection`.

Enquanto a pessoa arrastar o dedo sobre o gráfico de barras ou de linha, o sistema deve mover o destaque para o
item sob o dedo, vibrando uma vez a cada item novo.

Quando a pessoa tocar de novo no item destacado ou fora dos itens, o sistema deve tirar o destaque e o balão.

Onde o app informar `onSelected`, o sistema deve avisar o índice destacado (ou `null` sem destaque).

O sistema deve mostrar o balão acima do item tocado. Onde não houver espaço acima, o sistema deve mostrá-lo ao
lado do item (à direita; sem espaço à direita, à esquerda), na altura do topo do item, sem cobri-lo; só quando não
couber em nenhum dos lados, embaixo.

O sistema deve manter o balão inteiro dentro da área do gráfico.

Cenários:
- toque na 3ª barra: balão "mar · 1.200", 1 vibração, `onSelected(2)`
- arrastar da 1ª à 4ª barra: 4 vibrações, destaque final na 4ª
- toque de novo na 3ª barra: balão some, `onSelected(null)`
- toque na primeira barra, rente à borda esquerda: o balão começa em x ≥ 0
- toque na barra mais alta: o balão fica ao lado dela, sem cobrir o topo da barra

## REQ-1155 Um destaque por gráfico

Fonte: `data-viz.md` §3 da skill `flutter-ui-design`.

Enquanto houver item destacado (tocado ou `highlightIndex`), o sistema deve pintar esse item no `primary` e os
demais no `primary` com a opacidade `AppOpacity.chartMuted` (0,45).

Enquanto não houver item destacado, o sistema deve pintar todos os itens de barra e linha no `primary`.

## REQ-1156 Lista vazia

Fonte: `CLAUDE.md` do projeto (vazio animado).

Se a lista de itens estiver vazia ou todos os valores forem zero, então o sistema deve mostrar o texto
`AppChartTexts.empty` ("Sem dados para mostrar") com um ícone que respira (`Breathe`), na mesma altura do
gráfico.

## REQ-1157 Leitor de tela

Fonte: `data-viz.md` §7.

O sistema deve anunciar o gráfico como um só elemento, com o título (`semanticLabel`), a quantidade de itens e o
maior valor com o rótulo dele.

Cenários:
- barras "Gasto por mês", 3 itens, maior agosto 4120: "Gasto por mês. 3 itens. Maior valor: ago, 4.120"

## REQ-1158 Eixo com valores redondos

Fonte: código do `fl_chart` (`Utils.getEfficientInterval`).

O sistema deve começar o eixo dos gráficos de barra e linha no zero (ou abaixo, quando houver valor negativo) e
espaçar as linhas da grade em 1, 2 ou 5 vezes uma potência de 10, com no mínimo `AppSizes.chartTickSpacing` de
altura entre elas.

Onde o app passar `startAtZero: false` ao `AppLineChart`, o sistema deve fazer o eixo ir só do menor ao maior
valor (arredondados para fora em passos redondos) e, se o eixo resultante não incluir o zero, mostrar embaixo do
gráfico `AppChartTexts.axisNotFromZero` ("O eixo não começa no zero."), também lido pelo leitor de tela.

Cenários:
- maior valor 87, altura 200: linhas em 0, 20, 40, 60, 80, 100
- linha de pesos de 79,8 a 82,5 com `startAtZero: false`: eixo começa acima de 0 e até 79,8, com o aviso
- linha de -2 a 3 com `startAtZero: false`: sem aviso (o zero está no eixo)
- linha de 0,5 a 10 com `startAtZero: false`: o arredondamento leva o eixo ao zero, sem aviso
- valores trocados de ~80 para ~10 com `startAtZero: false`: durante a transição, linha e área não passam da área
  do gráfico
- maior valor 0,7: linhas em 0; 0,2; 0,4; 0,6; 0,8

## REQ-1159 Rótulos do eixo X sem sobreposição

Fonte: `data-viz.md` §4 e §7 (fonte grande).

Se os rótulos do eixo X não couberem lado a lado, então o sistema deve mostrar só um a cada N, em intervalos
iguais contados a partir do último, sem cortar nem sobrepor (medindo onde cada rótulo é desenhado, inclusive os
das pontas, empurrados para dentro), também com fonte em 200%. Se o intervalo ainda causar sobreposição, o
sistema deve aumentar N.

O sistema deve mostrar sempre o último rótulo (o período atual); o primeiro só aparece quando cai no intervalo. Se
só couber um, o último.

Cenários:
- 30 itens "dia N" com fonte em 200%: último visível, intervalo constante, nenhum par de rótulos encostado
- 12 meses de nov a out num gráfico estreito: rótulos em intervalo constante terminando em out
- 2 itens com rótulos mais largos que a metade do gráfico: só o último

## REQ-1160 Rosca: centro e fatias

Fonte: pedido do dono; `data-viz.md` §2.

O sistema deve mostrar no centro da rosca o total (rótulo `AppChartTexts.total`) e, com fatia destacada, o valor
e o rótulo dela, contando até o número com `AnimatedCount`.

Quando uma fatia for destacada, o sistema deve afastá-la do centro com mola.

Onde o app deixar `showLegend` ligado (padrão), o sistema deve mostrar embaixo da rosca a legenda como lista em
colunas (cor, rótulo, valor e porcentagem, os dois últimos alinhados à direita), com cada linha tocável e de altura
mínima de toque; tocar numa linha deve destacar a fatia dela.

Enquanto uma fatia estiver destacada, o sistema deve mostrar o rótulo dela na legenda em peso mais forte e as
demais linhas esmaecidas.

Enquanto a fonte do aparelho for grande, o sistema deve passar valor e porcentagem para baixo do rótulo.

Se a pessoa deslizar o dedo na vertical sobre a rosca, então o sistema deve deixar a tela rolar.

O sistema deve colorir as fatias, pela ordem, com `primary`, `secondary`, `tertiary`, `onSurfaceVariant` e
`outlineVariant`, repetindo depois da quinta.

## REQ-1161 Ranking

Fonte: pedido do dono; `data-viz.md` §2.

O sistema deve mostrar cada item do `AppRankingBars` numa linha com o rótulo, o valor formatado e uma barra fina
proporcional ao maior valor, na ordem do maior para o menor (ou na ordem do app com `sort: false`).

Onde o app informar `maxItems` e houver mais itens que isso, o sistema deve mostrar os `maxItems - 1` maiores e
somar o resto numa última linha com o rótulo `othersLabel` ("Outros"), com a barra em cor neutra do tema
(`onSurfaceVariant` com `AppOpacity.chartMuted`), haja ou não item destacado.

Onde o app informar `highlightIndex`, o sistema deve pintar a barra dessa linha no destaque e as outras apagadas
(REQ-1155).

Onde o app informar `onTap`, o sistema deve tornar cada linha tocável, com `PressScale` e `AppHaptic.tap`, e
avisar o item tocado.

Cenários:
- valores [3, 9, 5] com `sort` padrão: linhas 9, 5, 3
- 6 itens com `maxItems: 4`: 3 maiores + "Outros" com a soma dos 3 menores
