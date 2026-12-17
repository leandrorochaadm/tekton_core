# Movimento: trocas de conteúdo

Origem: código-reverse, v2026-12-17, hash 9c1feba

## REQ-1100 Troca de estado com fade cruzado e atraso [rascunho]

Fonte: código, `lib/src/motion/state_switcher.dart:49`; teste `test/motion/state_switcher_test.dart:25`; crítica 2026-12-17, S2, S3, S4, S7, S8, S12, em motion_switchers.notes.txt.

Quando o valor de `state` do `StateSwitcher` mudar (comparado por `==`), o sistema deve tirar o estado antigo com fade de 1 para 0 e mostrar o novo com fade de 0 para 1 e escala de 0,98 para 1.

O sistema deve manter o estado novo invisível (opacidade 0) até o progresso 0,35 da animação de entrada.

[PENDENTE: o intervalo de 0,35 e a escala inicial de 0,98 são a regra ou um acidente do código?]

O sistema deve permitir que o estado antigo e o novo fiquem visíveis ao mesmo tempo entre 87,5 ms (0,35 da entrada) e 150 ms (fim da saída do antigo).

O sistema deve tirar o estado antigo da árvore aos 150 ms (duração `exit`) e concluir o estado novo aos 250 ms (duração `medium`).

Quando o `StateSwitcher` for montado, o sistema deve mostrar o primeiro estado direto, com opacidade 1, sem animação.

Enquanto um estado estiver saindo, o sistema não deve entregar toque a ele nem expô-lo ao leitor de tela.

Enquanto a troca de estado durar, o sistema deve dar à área do `StateSwitcher` o tamanho do maior entre o estado antigo e o novo, e ao fim da troca o tamanho do estado novo (pode haver um pulo no fim).

Se o `state` for igual ao anterior mas o filho for diferente, então o sistema deve mostrar o conteúdo novo na hora, no lugar, sem animação: o filho atual mostra sempre o conteúdo mais recente, e o filho que sai fica congelado como estava.

Se o `StateSwitcher` sair da tela no meio de uma troca, então o sistema deve descartar na hora o filho que entra e o filho que sai, sem concluir a animação e sem lançar exceção.

Cenários:
- estado muda de `loading` para `content`, 40 ms depois do início: "Seus pedidos" com opacidade 0, 2 textos na árvore (o antigo e o novo)
- estado muda de `loading` para `content`, 40 ms depois do início: "Carregando" com opacidade menor que 1
- estado muda de `loading` para `content`, 40 ms depois do início: escala de "Seus pedidos" em 0,98 ou mais e menos de 1
- estado muda de `loading` para `content`, animação concluída: 1 texto na árvore, "Seus pedidos" com opacidade 1
- progresso 0,34 (logo abaixo de 0,35): opacidade do estado novo 0
- progresso 0,35 (no limite): opacidade do estado novo 0
- progresso 0,36 (logo acima de 0,35): opacidade do estado novo maior que 0
- montado em `loading`: "Carregando" com opacidade 1, 0 animações em andamento
- estado muda de `loading` para `content`, 100 ms depois: botão "Tentar de novo" do estado antigo tocado = 0 chamadas de `onPressed`
- estado muda de `loading` para `content`, 100 ms depois: estado antigo fora da semântica
- "Carregando" de 40 px de altura e conteúdo de 400 px, 100 ms depois do início: área com 400 px de altura
- mesma troca, animação concluída: área com 400 px de altura (estado novo); de volta para "Carregando", ao fim: 40 px
- "Seus pedidos (3)" para "Seus pedidos (4)" com o mesmo `state`: texto novo na hora, 0 animações em andamento, 1 texto na árvore
- estado removido da tela 100 ms depois do início da troca: 0 elementos do `StateSwitcher` na árvore e 0 exceções

## REQ-1101 Duração da troca de estado [rascunho]

Fonte: código, `lib/src/motion/state_switcher.dart:47`; teste `test/motion/state_switcher_test.dart:25`; crítica 2026-12-17, S2, em motion_switchers.notes.txt.

