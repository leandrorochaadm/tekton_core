# Movimento de retorno

Origem: código-reverse, v2026-12-17, hash 9c1feba

## REQ-1000 Tremor ao mudar o gatilho de erro [rascunho]

Fonte: código, `lib/src/motion/shake_on_error.dart:55`; teste `test/motion/shake_on_error_test.dart:22`.; crítica 2026-12-17, F3, em motion_feedback.notes.txt; crítica 2026-12-17, F4, em motion_feedback.notes.txt; crítica 2026-12-17, F5, em motion_feedback.notes.txt

Quando o gatilho de ShakeOnError mudar para um valor diferente de nulo e diferente do valor anterior, o sistema deve
tremer o conteúdo na horizontal uma vez e deixá-lo na posição de repouso ao fim.

Se o gatilho for igual ao anterior, então o sistema não deve tremer o conteúdo.

Se o gatilho voltar a ser nulo, então o sistema não deve tremer o conteúdo.

Se ShakeOnError for criado já com um gatilho preenchido, então o sistema não deve tremer o conteúdo.

O sistema deve reagir só à mudança de valor do gatilho (comparado com `==`): um segundo erro com o mesmo valor não treme, e quem quer tremer a cada tentativa passa um valor novo, como um contador de tentativas.

Quando o gatilho mudar para outro valor não nulo com um tremor em curso, o sistema deve recomeçar o tremor do início e tocar a vibração de novo.

Se o gatilho mudar para nulo com um tremor em curso, então o sistema não deve interromper o tremor, que segue até o fim.

Quando o gatilho mudar para nulo e depois para um valor não nulo com um tremor em curso, o sistema deve recomeçar o tremor do início e tocar a vibração de novo, pois nulo conta como valor anterior.

O sistema deve exigir que o gatilho tenha igualdade por valor (número, texto ou enum). Se o gatilho for um objeto sem igualdade por valor recriado a cada reconstrução, então o sistema deve disparar o tremor a cada reconstrução (comportamento atual, só registrado).

Quando o gatilho mudar, o sistema deve tremer e vibrar uma vez por mudança, sem limite de intervalo entre mudanças. Se o gatilho mudar mais de uma vez dentro do mesmo quadro, então o sistema deve executar um único tremor e uma única vibração, e só o último valor conta.

Cenários:
- gatilho nulo e depois 1: 1 tremor, deslocamento final 0 px
- gatilho 1 e depois 2: 1 tremor, deslocamento final 0 px
- gatilho 1 e depois 1: 0 tremores, deslocamento final 0 px
- gatilho 1 e depois nulo: 0 tremores, deslocamento final 0 px
- primeira construção com gatilho "wrong": 0 tremores, deslocamento final 0 px
- gatilho "wrong" e depois "wrong" outra vez (mesma mensagem): 0 tremores
- gatilho nulo, depois 1, 2 e 3 (contador de tentativas): 3 tremores no total
- gatilho nulo, depois 1, 100 ms depois 2: 2 tremores, o segundo recomeça do início, deslocamento final 0 px
- gatilho nulo, depois 1, nulo e 1 outra vez: 2 tremores (voltar a nulo conta como mudança para o valor seguinte)
- gatilho nulo, depois 1, 100 ms depois nulo: o tremor segue até o fim, deslocamento final 0 px
- gatilho 1, nulo aos 100 ms e 2 aos 200 ms: 2 tremores no total, o segundo recomeça do início, 2 vibrações, deslocamento final 0 px
- gatilho nulo, depois 10, 20 aos 100 ms e 30 aos 200 ms: 3 tremores, 3 vibrações (1 por mudança, sem limite de intervalo)
- gatilho 1 e 2 e 3 dentro do mesmo quadro: 1 tremor, 1 vibração, valor considerado 3
- gatilho objeto sem igualdade por valor, recriado em 2 reconstruções: 2 tremores

## REQ-1001 Forma do tremor [rascunho]

Fonte: código, `lib/src/motion/shake_on_error.dart:43-49,77`; teste `test/motion/shake_on_error_test.dart:22`.

O sistema deve deslocar o conteúdo com um seno amortecido, que começa forte e termina em 0 px.

[PENDENTE: o tremor deve durar 360 ms, ir até 8 px para cada lado e fazer 3 vaivéns, como o código faz hoje?]

