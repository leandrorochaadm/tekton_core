# Glossário

| Termo | No código | Definição |
|---|---|---|
| Reduzir movimento | `BuildContext.reduceMotion` | Opção do aparelho que pede para não animar; o widget mostra o estado final na hora para o movimento, inclusive com uma animação já em andamento quando a opção é ligada (exceção deliberada: `KenBurns` fica na escala 1,0, sem o zoom). Esperas e tempos que fazem parte da função ficam (ex.: a espera do `DelayedReveal`, os 1600 ms do `HoldToConfirm`), assim como a vibração; as exceções de cada widget estão nos requisitos dele. |
| Movimento do app | `AppMotion` | Tokens de duração e curva; personalidade padrão brincalhona (`AppMotion()`). |
| Vibração | `AppHaptic` | Resposta tátil do aparelho, com ponto único de chamada. |
| Toque com mola | `PressScale` | Encolhe levemente ao toque e volta com mola. |
| Entrada | `Reveal` | Aparece com fade e subida, uma vez por montagem; com `id`, uma vez por tela. |
| Revelar com espera | `DelayedReveal` | Só aparece depois de uma espera; some do caminho se o carregamento termina antes. |
| Estouro | `PopIn` | Cresce além do tamanho e assenta em escala 1. |
| Seção expansível | `ExpandReveal` | Abre e fecha com altura animada. |
| Revelar palavras | `WordReveal` | As palavras do texto entram uma depois da outra. |
| Zoom lento | `KenBurns` | Aproximação lenta e única sobre uma imagem. |
| Gatilho | `trigger` | Valor que dispara o efeito só quando muda, comparado por igualdade (`==`); não é um contador. Precisa ter igualdade por valor (número, texto, enum). |
| Toque inclinado | `TiltOnTouch` | Inclina o filho na direção do dedo enquanto ele toca. |
| Dica pulando | `NudgeHint` | Pulinhos que chamam atenção, em até 3 rodadas, até o primeiro toque. |
| Confirmar segurando | `HoldToConfirm` | Botão que só confirma depois de segurar por 1600 ms. |
| Tremor | `ShakeOnError` | Tremida horizontal quando o gatilho de erro muda. |
| Check de sucesso | `SuccessCheck` | Marca de concluído que se desenha uma vez. |
| Salto | `CelebratePop` | Salto de comemoração a cada novo valor do gatilho, com vibração; diferente do Estouro, que é a entrada única de um selo (`PopIn`). |
| Confete | `CelebrationBurst` | Chuva de confete em 4 rajadas, para conquistas. |
| Pulso | `LivePulse` | Ponto com um anel que cresce e some, sem parar. |
| Respiração | `Breathe` | Conteúdo que cresce e diminui por 3 ciclos e termina em repouso. |
| Barra de progresso | `AnimatedProgressBar` | Barra que anima do valor desenhado ao novo valor. |
| Anel de progresso | `AnimatedProgressRing` | Anel que anima do valor desenhado ao novo valor. |
| Contagem | `AnimatedCount` | Número que conta até o novo valor; o aviso de fim sai uma vez por contagem concluída. |
| Indicador de passos | `AppStepIndicator` | Pontos com o passo atual alongado. |
| Esqueleto | `Skeleton` | Blocos cinzas com brilho enquanto o conteúdo carrega. |
| Troca de estado | `StateSwitcher` | Troca entre estados (carregando, conteúdo, erro) com fade cruzado. |
| Troca de valor | `ValueSwitcher` | Valor novo entra deslizando e o antigo sai. |
| Troca de ícone | `IconSwap` | Ícone novo entra com escala e desfoque. |
| Troca de aba | `TabSwitcher` | Aba nova entra sobre a antiga; todas ficam montadas. |
| Transição de página | `appFadeThroughTransition` | Página antiga some e a nova aparece com fade e escala. |
| Tom | `AppTone` | Papel de cor (sucesso, perigo…) que define fundo e destaque de um widget. |
| Item do gráfico | `AppChartEntry` | Rótulo e valor de uma barra, ponto, fatia ou linha do ranking. |
| Destaque | `highlightIndex` / toque | O item pintado na cor de destaque; os outros ficam apagados (`AppOpacity.chartMuted`). |
| Balão | `ChartTooltip` | Caixa com rótulo e valor do item tocado, sempre dentro da área do gráfico. |
| Cores do gráfico | `AppChartTheme` | Extensão opcional do tema do app para ajustar destaque, grade e cores das fatias. |