O sistema deve animar a entrada do estado novo pela duração `medium` do `AppMotion` e a saída do estado antigo pela duração `exit`.

[PENDENTE: as durações `medium` (250 ms) e `exit` (150 ms) são a regra para este widget?]

O sistema deve tirar o estado antigo da árvore aos 150 ms, antes de o estado novo concluir aos 250 ms.

Cenários:
- `AppMotion()` padrão, estado muda: entrada dura 250 ms
- `AppMotion()` padrão, estado muda: saída dura 150 ms
- animação a 149 ms (logo abaixo de 150 ms): estado antigo ainda na árvore, 2 textos
- animação a 150 ms (no limite da saída): estado antigo fora da árvore, 1 texto
- animação a 151 ms (logo acima de 150 ms): estado antigo fora da árvore, 1 texto
- animação a 249 ms (logo abaixo de 250 ms): estado novo ainda em transição, 1 texto na árvore (o antigo já saiu aos 150 ms)
- animação a 250 ms (no limite): estado novo concluído, 1 texto na árvore
- animação a 251 ms (logo acima de 250 ms): estado novo concluído, 1 texto na árvore

## REQ-1102 Mesmo estado não anima [rascunho]

Fonte: código, `lib/src/motion/state_switcher.dart:49`; teste `test/motion/state_switcher_test.dart:52`; crítica 2026-12-17, S11, em motion_switchers.notes.txt.

Se o `state` recebido for igual (`==`) ao anterior, então o sistema não deve iniciar animação.

O `state` precisa ter igualdade por valor (enum ou classe com `==` e `hashCode`). Se o `state` for um objeto sem igualdade por valor recriado a cada reconstrução, então o sistema deve tratá-lo como diferente e disparar a troca a cada reconstrução (comportamento atual, só registrado).

Cenários:
- `state` `loading` reenviado com o mesmo valor: 0 animações em andamento
- `state` muda de `loading` para `content`: 1 animação em andamento
- `state` `content` reenviado após a troca ter terminado: 0 animações em andamento
- `state` é `Object()` novo a cada reconstrução, 2 reconstruções: 2 animações iniciadas (1 por reconstrução)
- `state` é enum com valor `loading` reenviado em 2 reconstruções: 0 animações iniciadas

## REQ-1103 Troca de estado sob reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/state_switcher.dart:47`; teste `test/motion/state_switcher_test.dart:60`; crítica 2026-12-17, S1, em motion_switchers.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema deve trocar o estado na hora, com duração de 0 ms na entrada e na saída.

O sistema deve ler reduzir movimento a cada reconstrução, e não só na inserção.

Quando reduzir movimento for ligado no meio de uma troca de estado, o sistema deve levar na hora ao estado final: a troca em curso termina na hora e só o estado novo fica na árvore.

Cenários:
- reduzir movimento ligado, estado muda de `loading` para `content`, depois de 1 quadro: 0 animações em andamento
- reduzir movimento ligado, estado muda de `loading` para `content`, depois de 1 quadro: 1 texto na árvore ("Seus pedidos"), 0 textos "Carregando"
- reduzir movimento desligado, mesma troca, depois de 1 quadro: 2 textos na árvore
- troca de `loading` para `content` em curso, reduzir movimento ligado aos 125 ms: 1 texto na árvore ("Seus pedidos"), 0 animações em andamento

## REQ-1110 Troca de valor deslizando na direção [rascunho]

Fonte: código, `lib/src/motion/value_switcher.dart:70`; teste `test/motion/value_switcher_test.dart:15`; crítica 2026-12-17, S3, S4, S6, S7, S8, S10, S12, em motion_switchers.notes.txt.

Quando o `valueKey` do `ValueSwitcher` mudar, o sistema deve mostrar o valor novo entrando com fade de 0 para 1 e deslocamento da direção oposta à de `direction` até a posição de repouso.

Quando o `valueKey` do `ValueSwitcher` mudar, o sistema deve tirar o valor antigo com fade de 1 para 0 e deslocamento na direção de `direction`.