Cenários:
- tremor de 8 px de pico e 3 vaivéns: deslocamento final 0 px
- 30 ms depois do gatilho: deslocamento diferente de 0 px
- tremor encerrado: 0 animações em andamento

## REQ-1002 Tremor desligado com reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/shake_on_error.dart:60`; teste `test/motion/shake_on_error_test.dart:56`.; crítica 2026-12-17, F1, em motion_feedback.notes.txt

Enquanto reduzir movimento estiver ligado, o sistema não deve tremer o conteúdo quando o gatilho mudar.

Quando reduzir movimento for ligado com um tremor em curso, o sistema deve levar o conteúdo na hora ao estado final, com deslocamento 0 px, e o gatilho seguinte já não deve tremer.

Cenários:
- reduzir movimento ligado, gatilho nulo e depois 1: 0 tremores, deslocamento 0 px na hora
- reduzir movimento ligado, gatilho 1 e depois 2: 0 tremores, deslocamento 0 px na hora
- tremor em curso aos 100 ms e reduzir movimento ligado nesse instante: deslocamento 0 px na hora, 0 animações em andamento

## REQ-1003 Vibração do tremor [rascunho]

Fonte: código, `lib/src/motion/shake_on_error.dart:59`; teste `test/motion/shake_on_error_test.dart:64`.; crítica 2026-12-17, F2, em motion_feedback.notes.txt

Quando o gatilho mudar para um valor novo e não nulo, o sistema deve tocar a vibração informada em `haptic` uma vez por
mudança de gatilho (e não por tremor), e se `haptic` não for informado, então o sistema não deve vibrar.

Enquanto reduzir movimento estiver ligado, o sistema deve tocar a vibração informada só quando o gatilho mudar para um
valor novo e não nulo, igual ao salto, mesmo sem tremer.

Cenários:
- `haptic` com `AppHaptic.error`, gatilho nulo e depois 1: 1 vibração forte (`heavyImpact`)
- `haptic` com `AppHaptic.error`, reduzir movimento ligado, gatilho nulo e depois 1: 1 vibração, 0 tremores
- `haptic` não informado, gatilho nulo e depois 1: 0 vibrações
- `haptic` com `AppHaptic.error`, reduzir movimento ligado, gatilho 1 e depois nulo: 0 vibrações, 0 tremores
- `haptic` com `AppHaptic.error`, reduzir movimento ligado, gatilho 1 e depois 1: 0 vibrações, 0 tremores

[PENDENTE: sem `haptic` informado, o tremor deve ficar sem vibração, como hoje, ou o padrão deve ser `AppHaptic.error`?]

## REQ-1010 Check de sucesso animado [rascunho]

Fonte: código, `lib/src/motion/success_check.dart:34-41,68`; teste `test/motion/success_check_test.dart:18`.

Quando SuccessCheck aparecer na tela, o sistema deve animar o círculo e o traço do check uma única vez, com a escala
começando em 0,95 e nunca em 0, e deixar o conjunto parado em escala 1 e opacidade 1 ao fim.

Se o pai reconstruir a tela depois da entrada, então o sistema não deve repetir a animação.

[PENDENTE: a animação deve durar 400 ms por padrão (valor `slow` do movimento do app), como o código faz hoje?]

Cenários:
- tela abre com o check: escala inicial 0,95
- animação concluída: escala final 1 e opacidade final 1
- tela reconstruída depois da entrada: 0 animações novas

## REQ-1011 Check de sucesso com reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/success_check.dart:36-39`; teste `test/motion/success_check_test.dart:56`.; crítica 2026-12-17, F1, em motion_feedback.notes.txt

Enquanto reduzir movimento estiver ligado, o sistema deve mostrar o check pronto na hora, sem animação.

Quando reduzir movimento for ligado com a animação do check em curso, o sistema deve mostrar na hora o desenho pronto, com escala 1, opacidade 1 e 0 animações em andamento.

Cenários:
- reduzir movimento ligado: opacidade 1 e 0 animações em andamento na hora
- animação em curso aos 150 ms de 400 ms e reduzir movimento ligado nesse instante: escala 1, opacidade 1 e 0 animações em andamento na hora

## REQ-1012 Check de sucesso lido pelo leitor de tela [rascunho]

Fonte: código, `lib/src/motion/success_check.dart:56`; teste `test/motion/success_check_test.dart:48`.; crítica 2026-12-17, F9, em motion_feedback.notes.txt