O sistema deve deslocar o valor em 0,4 do tamanho do filho (fração, não pixels).

[PENDENTE: o deslocamento de 0,4 do tamanho do filho é a regra, e o comentário do código ("a few pixels") está errado?]

Quando uma nova troca começar no meio de outra (estado, valor ou ícone), o sistema deve manter no máximo 2 filhos visíveis: o que estava entrando vira o antigo (a partir da opacidade em que estava) e o que estava saindo some na hora.

Quando o `ValueSwitcher` for montado, o sistema deve mostrar o primeiro valor direto, com opacidade 1, sem animação.

Enquanto um valor estiver saindo, o sistema não deve entregar toque a ele nem expô-lo ao leitor de tela.

Enquanto a troca de valor durar, o sistema deve dar à área do `ValueSwitcher` o tamanho do maior entre o valor antigo e o novo, e ao fim da troca o tamanho do valor novo (pode haver um pulo no fim).

Se o `valueKey` for igual ao anterior mas o filho for diferente, então o sistema deve mostrar o conteúdo novo na hora, no lugar, sem animação: o filho atual mostra sempre o conteúdo mais recente, e o filho que sai fica congelado como estava.

Se o `ValueSwitcher` sair da tela no meio de uma troca, então o sistema deve descartar na hora o filho que entra e o filho que sai, sem concluir a animação e sem lançar exceção.

Cenários:
- `direction` `up`, `valueKey` muda de "Pendente" para "Pago", 40 ms depois: "Pago" com deslocamento vertical maior que 0 px (abaixo do repouso), "Pendente" com deslocamento menor que 0 px
- `direction` `up`, mesma troca, animação concluída: 1 texto na árvore, "Pago" na posição de repouso (diferença menor que 0,01 px)
- `direction` `down`, valor muda de "10" para "9", 40 ms depois: "9" com deslocamento vertical menor que 0 px (acima do repouso)
- `direction` `left`, filho de 100 px de largura, valor muda de "A" para "B", no início: "B" com deslocamento horizontal de +40 px (vem da direita) e "A" saindo com deslocamento de -40 px (para a esquerda)
- `direction` `down`, filho de 100 px de altura, valor muda de "10" para "9", no início: "9" com deslocamento vertical de -40 px (vem de cima) e "10" saindo com deslocamento de +40 px
- filho de 100 px de altura, `direction` `up`: deslocamento inicial de 40 px
- filho de 40 px de altura, `direction` `up`: deslocamento inicial de 16 px
- valor muda de 0 para 1 e, aos 100 ms, para 2: 2 valores visíveis ("1" saindo a partir da opacidade em que estava, "2" entrando), "0" fora da árvore
- montado com "Pendente": opacidade 1, 0 animações em andamento
- valor muda de "Pendente" para "Pago", aos 100 ms: toque no valor antigo = 0 chamadas, valor antigo fora da semântica
- valor muda de "9" para "10", aos 100 ms: área com a largura de "10" (o maior dos dois); ao fim, a largura de "10"; na volta de "10" para "9", ao fim, a largura de "9"
- `valueKey` igual e texto de "Total (3)" para "Total (4)": texto novo na hora, 0 animações em andamento
- valor removido da tela aos 100 ms da troca: 0 elementos e 0 exceções

## REQ-1111 Chave do valor no ValueSwitcher [rascunho]

Fonte: código, `lib/src/motion/value_switcher.dart:66`; teste `test/motion/value_switcher_test.dart:55`; crítica 2026-12-17, S9, em motion_switchers.notes.txt.

Se `valueKey` for nulo, então o sistema deve usar a `key` do próprio filho para decidir se houve troca.

Se `valueKey` estiver preenchido, então o sistema deve usar só ele para decidir a troca e ignorar a chave do filho.

Cenários:
- `valueKey` nulo, filho "Um" com chave 1 troca para "Dois" com chave 2, 40 ms depois: 2 textos na árvore
- `valueKey` nulo, mesma troca, animação concluída: 1 texto na árvore, 0 textos "Um"
- `valueKey` nulo e filhos sem chave, "A" troca para "B": 0 animações em andamento
- `valueKey` igual (7 para 7) e chave do filho diferente (1 para 2): 0 animações em andamento
- `valueKey` diferente (7 para 8) e chave do filho igual (1 para 1): 1 animação em andamento

[PENDENTE: o último cenário (filho sem chave e sem `valueKey` não anima) é a regra ou deve haver aviso ao desenvolvedor?]

## REQ-1112 Duração e curvas da troca de valor [rascunho]

Fonte: código, `lib/src/motion/value_switcher.dart:78`; teste `test/motion/value_switcher_test.dart:15`; crítica 2026-12-17, S2, em motion_switchers.notes.txt.

O sistema deve animar a entrada do valor novo pela duração `medium` do `AppMotion`, com a curva `emphasized`, e a saída do valor antigo pela duração `exit`, com a curva `exitCurve`.

O sistema deve tirar o valor antigo da árvore aos 150 ms (duração `exit`) e concluir o valor novo aos 250 ms (duração `medium`).

[PENDENTE: as durações `medium` (250 ms) e `exit` (150 ms) e as curvas são a regra para este widget?]

Cenários:
- `AppMotion()` padrão, `valueKey` muda: entrada dura 250 ms
- `AppMotion()` padrão, `valueKey` muda: saída dura 150 ms
- animação a 149 ms (logo abaixo de 150 ms): valor antigo ainda na árvore, 2 textos
- animação a 150 ms (no limite da saída): valor antigo fora da árvore, 1 texto
- animação a 151 ms (logo acima de 150 ms): valor antigo fora da árvore, 1 texto
- animação a 249 ms (logo abaixo de 250 ms): valor novo ainda em transição, 1 texto na árvore
- animação a 250 ms (no limite): valor novo concluído, 1 texto na árvore
- animação a 251 ms (logo acima de 250 ms): valor novo concluído, 1 texto na árvore

## REQ-1113 Troca de valor sob reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/value_switcher.dart:78`; teste `test/motion/value_switcher_test.dart:73`; crítica 2026-12-17, S1, em motion_switchers.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema deve trocar o valor na hora, com duração de 0 ms.

O sistema deve ler reduzir movimento a cada reconstrução, e não só na inserção.

Quando reduzir movimento for ligado no meio de uma troca de valor, o sistema deve levar na hora ao valor final: a troca em curso termina na hora e só o valor novo fica na árvore.

Cenários:
- reduzir movimento ligado, "Pendente" troca para "Pago", depois de 1 quadro: 0 animações em andamento
- reduzir movimento ligado, mesma troca, depois de 1 quadro: 1 texto na árvore, 0 textos "Pendente"
- reduzir movimento desligado, mesma troca, depois de 1 quadro: 2 textos na árvore
- troca de "Pendente" para "Pago" em curso, reduzir movimento ligado aos 125 ms: 1 elemento na árvore ("Pago"), 0 animações em andamento

## REQ-1120 Troca de ícone com desfoque e escala [rascunho]

Fonte: código, `lib/src/motion/icon_swap.dart:43`; teste `test/motion/icon_swap_test.dart:15`; crítica 2026-12-17, S3, S4, S6, S8, S12, em motion_switchers.notes.txt.

Quando a `key` do filho do `IconSwap` mudar, o sistema deve mostrar o ícone novo com opacidade de 0 para 1, escala de 0,25 para 1 e desfoque de 4 para 0.

Quando a `key` do filho do `IconSwap` mudar, o sistema deve tirar o ícone antigo com os mesmos três valores no sentido inverso.

Quando o `IconSwap` for montado, o sistema deve mostrar o primeiro ícone direto, com opacidade 1, sem animação.

Enquanto um ícone estiver saindo, o sistema não deve entregar toque a ele nem expô-lo ao leitor de tela.

Quando uma nova troca de ícone começar no meio de outra, o sistema deve manter no máximo 2 ícones visíveis: o que estava entrando vira o antigo (a partir da opacidade em que estava) e o que estava saindo some na hora.