O sistema deve anunciar o check de sucesso ao leitor de tela com o texto "Concluído" por padrão.

Onde o app informar outro texto de rótulo por parâmetro, o sistema deve anunciar esse texto no lugar de "Concluído".

[PENDENTE: o código fixa "Concluído" em `lib/src/motion/success_check.dart:57` e `SuccessCheck` não tem parâmetro de rótulo. O parâmetro novo (nome a definir, ex.: `semanticLabel`) é requisito a implementar; este requisito vai para o plano.]

Cenários:
- check de sucesso na tela: 1 elemento com o rótulo "Concluído"
- check de sucesso com rótulo "Pagamento enviado": 1 nó com o rótulo "Pagamento enviado" e 0 com "Concluído"

## REQ-1020 Salto de comemoração ao mudar o gatilho [rascunho]

Fonte: código, `lib/src/motion/celebrate_pop.dart:84-91`; teste `test/motion/celebrate_pop_test.dart:47`; esclarecimento 2026-12-17, P5, em `motion_feedback.notes.txt`.; crítica 2026-12-17, F3, em motion_feedback.notes.txt; crítica 2026-12-17, F4, em motion_feedback.notes.txt; crítica 2026-12-17, F5, em motion_feedback.notes.txt

Quando o gatilho de CelebratePop mudar para um valor diferente de nulo e diferente do anterior, o sistema deve
executar um salto no conteúdo uma vez e deixá-lo em escala 1 ao fim.

Se o gatilho voltar a ser nulo, então o sistema não deve executar o salto.

Se CelebratePop for criado já com um gatilho preenchido, então o sistema não deve executar o salto.

O sistema deve reagir só à mudança de valor do gatilho (comparado com `==`): o mesmo valor outra vez não salta, e quem quer saltar a cada vitória passa um valor novo, como um contador de vitórias.

Quando o gatilho mudar para outro valor não nulo com um salto em curso, o sistema deve recomeçar o salto do início e tocar a vibração de novo.

Se o gatilho mudar para nulo com um salto em curso, então o sistema não deve interromper o salto, que segue até o fim.

Quando o gatilho mudar para um valor menor que o anterior e não nulo, o sistema deve executar o salto e a vibração, como em qualquer valor novo.

O sistema deve exigir que o gatilho tenha igualdade por valor (número, texto ou enum). Se o gatilho for um objeto sem igualdade por valor recriado a cada reconstrução, então o sistema deve disparar o salto a cada reconstrução (comportamento atual, só registrado).

O sistema deve tratar nulo como valor anterior: o gatilho 10, nulo e 10 executa o salto 2 vezes, e com um salto em curso, se o gatilho for a nulo e voltar a um valor não nulo, então o sistema deve recomeçar o salto do início e vibrar de novo.

Quando o gatilho mudar, o sistema deve saltar e vibrar uma vez por mudança, sem limite de intervalo entre mudanças. Se o gatilho mudar mais de uma vez dentro do mesmo quadro, então o sistema deve executar um único salto e uma única vibração, e só o último valor conta.

Cenários:
- gatilho 10 e depois 20: 1 salto, escala final 1
- gatilho 20 e depois 15: 1 salto, escala final 1
- gatilho 10 e depois nulo: 0 saltos, 0 vibrações
- primeira construção com gatilho 10: 0 saltos, 0 vibrações
- gatilho 10 e depois 10 outra vez: 0 saltos, 0 vibrações
- gatilho 10, depois 20 e 100 ms depois 30: 2 saltos, o segundo recomeça do início, 2 vibrações
- gatilho 10, depois 20 e 100 ms depois nulo: o salto segue até o fim, 1 vibração
- gatilho 10, nulo e 10: 2 saltos, 2 vibrações
- gatilho 1, nulo aos 100 ms e 2 aos 200 ms: 2 saltos no total, o segundo recomeça do início, 2 vibrações
- gatilho 10, 20 aos 100 ms e 30 aos 200 ms: 2 saltos, 2 vibrações (1 por mudança, sem limite de intervalo)
- gatilho 10, 20 e 30 dentro do mesmo quadro: 1 salto, 1 vibração, valor considerado 30
- gatilho objeto sem igualdade por valor, recriado em 2 reconstruções: 2 saltos