Se a `key` for igual à anterior mas o ícone for diferente, então o sistema deve mostrar o ícone novo na hora, no lugar, sem animação: o filho atual mostra sempre o conteúdo mais recente, e o filho que sai fica congelado como estava.

Se o `IconSwap` sair da tela no meio de uma troca, então o sistema deve descartar na hora o ícone que entra e o que sai, sem concluir a animação e sem lançar exceção.

[PENDENTE: escala inicial de 0,25 e desfoque inicial de 4 são a regra ou um acidente do código?]

[PENDENTE: o filtro de desfoque sai da árvore abaixo de 0,01 (hoje o limite só aparece nos cenários). Esse limite entra na regra? Opções: (a) sim, escrever na regra; (b) não, é detalhe de código.]

Cenários:
- `Icons.copy` troca por `Icons.check` (chave `false` para `true`), 30 ms depois: 2 ícones na árvore, escala de cada um em 0,25 ou mais e menos de 1, 1 ou mais filtros de desfoque
- mesma troca, animação concluída: 1 ícone (`Icons.check`), 0 filtros de desfoque
- progresso 0 (início): escala 0,25, desfoque 4, opacidade 0
- progresso 1 (fim): escala 1, desfoque 0, opacidade 1
- progresso 0,99 (logo abaixo do fim): desfoque 0,04, filtro ainda aplicado, pois 0,04 é maior que 0,01
- montado com `Icons.copy`: opacidade 1, 0 animações em andamento
- `Icons.copy` troca por `Icons.check`, 75 ms depois: toque no ícone antigo = 0 chamadas, ícone antigo fora da semântica
- troca de `Icons.copy` (chave 0) para `Icons.check` (chave 1) e, aos 75 ms, para `Icons.close` (chave 2): 2 ícones visíveis (`Icons.check` saindo, `Icons.close` entrando), `Icons.copy` fora da árvore
- mesma `key` (1 para 1) e ícone de `Icons.copy` para `Icons.check`: ícone novo na hora, 0 animações em andamento
- ícone removido da tela 75 ms depois do início da troca: 0 elementos e 0 exceções

## REQ-1121 Duração da troca de ícone [rascunho]

Fonte: código, `lib/src/motion/icon_swap.dart:30`.

O sistema deve animar a entrada do ícone novo pela duração `fast` do `AppMotion`, com a curva `swap`, e a saída do ícone antigo pela duração `exit`.

[PENDENTE: as durações `fast` (150 ms) e `exit` (150 ms) e a curva `swap` são a regra para este widget?]

Cenários:
- `AppMotion()` padrão, `key` muda: entrada dura 150 ms
- `AppMotion()` padrão, `key` muda: saída dura 150 ms
- animação a 149 ms (logo abaixo de 150 ms): 2 ícones na árvore
- animação a 150 ms (no limite): 1 ícone na árvore
- animação a 151 ms (logo acima de 150 ms): 1 ícone na árvore

[PENDENTE: o cenário de 149/150/151 ms foi deduzido do código; nenhum teste o confere. Confirmar.]

## REQ-1122 Mesma chave de ícone não anima [rascunho]

Fonte: código, `lib/src/motion/icon_swap.dart:29`; teste `test/motion/icon_swap_test.dart:43`.

Se a `key` do filho do `IconSwap` não mudar, então o sistema não deve iniciar animação.

Cenários:
- `Icons.check` com chave `true` reenviado com a mesma chave: 0 animações em andamento
- chave muda de `false` para `true`: 1 animação em andamento
- ícone novo sem chave, no lugar de ícone sem chave: 0 animações em andamento

## REQ-1123 Troca de ícone sob reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/icon_swap.dart:30`; teste `test/motion/icon_swap_test.dart:51`; crítica 2026-12-17, S1, em motion_switchers.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema deve trocar o ícone na hora, com duração de 0 ms.

O sistema deve ler reduzir movimento a cada reconstrução, e não só na inserção.

Quando reduzir movimento for ligado no meio de uma troca de ícone, o sistema deve levar na hora ao ícone final: a troca em curso termina na hora e só o ícone novo fica na árvore.

Cenários:
- reduzir movimento ligado, `Icons.copy` troca por `Icons.check`, depois de 1 quadro: 0 animações em andamento
- reduzir movimento ligado, mesma troca, depois de 1 quadro: 1 ícone na árvore, 0 ícones `Icons.copy`
- reduzir movimento desligado, mesma troca, depois de 1 quadro: 2 ícones na árvore
- troca de `Icons.copy` para `Icons.check` em curso, reduzir movimento ligado aos 75 ms: 1 ícone na árvore (`Icons.check`), 0 animações em andamento

## REQ-1130 Troca de aba com fade e escala sobre a antiga [rascunho]

Fonte: código, `lib/src/motion/tab_switcher.dart:42`; teste `test/motion/tab_switcher_test.dart:63`; crítica 2026-12-17, S6, S12, em motion_switchers.notes.txt.

Quando `currentIndex` do `TabSwitcher` mudar, o sistema deve mostrar a aba nova com opacidade de 0 para 1 e escala de 0,98 para 1, pela duração `medium` do `AppMotion`.

Enquanto a aba nova estiver entrando, o sistema deve manter a aba antiga visível, com opacidade 1 e escala 1, por baixo da aba nova.

Quando a animação da aba nova terminar, o sistema deve esconder a aba antiga.

Quando `currentIndex` mudar no meio de uma troca de aba, o sistema deve manter no máximo 2 abas visíveis: a que estava entrando vira a antiga (a partir da opacidade em que estava) e a que estava saindo some na hora.

Se `currentIndex` for reenviado com o mesmo valor, então o sistema não deve iniciar animação.

Se o `TabSwitcher` sair da tela no meio de uma troca, então o sistema deve descartar na hora a aba que entra e a que sai, sem concluir a animação e sem lançar exceção.

Se a lista de abas for trocada por outra de mesmo tamanho durante a animação, então o sistema deve manter o estado guardado das abas.

[PENDENTE: a duração `medium` (250 ms) e a escala inicial de 0,98 são a regra para este widget?]

[PENDENTE: o que fazer quando `currentIndex` está fora da lista, a lista fica vazia ou a lista muda de tamanho? Opções: (a) mostrar a última aba válida; (b) mostrar a primeira; (c) tratar como erro de desenvolvimento.]

Cenários:
- `currentIndex` muda de 0 para 1, 125 ms depois: aba "first" com opacidade 1 e escala 1
- `currentIndex` muda de 0 para 1, 125 ms depois: aba "second" com opacidade maior que 0 e menor que 1, escala maior que 0,98 e menor que 1
- `currentIndex` muda de 0 para 1, animação concluída: 1 aba visível ("second"), 0 abas "first" visíveis
- animação a 249 ms (logo abaixo de 250 ms): 2 abas visíveis
- animação a 250 ms (no limite): 1 aba visível
- animação a 251 ms (logo acima de 250 ms): 1 aba visível
- `currentIndex` reenviado com o mesmo valor (1 para 1): 0 animações em andamento
- `currentIndex` muda de 0 para 1 e, aos 100 ms, para 2: abas 1 e 2 visíveis (2 abas), aba 0 fora da árvore visível, aba 1 saindo a partir da opacidade em que estava
- `TabSwitcher` removido da tela aos 100 ms da troca: 0 elementos e 0 exceções
- lista de 3 abas trocada por outra de 3 abas aos 100 ms da troca: contador de estado da aba 0 continua em 3

## REQ-1131 Abas mantidas vivas [rascunho]

Fonte: código, `lib/src/motion/tab_switcher.dart:79`; teste `test/motion/tab_switcher_test.dart:77`; crítica 2026-12-17, S5, em motion_switchers.notes.txt.

O sistema deve manter todas as abas montadas, mostrando só a aba atual (e a antiga durante a troca), sem recriar nenhuma aba a cada troca.

O sistema deve manter o estado interno de cada aba (como o texto digitado) ao trocar de aba e voltar. O `ExpandReveal` faz o contrário: descarta o filho ao fechar (REQ-859).