## REQ-1021 Forma do salto [rascunho]

Fonte: código, `lib/src/motion/celebrate_pop.dart:9-18,48-73`; teste `test/motion/celebrate_pop_test.dart:26,33`.; crítica 2026-12-17, F10, em motion_feedback.notes.txt

O sistema deve encolher o conteúdo primeiro, passar do tamanho normal no pico e terminar em escala 1, sem inclinar
durante o encolhimento e terminando reto.

O sistema deve terminar o encolhimento aos 20% da duração do salto, atingir o pico aos 50% e usar os 50% finais para assentar em escala 1 (`lib/src/motion/celebrate_pop.dart:60-72`, pesos 20, 30 e 50), e deve começar a inclinar só depois dos 20% (`celebrate_pop.dart:39,52`).

[PENDENTE: o encolhimento deve ir a 0,88, o pico a 1,18, a inclinação a 0,14 rad com 2 balanços e a duração do salto deve ser 600 ms, como o código faz hoje?]

Cenários:
- salto no início: escala 1
- salto a 20% da duração: escala abaixo de 1
- salto a 50% da duração: escala acima de 1,1
- salto no fim: escala 1 e inclinação 0 rad
- salto a 10% da duração: inclinação 0 rad

## REQ-1022 Vibração do salto [rascunho]

Fonte: código, `lib/src/motion/celebrate_pop.dart:32,88`; teste `test/motion/celebrate_pop_test.dart:47,83,92`; esclarecimento 2026-12-17, P4, em `motion_feedback.notes.txt`.; crítica 2026-12-17, F1, em motion_feedback.notes.txt

Quando o gatilho mudar para um valor não nulo, o sistema deve tocar a vibração informada em `haptic`, que por padrão é
`AppHaptic.success` (`mediumImpact`).

Se `haptic` for nulo, então o sistema não deve vibrar.

Enquanto reduzir movimento estiver ligado, o sistema deve vibrar e não deve executar o salto, mostrando o conteúdo novo
na hora.

Quando reduzir movimento for ligado com um salto em curso, o sistema deve levar o conteúdo na hora a escala 1, e o gatilho seguinte já não deve saltar.

Se o gatilho mudar para nulo, então o sistema não deve vibrar.

Cenários:
- gatilho 10 e depois 20, `haptic` padrão: 1 vibração média (`mediumImpact`)
- gatilho 10 e depois 20, `haptic` nulo: 0 vibrações
- gatilho 10 e depois nulo, `haptic` padrão: 0 vibrações
- gatilho 10 e depois 20, reduzir movimento ligado: 1 vibração, 0 saltos, texto "20 pontos"
- salto em curso aos 200 ms de 600 ms e reduzir movimento ligado nesse instante: escala 1 na hora, 0 animações em andamento

## REQ-1023 Salto preserva o estado do conteúdo [rascunho]

Fonte: código, `lib/src/motion/celebrate_pop.dart:100-113`; teste `test/motion/celebrate_pop_test.dart:60`.; crítica 2026-12-17, F1, em motion_feedback.notes.txt

O sistema deve manter o mesmo estado do conteúdo durante e depois do salto, sem recriá-lo, inclusive quando reduzir movimento for ligado com o salto em curso e o conteúdo for levado na hora à escala 1.

Cenários:
- gatilho 10 e depois 20: 1 criação do conteúdo, e não 2
- salto em curso e reduzir movimento ligado: 1 criação do conteúdo, escala 1

## REQ-1030 Confete de comemoração ao aparecer [rascunho]

Fonte: código, `lib/src/motion/celebration_burst.dart:80-108`; teste `test/motion/celebration_burst_test.dart:91,101,114`.; crítica 2026-12-17, F6, em motion_feedback.notes.txt

Quando CelebrationBurst aparecer com `play` ligado e reduzir movimento desligado, o sistema deve desenhar o confete
por 3 s, em 4 rajadas, e depois deve apagar o confete e chamar `onDone` uma única vez.

Enquanto o confete estiver tocando, o sistema não deve chamar `onDone`.

Se a duração `celebration` do movimento do app for trocada, então o sistema deve usar essa duração no lugar de 3 s.

Se a duração `celebration` for trocada com o confete tocando, então o sistema deve manter a duração do confete em curso e usar a nova só no próximo confete.