Enquanto uma aba estiver escondida (nem atual nem saindo), o sistema deve mantê-la sem toque, sem foco do teclado e fora do leitor de tela até ela voltar a ser a atual.

Quando uma aba sair, o sistema deve fechar o foco e o teclado de um campo dessa aba ao trocar.

O sistema deve manter a posição de rolagem de cada aba ao voltar a ela.

[PENDENTE: efeitos dentro de aba escondida (Reveal, WordReveal, KenBurns, NudgeHint, LivePulse, Breathe, Skeleton) rodam desde a montagem. Como deve ser? Opções: (a) como hoje, rodam desde a montagem; (b) esperam a aba aparecer; (c) só os de entrada e dica esperam.]

Cenários:
- 2 abas, índice 0, depois 1, 0 e 1: 2 criações de estado no total
- 2 abas, índice 0 sem nenhuma troca: 2 criações de estado
- 3 abas, índice 0, depois 2: 3 criações de estado no total
- aba 0 com contador de estado em 3, troca para a aba 1 e volta para a aba 0: contador da aba 0 em 3
- troca de 0 para 1, animação concluída aos 250 ms: aba 0 com 0 toques entregues, 0 foco, fora da semântica
- troca de 0 para 1, 251 ms depois: aba 0 ainda sem toque, sem foco e fora da semântica
- campo da aba 0 com foco e teclado aberto, troca de 0 para 1: 0 campos com foco e teclado fechado
- aba 0 rolada 300 px, troca para a aba 1 e volta: aba 0 com rolagem em 300 px
- troca de 0 para 1 e volta para 0, concluída: aba 1 sem toque, sem foco e fora da semântica


## REQ-1132 Aba que sai não recebe toque nem leitor de tela [rascunho]

Fonte: código, `lib/src/motion/tab_switcher.dart:83`; crítica 2026-12-17, S5, em motion_switchers.notes.txt.

Enquanto uma aba estiver saindo, o sistema não deve entregar toque a ela nem expô-la ao leitor de tela.

Quando a troca de aba terminar, o sistema deve manter a aba que saiu sem toque, sem foco do teclado e fora do leitor de tela até ela voltar a ser a atual.

Cenários:
- troca de 0 para 1, 125 ms depois: aba 0 ignora toque (0 toques entregues) e fica fora da semântica
- troca de 0 para 1, 125 ms depois: aba 1 recebe toque (1 toque entregue)
- troca de 0 para 1, animação concluída: aba 0 não está visível (0 abas saindo)
- troca de 0 para 1, 250 ms depois: aba 0 com 0 toques entregues e fora da semântica
- troca de 0 para 1, 251 ms depois: aba 0 com 0 toques entregues, 0 foco e fora da semântica

[PENDENTE: nenhum teste confere este comportamento; é a regra?]

## REQ-1133 Troca de aba sob reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/tab_switcher.dart:40`; teste `test/motion/tab_switcher_test.dart:52`; crítica 2026-12-17, S1, em motion_switchers.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema deve trocar a aba na hora, com opacidade 1 e escala 1 na aba nova e 0 abas antigas visíveis.

O sistema deve ler reduzir movimento a cada reconstrução.

Quando reduzir movimento for ligado no meio de uma troca de aba, o sistema deve levar na hora ao estado final: a troca em curso termina na hora e só a aba nova fica visível.

Cenários:
- reduzir movimento ligado, `currentIndex` muda de 0 para 1, depois de 1 quadro: aba "second" com opacidade 1 e escala 1
- reduzir movimento ligado, mesma troca, depois de 1 quadro: 0 abas "first" visíveis, 0 animações em andamento
- reduzir movimento desligado, mesma troca, depois de 1 quadro: 1 aba "first" visível
- troca de 0 para 1 em curso, reduzir movimento ligado aos 125 ms: 1 aba visível ("second", opacidade 1, escala 1), 0 abas "first" visíveis, 0 animações em andamento

## REQ-1134 Primeira aba sem animação [rascunho]

Fonte: código, `lib/src/motion/tab_switcher.dart:27`; teste `test/motion/tab_switcher_test.dart:87`.

Quando o `TabSwitcher` for montado, o sistema deve mostrar a aba de `currentIndex` direto, com opacidade 1 e escala 1, sem animação.

Cenários:
- montado com `currentIndex` 1: aba "second" com opacidade 1 e escala 1
- montado com `currentIndex` 1: 0 abas "first" visíveis, 0 animações em andamento
- montado com `currentIndex` 0 e 2 abas: 1 aba visível

## REQ-1140 Transição de página com fade em sequência [rascunho]

Fonte: código, `lib/src/motion/app_fade_through_transition.dart:36`; teste `test/motion/app_fade_through_transition_test.dart:75`.

Quando uma rota for empurrada com `appFadeThroughTransition`, o sistema deve tirar a página antiga com fade de 1 para 0 até o progresso 0,35 da animação secundária.

Quando uma rota for empurrada com `appFadeThroughTransition`, o sistema deve mostrar a página nova com fade de 0 para 1 e escala de 0,95 para 1, a partir do progresso 0,35 da animação.

[PENDENTE: o ponto de 0,35 e a escala inicial de 0,95 são a regra ou um acidente do código?]

[PENDENTE: a página antiga e a nova podem ficar visíveis ao mesmo tempo, como no `StateSwitcher` (REQ-1100)? Hoje a antiga some até 0,35 e a nova só aparece depois, sem sobreposição.]

[PENDENTE: ao voltar da página (pop) e quando o gesto de voltar é cancelado a 40%, qual efeito vale? Opções: (a) o inverso da entrada; (b) só fade; (c) sem efeito.]

Cenários:
- duração da rota 250 ms, 50 ms depois do empurrão (progresso 0,2): página nova com opacidade 0
- mesma rota, 50 ms depois do empurrão: página antiga com opacidade menor que 1
- mesma rota, 125 ms depois (progresso 0,5): escala da página nova em 0,95 ou mais e menos de 1
- mesma rota, animação concluída: página nova com opacidade 1 e escala 1
- progresso 0,34 (logo abaixo de 0,35): opacidade da página nova 0
- progresso 0,35 (no limite): opacidade da página nova 0
- progresso 0,36 (logo acima de 0,35): opacidade da página nova maior que 0

## REQ-1141 Transição de página sob reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/app_fade_through_transition.dart:30`; teste `test/motion/app_fade_through_transition_test.dart:33`.

Enquanto reduzir movimento estiver ligado, o sistema deve devolver a página sem nenhum efeito de fade ou escala.

Enquanto reduzir movimento estiver ligado, o sistema não deve alterar a duração da rota: ela continua a que o chamador informou, porque a duração é parte da navegação e reduzir movimento tira só o efeito.

O sistema deve ler reduzir movimento a cada reconstrução da transição (a cada quadro dela): a opção vale já no quadro seguinte à mudança.

Cenários:
- reduzir movimento ligado, função chamada direto: devolve o mesmo filho (1 objeto, sem embrulho)
- reduzir movimento ligado, rota empurrada: 0 `ScaleTransition` acima da página nova
- reduzir movimento desligado, rota empurrada: 1 `ScaleTransition` acima da página nova
- reduzir movimento ligado, rota com `transitionDuration` de 250 ms: rota concluída aos 250 ms, sem fade nem escala


## REQ-1142 Duração da transição de página [rascunho]

Fonte: código, `lib/src/motion/app_fade_through_transition.dart:13`.

O sistema não deve definir a duração da transição de página; quem monta a rota informa `transitionDuration` e `reverseTransitionDuration`.

Cenários:
- rota com `transitionDuration` de 250 ms: página nova concluída aos 250 ms
- rota com `transitionDuration` de 400 ms: página nova concluída aos 400 ms
- rota com `transitionDuration` de 0 ms: página nova concluída aos 0 ms

[PENDENTE: o documento do código manda usar `AppMotion().medium` e `exit`, que não zeram com reduzir movimento; o pacote deve oferecer valores prontos que zerem?]