Se a duração `celebration` for 0 ms, então o sistema deve tratar como `play` desligado: sem confete e `onDone` chamado no quadro seguinte ao da inserção.

Se o confete for removido da tela exatamente no instante do fim (3.000 ms), então o sistema deve chamar `onDone`, pois o fim conta como concluído.

Se o confete for recriado com um confete em andamento, então o sistema deve descartar o antigo sem chamar `onDone` dele e deve tocar o novo inteiro, com vibração.

Quando o app voltar do segundo plano depois do tempo total do confete, o sistema deve contar o tempo pelo relógio, que segue em segundo plano, mostrar o confete já terminado e ter chamado `onDone` uma única vez.

Quando `play` mudar de ligado para desligado com o confete em curso, o sistema deve manter o confete até o fim e chamar `onDone` uma única vez.

[PENDENTE: o confete deve ter 24 partículas por rajada, com a paleta primary, secondary, tertiary e primaryContainer, como o código faz hoje?]

Cenários:
- confete a 2.999 ms: partículas visíveis, `onDone` chamado 0 vezes
- confete a 3.000 ms: partículas apagadas, `onDone` chamado 1 vez
- confete a 3.001 ms: partículas apagadas, `onDone` chamado 1 vez
- duração `celebration` de 1 s, a 999 ms: `onDone` chamado 0 vezes
- duração `celebration` de 1 s, a 1.001 ms: `onDone` chamado 1 vez
- valor do controle 0,75 da animação: rajada de índice 3, de 4 rajadas
- `play` ligado e desligado aos 1.000 ms: confete segue até 3.000 ms, `onDone` chamado 1 vez
- duração `celebration` de 0 ms: 0 partículas, `onDone` chamado 1 vez no quadro seguinte, 0 vezes na construção
- confete removido aos 3.000 ms exatos: `onDone` chamado 1 vez
- confete removido aos 2.999 ms: `onDone` chamado 0 vezes
- confete em andamento aos 1.000 ms e recriado: `onDone` do antigo 0 vezes, novo toca 3.000 ms inteiros, 1 vibração nova
- app em segundo plano aos 1.000 ms e de volta aos 5.000 ms: 0 partículas, `onDone` chamado 1 vez
- duração `celebration` trocada de 3 s para 1 s aos 500 ms do confete: o confete em curso termina aos 3.000 ms; o próximo dura 1.000 ms

## REQ-1031 Confete não repete ao reconstruir [rascunho]

Fonte: código, `lib/src/motion/celebration_burst.dart:81-83`; teste `test/motion/celebration_burst_test.dart:197,236`.

Se a tela for reconstruída depois da entrada do confete, então o sistema não deve tocar o confete de novo nem chamar
`onDone` de novo.

Se `play` mudar de desligado para ligado depois de o confete aparecer, então o sistema não deve tocar o confete,
não deve vibrar e não deve chamar `onDone` de novo; só o `play` da entrada vale, e o app recria o widget para tocar
de novo.

Se o confete for removido da tela antes do fim, então o sistema não deve chamar `onDone`.

Cenários:
- `play` desligado na entrada e ligado 2 s depois: 0 partículas, `onDone` chamado 1 vez no total
- confete concluído e tela reconstruída 1 vez: 0 partículas, `onDone` chamado 1 vez no total
- confete removido a 1 s de 3 s: `onDone` chamado 0 vezes

## REQ-1032 Confete sem toque nem leitor de tela [rascunho]

Fonte: código, `lib/src/motion/celebration_burst.dart:120-121`; teste `test/motion/celebration_burst_test.dart:172`.

O sistema não deve receber toque nem expor ao leitor de tela o confete desenhado.

Cenários:
- confete tocando: 1 camada que ignora toques e 1 camada excluída do leitor de tela

## REQ-1033 Confete desligado com reduzir movimento ou sem tocar [rascunho]

Fonte: código, `lib/src/motion/celebration_burst.dart:85-90`; teste `test/motion/celebration_burst_test.dart:213,225`.; crítica 2026-12-17, F1, em motion_feedback.notes.txt

Enquanto reduzir movimento estiver ligado, o sistema não deve desenhar o confete e deve chamar `onDone` uma vez.

Se `play` for desligado, então o sistema não deve desenhar o confete e deve chamar `onDone` uma vez.

Enquanto reduzir movimento estiver ligado ou `play` estiver desligado, o sistema deve chamar `onDone` no quadro seguinte ao da inserção, e não durante a construção; se o confete for removido antes desse quadro, então o sistema não deve chamar `onDone`.

Quando reduzir movimento for ligado com o confete em curso, o sistema deve apagar o confete na hora e chamar `onDone` uma vez no quadro seguinte, como no modo reduzido.

Cenários:
- reduzir movimento ligado, 500 ms depois: 0 partículas, `onDone` chamado 1 vez
- `play` desligado: 0 partículas, `onDone` chamado 1 vez
- reduzir movimento ligado, na construção do quadro de inserção: `onDone` chamado 0 vezes; depois desse quadro: 1 vez
- confete em curso aos 1.000 ms e reduzir movimento ligado nesse instante: 0 partículas na hora, `onDone` chamado 0 vezes na construção e 1 vez no quadro seguinte

## REQ-1034 Vibração do confete [rascunho]

Fonte: código, `lib/src/motion/celebration_burst.dart:38,84`; teste `test/motion/celebration_burst_test.dart:60,68,75,82`.

Quando CelebrationBurst aparecer com `play` ligado, o sistema deve tocar a vibração informada em `haptic`, que por
padrão é `AppHaptic.achievement` (`heavyImpact`), uma vez.

Enquanto reduzir movimento estiver ligado, o sistema deve tocar a vibração mesmo sem desenhar o confete.

Se `play` estiver desligado, então o sistema não deve vibrar.

Se `haptic` for nulo, então o sistema não deve vibrar.

Cenários:
- `play` ligado, `haptic` padrão: 1 vibração forte (`heavyImpact`)
- `play` ligado, reduzir movimento ligado: 1 vibração, 0 partículas
- `play` desligado: 0 vibrações
- `haptic` nulo: 0 vibrações

## REQ-1040 Pulso ao vivo contínuo [rascunho]

Fonte: código, `lib/src/motion/live_pulse.dart:27-42,85-93`; teste `test/motion/live_pulse_test.dart:8`.

Enquanto LivePulse estiver na tela e reduzir movimento estiver desligado, o sistema deve desenhar o ponto e repetir um
anel que cresce e some, sem parar.

O sistema deve ocupar no layout só o diâmetro do ponto, que é 8 por padrão e pode ser trocado em `size`.

[PENDENTE: o anel deve durar 1.600 ms por ciclo, crescer até 1,5 vez o raio do ponto e começar com 45% de opacidade, como o código faz hoje?]

[PENDENTE: com `size` zero, negativo ou muito grande, o anel deve passar da caixa do ponto, como hoje, reservar espaço ou ser cortado?]

Cenários:
- ponto de tamanho padrão: 8 x 8, animando após 5 s
- ponto com `size` 12: 12 x 12

## REQ-1041 Pulso ao vivo com reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/live_pulse.dart:36-44`; teste `test/motion/live_pulse_test.dart:21,28`.

Enquanto reduzir movimento estiver ligado, o sistema deve mostrar só o ponto parado, sem anel.

Quando reduzir movimento for ligado com o pulso já na tela, o sistema deve parar o anel na hora.

Quando reduzir movimento for desligado de novo com o pulso na tela, o sistema deve voltar a repetir o anel.

O sistema deve ler reduzir movimento na inserção e a cada mudança da opção, e não só na inserção.

Cenários:
- reduzir movimento ligado desde o início, 2 s depois: 0 animações em andamento
- pulso animando e reduzir movimento ligado depois: 0 animações em andamento na hora
- pulso parado por reduzir movimento e a opção desligada depois: 1 animação em andamento

## REQ-1042 Respiração do conteúdo [rascunho]

Fonte: código, `lib/src/motion/breathe.dart:58-64,84-90`; teste `test/motion/breathe_test.dart:14`.; crítica 2026-12-17, F8, em motion_feedback.notes.txt

Quando Breathe aparecer com reduzir movimento desligado, o sistema deve aumentar e diminuir o conteúdo em ciclos, no
estilo `scale` (escala) ou `float` (deslocamento vertical), e deixá-lo em repouso, sem transformação, ao fim.

Se o estilo (`scale` para `float`) ou outro parâmetro for trocado com a tela aberta, então o sistema não deve mudar nada: a respiração em curso segue como começou e uma respiração terminada não recomeça.

Quando Breathe for inserido de novo (aba que sai e volta, conteúdo recriado), o sistema deve respirar de novo.

Enquanto o app estiver fora de vista (aba oculta ou tela bloqueada), o sistema deve pausar a respiração e o `LivePulse`, e deve retomá-los ao voltar, pois o relógio do sistema já faz isso.

[PENDENTE: a respiração deve fazer 3 ciclos de 2.400 ms (7.200 ms no total), com escala de até 1,03 no estilo `scale` e subida de até 4 px no estilo `float`, como o código faz hoje?]

Cenários:
- estilo `scale` a 600 ms: 1 animação em andamento, conteúdo fora do repouso
- estilo `float` a 600 ms: 1 animação em andamento, conteúdo fora do repouso
- respiração concluída, em qualquer estilo: 0 animações em andamento, conteúdo em repouso
- estilo trocado de `scale` para `float` aos 600 ms: a respiração em curso segue em `scale` até o fim, 1 animação em andamento
- estilo trocado de `scale` para `float` depois de concluída: 0 animações em andamento, não recomeça
- aba sai e volta (conteúdo recriado) depois de concluída: 1 animação em andamento de novo
- app fora de vista por 10 s com `LivePulse` e respiração em curso: 0 quadros animados enquanto oculto; ao voltar, as duas seguem

## REQ-1043 Respiração com reduzir movimento e estado do conteúdo [rascunho]

Fonte: código, `lib/src/motion/breathe.dart:60`; teste `test/motion/breathe_test.dart:29,41`.; crítica 2026-12-17, F1, em motion_feedback.notes.txt; crítica 2026-12-17, F8, em motion_feedback.notes.txt; crítica 2026-12-17, F7, em motion_feedback.notes.txt

Enquanto reduzir movimento estiver ligado na entrada, o sistema deve manter o conteúdo parado, em repouso.

Quando reduzir movimento for ligado com a respiração em curso, o sistema deve levar o conteúdo na hora ao repouso, sem transformação, e parar a respiração.

Se a duração do movimento do app for trocada com a respiração em curso, então o sistema deve manter a respiração em curso como começou e usar a nova duração só na próxima.

O sistema deve manter o mesmo estado do conteúdo durante a respiração, sem recriá-lo.

[PENDENTE: com reduzir movimento ligado depois da tela aberta, o pulso e o esqueleto reagem, mas a respiração, a dica de toque e o zoom lento só leem a opção ao entrar. Manter assim ou todos devem reagir?]

Cenários:
- reduzir movimento ligado: 0 animações em andamento, conteúdo em repouso
- reduzir movimento ligado depois da entrada, aos 600 ms da respiração: conteúdo em repouso e 0 animações em andamento na hora
- duração `ambient` trocada de 2.400 ms para 1.200 ms aos 600 ms: a respiração em curso termina aos 7.200 ms; a próxima dura 3.600 ms no total
- respiração em andamento: 1 criação do conteúdo, e não 2

## REQ-1044 Efeito repete quando o widget é recriado [rascunho]

Fonte: decisão do dono; crítica 2026-12-17, F7, em motion_feedback.notes.txt.

Quando `SuccessCheck`, `CelebrationBurst` ou `Breathe` for recriado do zero (item de lista que volta ao rolar, chave nova), o sistema deve tocar o efeito de novo, porque o widget é novo.

Se `CelebratePop` for criado já com o gatilho preenchido, então o sistema não deve saltar, mesmo recriado.

Se o app não quiser repetir o efeito, então o app deve guardar a informação por conta própria; o sistema não deve guardar o efeito já tocado.

Se a duração do movimento do app for trocada com o check ou a respiração em curso, então o sistema deve manter o em curso como começou e usar a nova duração só no próximo.

Cenários:
- `SuccessCheck` concluído, item sai da lista ao rolar e volta: 1 animação em andamento de novo, escala inicial 0,95
- `CelebrationBurst` concluído e recriado com chave nova: confete toca 3.000 ms de novo, 1 vibração, `onDone` chamado 1 vez a mais
- `Breathe` concluído e recriado: 1 animação em andamento de novo
- `CelebratePop` recriado com gatilho 10: 0 saltos, 0 vibrações
- duração `slow` trocada de 400 ms para 800 ms aos 100 ms do check: o check em curso termina aos 400 ms; o próximo dura 800 ms
