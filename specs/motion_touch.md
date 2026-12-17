# Movimento de toque

Origem: código-reverse, v2026-12-17, hash 9c1feba

## REQ-800 Toque com mola encolhe o filho [rascunho]

Fonte: código, `lib/src/motion/press_scale.dart:127`; teste `test/motion/press_scale_test.dart:21`.

Enquanto o dedo estiver sobre um Toque com mola habilitado, o sistema deve reduzir a escala do filho para a escala de toque do tema.

Quando o dedo for solto, o sistema deve devolver a escala do filho para 1,0.

[PENDENTE: a escala de toque do tema é 0,92 e a duração é 120 ms ao pressionar e 300 ms ao soltar; são esses os valores da regra?]

Cenários:
- escala de toque 0,92, filho em repouso: escala 1,0
- dedo pressionado: escala final 0,92
- dedo solto e animação terminada: escala final 1,0

## REQ-801 Escala própria do Toque com mola [rascunho]

Fonte: código, `lib/src/motion/press_scale.dart:127`; teste `test/motion/press_scale_test.dart:50`; crítica 2026-12-17, T7, em motion_touch.notes.txt.

Onde o parâmetro `scale` for informado e o estilo for `PressStyle.shrink`, o sistema deve usar esse valor no lugar da escala de toque do tema ao pressionar.

Onde o estilo for `PressStyle.squash`, o sistema deve ignorar `scale` e usar sempre largura 1,06 e altura 0,88 ao pressionar.

[PENDENTE: `scale` não é validado (aceita valor maior que 1,0 ou negativo); há limite aceito?]

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

[PENDENTE: se `scale` ou o estilo mudar com o dedo na tela, quando vale? (a) só no próximo toque; (b) na hora, animando; (c) na hora, sem animar]

Cenários:
- `scale` 0,9, estilo `shrink`, dedo pressionado: escala final 0,9
- `scale` 0,92 (igual ao tema), estilo `shrink`, dedo pressionado: escala final 0,92
- `scale` 0,5, estilo `shrink`, dedo pressionado: escala final 0,5
- `scale` 0,5, estilo `squash`, dedo pressionado: largura 1,06 e altura 0,88 (o `scale` é ignorado)

## REQ-802 Toque com mola desabilitado [rascunho]

Fonte: código, `lib/src/motion/press_scale.dart:133`; teste `test/motion/press_scale_test.dart:59`; crítica 2026-12-17, T9, em motion_touch.notes.txt.

Enquanto o Toque com mola estiver desabilitado, o sistema não deve alterar a escala do filho.

Enquanto o Toque com mola estiver desabilitado, o sistema não deve chamar `onTap` nem vibrar.

Se `enabled` virar falso com o dedo pressionado, então o sistema deve devolver a escala do filho para 1,0 com a mola de soltar, e o toque em curso não deve chamar `onTap` nem vibrar.

Cenários:
- `enabled` falso, toque no filho: escala final 1,0
- `enabled` falso, toque no filho: 0 chamadas de `onTap`
- `enabled` verdadeiro, toque no filho: 1 chamada de `onTap`
- dedo pressionado (escala 0,92), `enabled` vira falso, depois de a mola terminar: escala 1,0, 0 vibrações e 0 chamadas de `onTap`
- dedo pressionado, `enabled` vira falso e o dedo é solto: 0 vibrações e 0 chamadas de `onTap`

## REQ-803 Toque cancelado devolve a escala [rascunho]

Fonte: código, `lib/src/motion/press_scale.dart:87`; teste `test/motion/press_scale_test.dart:39`.

Quando o toque for cancelado com o dedo na tela, o sistema deve devolver a escala do filho para 1,0 sem chamar `onTap` e sem vibrar.

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

[PENDENTE: com dois dedos ou segurada longa, o que conta? (a) só o primeiro dedo; (b) a escala volta quando o último dedo sai; (c) o segundo dedo cancela]

Cenários:
- dedo pressionado, escala 0,92; toque cancelado: escala final 1,0
- toque cancelado: 0 chamadas de `onTap`
- toque cancelado com `haptic` ligado: 0 vibrações

## REQ-804 Vibração e `onTap` ao soltar [rascunho]

Fonte: código, `lib/src/motion/press_scale.dart:77,93`; teste `test/motion/press_scale_test.dart:84`; teste `test/motion/press_scale_test.dart:94`; crítica 2026-12-17, T2, em motion_touch.notes.txt.

Quando o dedo for solto sobre um Toque com mola habilitado, e o dedo não tiver passado de `kTouchSlop` (18 px lógicos) do ponto onde tocou em nenhum momento do toque, o sistema deve tocar `AppHaptic.tap` e depois chamar `onTap`, só ao soltar e nunca ao pressionar.

Se o dedo passar de `kTouchSlop` do ponto onde tocou em algum momento do toque, então o sistema não deve vibrar nem chamar `onTap`, mesmo que o dedo volte para perto do ponto de toque antes de soltar.

O sistema deve medir o afastamento pelo maior afastamento do toque, como no REQ-812.

O sistema deve vibrar por padrão: `haptic` tem o valor padrão verdadeiro.

[PENDENTE: a vibração vem antes do `onTap`; a ordem é a regra?]

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

Cenários:
- `onTap` definido e `haptic` ligado, 1 toque parado: 1 vibração e 1 chamada de `onTap`, ambas ao soltar
- `onTap` definido, dedo pressionado e ainda não solto: 0 vibrações e 0 chamadas de `onTap`
- `onTap` definido, 2 toques: 2 vibrações
- `onTap` definido, 0 toques: 0 vibrações
- `haptic` não informado, 1 toque parado: 1 vibração
- `onTap` definido, arrasto de 80 px: 0 vibrações e 0 chamadas de `onTap`
- `onTap` definido, arrasto de 17 px (logo abaixo de `kTouchSlop`): 1 vibração e 1 chamada de `onTap`
- `onTap` definido, arrasto de 18 px (no limite): 1 vibração e 1 chamada de `onTap`
- `onTap` definido, arrasto de 19 px (logo acima): 0 vibrações e 0 chamadas de `onTap`
- `onTap` definido, dedo foi a 30 px e voltou a 5 px antes de soltar: 0 vibrações e 0 chamadas de `onTap`

## REQ-805 Vibração quando o filho trata o toque [rascunho]

Fonte: código, `lib/src/motion/press_scale.dart:77`; teste `test/motion/press_scale_test.dart:94`; crítica 2026-12-17, T2, em motion_touch.notes.txt.

Quando o dedo for solto sobre um Toque com mola sem `onTap`, nas mesmas condições do REQ-804 (dedo sem passar de `kTouchSlop` em nenhum momento do toque), o sistema deve tocar `AppHaptic.tap`.

Se o dedo passar de `kTouchSlop` em algum momento do toque antes de ser solto, então o sistema não deve vibrar, mesmo que o dedo volte para perto antes de soltar.

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

[PENDENTE: o Toque com mola vibra ao soltar mesmo sem `onTap`, inclusive com o filho desabilitado (botão sem ação); o que vale? (a) vibra sempre, como hoje; (b) vibra só se o filho tiver ação; (c) o app informa por parâmetro]

Cenários:
- sem `onTap`, filho com botão, 1 toque parado: 1 vibração e 1 toque no filho
- sem `onTap`, arrasto de 80 px: 0 vibrações
- sem `onTap`, arrasto de 17 px (logo abaixo de `kTouchSlop`): 1 vibração
- sem `onTap`, arrasto de 18 px (no limite): 1 vibração
- sem `onTap`, arrasto de 19 px (logo acima): 0 vibrações
- sem `onTap`, dedo foi a 30 px e voltou a 5 px antes de soltar: 0 vibrações

## REQ-806 Vibração desligada [rascunho]

Fonte: código, `lib/src/motion/press_scale.dart:77`; teste `test/motion/press_scale_test.dart:115`.

Onde `haptic` for falso, o sistema não deve vibrar em toque algum do Toque com mola.

Cenários:
- `haptic` falso, 1 toque: 0 vibrações
- `haptic` falso, 2 toques: 0 vibrações
- `haptic` verdadeiro, 1 toque: 1 vibração

## REQ-807 Volta com mola [rascunho]

Fonte: código, `lib/src/motion/press_scale.dart:109-110`; teste `test/motion/press_scale_test.dart:125`.

Quando o dedo for solto, o sistema deve animar a escala de volta passando de 1,0 antes de assentar em 1,0.

[PENDENTE: a duração de 300 ms e a curva `pressRelease` do tema são a regra?]

[PENDENTE: um novo toque durante a volta com mola parte de onde? (a) da escala atual; (b) de 1,0; (c) espera a volta terminar]

Cenários:
- escala 0,92, dedo solto, amostra em 200 ms: pico maior que 1,0
- animação terminada: escala final 1,0
- dedo solto, 0 ms: escala 0,92

## REQ-808 Estilo achatar [rascunho]

Fonte: código, `lib/src/motion/press_scale.dart:112-127`; teste `test/motion/press_scale_test.dart:166`; teste `test/motion/press_scale_test.dart:182`; crítica 2026-12-17, T7, em motion_touch.notes.txt.

Onde o estilo for `PressStyle.squash`, o sistema deve achatar o filho para largura 1,06 e altura 0,88 enquanto o dedo estiver pressionado, sem reduzir a escala uniforme.

Onde o estilo for `PressStyle.squash`, o sistema deve ignorar o parâmetro `scale`: valem sempre largura 1,06 e altura 0,88.

Quando o dedo for solto no estilo `PressStyle.squash`, o sistema deve esticar a altura levemente antes de assentar em largura 1,0 e altura 1,0.

Cenários:
- estilo `squash`, dedo pressionado: largura 1,06, altura 0,88 e escala uniforme final 1,0
- estilo `squash` com `scale` 0,5, dedo pressionado: largura 1,06, altura 0,88 e escala uniforme final 1,0
- estilo `squash`, dedo solto, durante a volta: pico de altura maior que 1,0
- estilo `squash`, animação terminada: largura final 1,0 e altura final 1,0

## REQ-809 Toque com mola sem animação com reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/press_scale.dart:109`; teste `test/motion/press_scale_test.dart:213`; teste `test/motion/press_scale_test.dart:201`; crítica 2026-12-17, T1, em motion_touch.notes.txt; crítica 2026-12-17, T7, em motion_touch.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema deve mostrar na hora, ao pressionar, a escala de toque (a informada em `scale` ou, sem ela, 0,92 do tema) e 1,0 na hora ao soltar, sem animação, no estilo `PressStyle.shrink`.

Enquanto reduzir movimento estiver ligado, o sistema deve mostrar na hora, ao pressionar, largura 1,06 e altura 0,88, e largura 1,0 e altura 1,0 na hora ao soltar, no estilo `PressStyle.squash`.

Enquanto reduzir movimento estiver ligado, o sistema deve manter o toque e a vibração, porque reduzir movimento tira só a animação.

Quando reduzir movimento for ligado com o dedo pressionado, o sistema deve mostrar a escala de toque na hora, sem animar.

Cenários:
- reduzir movimento ligado, dedo pressionado: escala final 0,92 sem animação em andamento
- reduzir movimento ligado, `scale` 0,9, estilo `shrink`, dedo pressionado: escala final 0,9
- reduzir movimento ligado, dedo solto: escala final 1,0
- reduzir movimento ligado, estilo `squash`, dedo pressionado: largura 1,06 e altura 0,88
- reduzir movimento ligado, estilo `squash`, dedo solto: largura 1,0 e altura 1,0
- dedo pressionado há 60 ms (animação em curso), reduzir movimento é ligado: escala 0,92 na hora e 0 animações em andamento

## REQ-810 Confirmar segurando [rascunho]

Fonte: código, `lib/src/motion/hold_to_confirm.dart:52-67`; teste `test/motion/hold_to_confirm_test.dart:8`; crítica 2026-12-17, T4, em motion_touch.notes.txt; crítica 2026-12-17, T11, em motion_touch.notes.txt.

Quando o dedo ficar pressionado por toda a duração `hold` do tema (1600 ms), o sistema deve tocar `AppHaptic.success` e chamar `onConfirmed` uma vez.

Quando o dedo for pressionado, o sistema deve tocar `AppHaptic.tap` e começar a preencher o botão em linha reta.

Se o dedo for solto depois da confirmação, então o sistema não deve chamar `onConfirmed` de novo.

Enquanto o dedo continuar na tela depois da confirmação, o sistema deve manter o botão cheio.

Quando o dedo for solto depois da confirmação, o sistema deve esvaziar o botão em 150 ms.

Quando o dedo for pressionado de novo por toda a duração `hold` depois de uma confirmação, o sistema deve confirmar outra vez, tocando `AppHaptic.success` e chamando `onConfirmed`, com o preenchimento partindo de zero.

Se o dedo se mover além de `kTouchSlop` depois da confirmação, então o sistema deve esvaziar o botão em 150 ms e não deve chamar `onConfirmed` outra vez.

Quando o dedo for pressionado durante o esvaziamento, o sistema deve partir o preenchimento de zero e exigir 1600 ms de segurada para confirmar.

Se a tela sair no meio do preenchimento, então o sistema deve cancelar a confirmação sem chamar `onConfirmed`.

Enquanto houver mais de um dedo na tela, o sistema deve considerar só o primeiro dedo e ignorar os demais.

O sistema não deve travar o botão depois de confirmar; quem impede ação dupla é o app, passando `onConfirmed` nulo (REQ-814).

[PENDENTE: `hold` é 1600 ms; é a duração da regra?]

[PENDENTE: o doc diz que o preenchimento é linear, mas nenhum teste confere; é a regra?]

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

Cenários:
- dedo pressionado por 800 ms: 0 confirmações
- dedo pressionado por 1599 ms (logo abaixo de 1600 ms): 0 confirmações
- dedo pressionado por 1600 ms (no limite): 1 confirmação
- dedo pressionado por 1700 ms: 1 confirmação e vibrações lightImpact e mediumImpact, nessa ordem
- dedo pressionado por 1700 ms e solto: 1 confirmação no total
- dedo pressionado por 1600 ms e solto, depois pressionado de novo por 1600 ms: 2 confirmações no total
- dedo pressionado por 3200 ms sem soltar: 1 confirmação e preenchimento 1,0 (botão cheio)
- dedo pressionado por 3200 ms e solto: 1 confirmação e preenchimento 0 depois de 150 ms
- dedo pressionado por 1600 ms e solto, o app passa `onConfirmed` nulo, depois dedo pressionado por 1600 ms: 1 confirmação no total
- dedo pressionado por 1700 ms e movido 19 px: 1 confirmação no total e preenchimento 0 depois de 150 ms
- dedo solto aos 800 ms, novo toque 75 ms depois e mantido por 1599 ms: 0 confirmações e preenchimento partindo de 0
- dedo solto aos 800 ms, novo toque 75 ms depois e mantido por 1600 ms: 1 confirmação
- tela sai aos 800 ms: 0 confirmações e 0 animações em andamento
- primeiro dedo pressionado e segundo dedo pressionado aos 500 ms: confirma aos 1600 ms do primeiro dedo e o segundo dedo não reinicia o preenchimento

## REQ-811 Soltar antes do fim esvazia [rascunho]

Fonte: código, `lib/src/motion/hold_to_confirm.dart:70-79`; teste `test/motion/hold_to_confirm_test.dart:34`; teste `test/motion/hold_to_confirm_test.dart:53`; crítica 2026-12-17, T11, em motion_touch.notes.txt.

Se o dedo for solto antes de completar a duração `hold`, então o sistema deve esvaziar o botão em 150 ms e não deve chamar `onConfirmed`.

Se o dedo for solto antes do primeiro quadro de preenchimento, então o sistema deve parar sem animar o esvaziamento e sem chamar `onConfirmed`.

Se o toque for cancelado pelo sistema, ou o app for para o fundo, durante a segurada, então o sistema deve esvaziar o botão em 150 ms como ao soltar e não deve chamar `onConfirmed`.

[PENDENTE: o esvaziamento leva 150 ms (`fast`); é a regra?]

[PENDENTE: soltar antes do fim não vibra (o código não toca nada); é a regra?]

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

Cenários:
- dedo pressionado por 800 ms e solto: 0 confirmações
- dedo pressionado e solto sem passar tempo: 0 confirmações
- dedo pressionado por 1599 ms e solto: 0 confirmações
- toque cancelado pelo sistema aos 800 ms: 0 confirmações e preenchimento 0 depois de 150 ms
- app vai para o fundo aos 800 ms: 0 confirmações e preenchimento 0 depois de 150 ms

## REQ-812 Arrastar cancela a confirmação [rascunho]

Fonte: código, `lib/src/motion/hold_to_confirm.dart:82-89`; teste `test/motion/hold_to_confirm_test.dart:69`.

Se o dedo se mover além de `kTouchSlop` desde onde tocou, então o sistema deve cancelar o preenchimento e não deve chamar `onConfirmed`, mesmo que o dedo continue pressionado.

[PENDENTE: o limite é `kTouchSlop` (18 px lógicos); é a regra?]

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

[PENDENTE: se o dedo passar do limite e continuar na tela, o botão esvazia e não retoma? (a) esvazia em 150 ms e não retoma, como hoje; (b) esvazia na hora; (c) retoma ao voltar para dentro do limite]

Cenários:
- dedo pressionado e movido 40 px, depois 2000 ms: 0 confirmações
- dedo movido 17 px (logo abaixo do limite) e mantido 1700 ms: 1 confirmação
- dedo movido 18 px (no limite) e mantido 1700 ms: 1 confirmação
- dedo movido 19 px (logo acima) e mantido 1700 ms: 0 confirmações

## REQ-813 Confirmar sem segurar por leitor de tela [rascunho]

Fonte: código, `lib/src/motion/hold_to_confirm.dart:124-127`; teste `test/motion/hold_to_confirm_test.dart:90`.

Quando o leitor de tela acionar o toque do botão habilitado, o sistema deve tocar `AppHaptic.success` e chamar `onConfirmed` na hora, sem esperar a duração `hold`.

[PENDENTE: a confirmação por leitor de tela dispensa a espera de 1600 ms; é a regra?]

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

Cenários:
- leitor de tela aciona o toque, botão habilitado: 1 confirmação sem passar tempo
- leitor de tela aciona o toque, botão desabilitado: 0 confirmações
- leitor de tela aciona o toque 2 vezes: 2 confirmações

## REQ-814 Botão de segurar desabilitado [rascunho]

Fonte: código, `lib/src/motion/hold_to_confirm.dart:63-65,138-140`; teste `test/motion/hold_to_confirm_test.dart:106`; crítica 2026-12-17, T3, em motion_touch.notes.txt.

Enquanto `onConfirmed` for nulo, o sistema não deve preencher o botão, nem vibrar, nem confirmar, e deve mostrar o botão com a opacidade `AppOpacity.veil`.

Se `onConfirmed` virar nulo com o dedo pressionado, então o sistema deve cancelar na hora: esvaziar o botão em 150 ms, mostrar o estado desabilitado (`AppOpacity.veil`) e não confirmar, mesmo que o dedo continue na tela.

Se `onConfirmed` passar de nulo para definido com o dedo já na tela, então o sistema não deve começar a preencher até o dedo ser solto e pressionado de novo.

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

Cenários:
- `onConfirmed` nulo, dedo pressionado por 100 ms: 0 animações em andamento
- `onConfirmed` nulo, dedo pressionado por 1700 ms: 0 confirmações
- `onConfirmed` definido, dedo pressionado por 100 ms: 1 animação em andamento
- `onConfirmed` vira nulo aos 800 ms e o dedo continua até 2000 ms: 0 confirmações e preenchimento 0 depois de 150 ms
- `onConfirmed` nulo, passa a definido com o dedo já na tela, dedo mantido por 2000 ms: 0 confirmações
- `onConfirmed` passa a definido com o dedo já na tela, dedo solto e pressionado de novo por 1600 ms: 1 confirmação

## REQ-815 Segurar para confirmar com reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/hold_to_confirm.dart:66,77`; crítica 2026-12-17, T1, em motion_touch.notes.txt; crítica 2026-12-17, T12, em motion_touch.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema deve preencher o botão de forma visível e linear durante os mesmos 1600 ms e confirmar só ao fim deles, porque a duração `hold` é parte da função: mede o tempo que o dedo segura, e reduzir movimento tira só o esvaziamento animado.

Enquanto reduzir movimento estiver ligado, o sistema deve esvaziar o botão na hora ao soltar antes do fim.

Quando reduzir movimento for ligado no meio da segurada, o sistema deve manter a duração de 1600 ms contada desde o toque, sem mudar o momento da confirmação.

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

Cenários:
- reduzir movimento ligado, dedo por 800 ms: preenchimento 0,5 (metade) e 0 confirmações
- reduzir movimento ligado, dedo por 1599 ms: 0 confirmações
- reduzir movimento ligado, dedo por 1600 ms: 1 confirmação
- reduzir movimento ligado, dedo solto aos 800 ms: esvaziamento em 0 ms e 0 confirmações
- reduzir movimento ligado aos 800 ms com o dedo pressionado, dedo mantido até 1600 ms: 1 confirmação aos 1600 ms

## REQ-816 Inclinar ao toque [rascunho]

Fonte: código, `lib/src/motion/tilt_on_touch.dart:43-51,81-90`; teste `test/motion/tilt_on_touch_test.dart:20`; crítica 2026-12-17, T6, em motion_touch.notes.txt; crítica 2026-12-17, T10, em motion_touch.notes.txt; crítica 2026-12-17, T11, em motion_touch.notes.txt.

Enquanto o dedo estiver sobre o Toque inclinado, o sistema deve afundar a borda tocada: inclinar o filho em até 0,12 radiano por eixo, para longe de quem vê, no lado do dedo, nos eixos X e Y, com perspectiva 0,0015.

O sistema deve calcular a rotação em Y como (x / largura * 2 - 1) * 0,12, positiva com o dedo à direita e negativa com o dedo à esquerda, e a rotação em X como -(y / altura * 2 - 1) * 0,12, negativa com o dedo embaixo e positiva com o dedo em cima.

Se o dedo estiver fora do filho, então o sistema deve usar a inclinação simétrica limitada a 0,12 radiano, com o sinal do lado do dedo.

Quando o dedo for solto, o sistema deve devolver a inclinação a 0 com a mola `springBouncy` do tema.

Se o toque for cancelado pelo sistema, ou o widget for removido, então o sistema deve devolver a inclinação a 0 com a mola `springBouncy`, igual a soltar, e com o widget removido nada deve ficar pendente.

Enquanto houver mais de um dedo na tela, o sistema deve considerar só o primeiro dedo e ignorar os demais.

Enquanto o filho estiver em repouso, o sistema não deve envolver o filho em transformação.

[PENDENTE: 0,12 radiano (cerca de 7 graus) e perspectiva 0,0015 são os valores da regra?]

[PENDENTE: a mola `springBouncy` passa de 0 e balança; é a regra?]

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

[PENDENTE: filho com largura ou altura 0 no Toque inclinado: o que fazer? (a) fica parado, sem inclinar; (b) usa um limite mínimo; (c) é erro de desenvolvimento]

Cenários:
- filho de 100 px de largura, dedo em x = 50 px (centro): rotação em Y de 0,00 rad
- filho de 100 px de largura, dedo em x = 99 px (logo abaixo da borda): rotação em Y de 0,1176 rad
- filho de 100 px de largura, dedo em x = 100 px (na borda): rotação em Y de 0,12 rad
- filho de 100 px de largura, dedo em x = 101 px (logo acima da borda): rotação em Y de 0,12 rad
- filho de 100 px de largura, dedo em x = 0 px (borda esquerda): rotação em Y de -0,12 rad
- filho de 100 px de largura, dedo em x = -10 px (fora, à esquerda): rotação em Y de -0,12 rad
- filho de 200 px de altura, dedo em y = 100 px (centro): rotação em X de 0,00 rad
- filho de 200 px de altura, dedo em y = 200 px (borda de baixo): rotação em X de -0,12 rad
- filho de 200 px de altura, dedo em y = 0 px (borda de cima): rotação em X de 0,12 rad
- dedo solto, animação terminada: 0 animações em andamento
- dedo pressionado em x = 100 px, toque cancelado pelo sistema, animação terminada: rotação 0,00 rad e 0 animações em andamento
- dedo pressionado e widget removido: 0 animações em andamento e 0 pendências
- primeiro dedo em x = 100 px e segundo dedo em x = 0 px: rotação em Y de 0,12 rad

## REQ-817 Toque atravessa a inclinação [rascunho]

Fonte: código, `lib/src/motion/tilt_on_touch.dart:72-75`; teste `test/motion/tilt_on_touch_test.dart:33`.

Quando o dedo tocar o filho de um Toque inclinado, o sistema deve entregar o toque ao filho.

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

Cenários:
- filho com `onTap`, 1 toque: 1 chamada de `onTap`
- filho com `onTap`, 0 toques: 0 chamadas de `onTap`
- filho com `onTap`, 2 toques: 2 chamadas de `onTap`

## REQ-818 Inclinar ao toque com reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/tilt_on_touch.dart:44`; teste `test/motion/tilt_on_touch_test.dart:41`; crítica 2026-12-17, T1, em motion_touch.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema não deve inclinar o filho.

Quando reduzir movimento for ligado com o dedo na tela, o sistema deve levar a inclinação a 0 na hora, sem animar.

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

Cenários:
- reduzir movimento ligado, dedo pressionado: 0 transformações de inclinação
- reduzir movimento desligado, dedo pressionado: 1 transformação de inclinação
- reduzir movimento ligado, dedo solto: 0 transformações de inclinação
- dedo pressionado com inclinação de 0,12 rad, reduzir movimento é ligado: rotação 0,00 rad na hora e 0 transformações de inclinação

## REQ-819 Dica pulando em três rodadas [rascunho]

Fonte: código, `lib/src/motion/nudge_hint.dart:8-50`; teste `test/motion/nudge_hint_test.dart:17`; teste `test/motion/nudge_hint_test.dart:30`; crítica 2026-12-17, T5, em motion_touch.notes.txt.

Quando a Dica pulando for inserida com `active` verdadeiro, o sistema deve esperar 2500 ms e então dar uma rodada de 700 ms, composta de dois pulos de 350 ms cada.

O sistema deve dar o primeiro pulo com pico de 4,5 px e o segundo com pico de 1,5 px (amplitude base de 6 px, amortecida ao longo da rodada).

Enquanto a Dica pulando estiver ativa, o sistema deve repetir a rodada a cada 6 s, contados do início de uma rodada ao início da seguinte, num total de 3 rodadas.

Quando a terceira rodada terminar, o sistema deve parar a Dica pulando, 15200 ms depois da inserção.

[PENDENTE: 2500 ms de espera, 6 s de intervalo, 700 ms por rodada, 3 rodadas e 6 px de amplitude base são os valores da regra?]

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

[PENDENTE: se a Dica pulando for montada de novo (a tela volta), ela recomeça do zero? (a) sim, recomeça; (b) lembra durante a sessão e não repete; (c) o app decide por `active`]

Cenários:
- 1000 ms depois da inserção: elevação 0 px
- 2500 ms (no limite da espera): elevação 0 px
- 2675 ms (pico do 1º pulo da 1ª rodada): elevação 4,5 px
- 2850 ms (entre os dois pulos): elevação 0 px
- 3025 ms (pico do 2º pulo da 1ª rodada): elevação 1,5 px
- 5000 ms (entre rodadas): elevação 0 px
- 8500 ms (início da 2ª rodada, 6 s depois do início da 1ª): elevação 0 px
- 8675 ms (pico do 1º pulo da 2ª rodada): elevação 4,5 px
- 14675 ms (pico do 1º pulo da 3ª rodada, no máximo de rodadas): elevação 4,5 px
- 20675 ms (depois da 3ª rodada): elevação 0 px
- 15199 ms (logo abaixo do fim): elevação 0 px
- 15200 ms (no fim): 0 animações em andamento
- 15201 ms (logo acima do fim): 0 animações em andamento

## REQ-820 Dica pulando para no primeiro toque [rascunho]

Fonte: código, `lib/src/motion/nudge_hint.dart:98-99`; teste `test/motion/nudge_hint_test.dart:56`; crítica 2026-12-17, T8, em motion_touch.notes.txt.

Quando o dedo tocar a Dica pulando em qualquer momento (na espera, durante uma rodada ou no intervalo entre rodadas), o sistema deve parar a Dica pulando de vez, sem recomeçar.

[PENDENTE: o teste atual toca em 1000 ms, antes dos 2500 ms de espera; o toque durante uma rodada precisa de teste próprio?]

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

Cenários:
- toque em 2700 ms (durante a rodada): 0 animações em andamento e elevação 0 px
- toque em 1000 ms (na espera): 0 animações em andamento e elevação 0 px
- toque em 2499 ms (logo abaixo da espera): 0 animações em andamento
- toque em 5000 ms (no intervalo entre rodadas): 0 animações em andamento e nenhuma rodada depois

## REQ-821 Dica pulando inativa [rascunho]

Fonte: código, `lib/src/motion/nudge_hint.dart:79-82`; teste `test/motion/nudge_hint_test.dart:65`; crítica 2026-12-17, T13, em motion_touch.notes.txt.

Quando `active` mudar para falso, o sistema deve parar a Dica pulando.

Se `active` for falso na inserção e virar verdadeiro depois, e a Dica pulando nunca tiver sido parada antes, então o sistema deve começar a dica, com a espera de 2500 ms contada a partir da ativação.

Se a Dica pulando já tiver sido iniciada e parada, por toque ou por `active` falso, então o sistema não deve recomeçar quando `active` voltar a ser verdadeiro.

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

Cenários:
- `active` muda para falso: 0 animações em andamento
- `active` falso desde a inserção: 0 animações em andamento
- `active` falso na inserção e verdadeiro aos 4000 ms, aos 6499 ms: elevação 0 px
- `active` falso na inserção e verdadeiro aos 4000 ms, aos 6500 ms (2500 ms depois da ativação): elevação 0 px
- `active` falso na inserção e verdadeiro aos 4000 ms, aos 6675 ms: elevação 4,5 px
- `active` verdadeiro na inserção, falso aos 3000 ms e verdadeiro aos 4000 ms: 0 animações em andamento
- toque na dica aos 1000 ms, `active` falso e depois verdadeiro: 0 animações em andamento

## REQ-822 Dica pulando com reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/nudge_hint.dart:75`; teste `test/motion/nudge_hint_test.dart:75`; crítica 2026-12-17, T1, em motion_touch.notes.txt.

Enquanto reduzir movimento estiver ligado na inserção, o sistema não deve animar a Dica pulando.

Quando reduzir movimento for ligado com a Dica pulando na espera ou numa rodada, o sistema deve parar a dica na hora, com elevação 0 px.

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

[PENDENTE: se reduzir movimento for ligado e depois desligado com a dica já parada por ele, ela recomeça? (a) não recomeça; (b) recomeça a espera de 2500 ms]

Cenários:
- reduzir movimento ligado na inserção: 0 animações em andamento
- reduzir movimento desligado na inserção: 1 animação em andamento
- reduzir movimento ligado aos 2700 ms (durante a rodada): 0 animações em andamento e elevação 0 px
- reduzir movimento ligado aos 1000 ms (na espera): 0 animações em andamento e elevação 0 px

## REQ-823 Dica pulando preserva o filho [rascunho]

Fonte: código, `lib/src/motion/nudge_hint.dart:108`; teste `test/motion/nudge_hint_test.dart:44`.

Enquanto a Dica pulando estiver animando, o sistema não deve recriar o estado do filho.

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

Cenários:
- filho com contador de inicialização, 2700 ms e fim da animação: 1 inicialização
- filho com contador de inicialização, 0 ms: 1 inicialização
- filho com contador de inicialização, 15200 ms: 1 inicialização

## REQ-824 Mapa de vibrações do app [rascunho]

Fonte: código, `lib/src/motion/app_haptic.dart:26-32`; teste `test/motion/app_haptic_test.dart:17`; teste `test/motion/app_haptic_test.dart:35`.

Quando `AppHaptic.tap` tocar, o sistema deve fazer `HapticFeedback.lightImpact`.

Quando `AppHaptic.selection` tocar, o sistema deve fazer `HapticFeedback.selectionClick`.

Quando `AppHaptic.success` tocar, o sistema deve fazer `HapticFeedback.mediumImpact`.

Quando `AppHaptic.achievement` tocar, o sistema deve fazer `HapticFeedback.heavyImpact`.

Quando `AppHaptic.error` tocar, o sistema deve fazer `HapticFeedback.heavyImpact`.

[PENDENTE: `achievement` e `error` fazem a mesma vibração forte; é a regra?]

[PENDENTE: sem suporte a vibração no aparelho, `AppHaptic` falha em silêncio; e em rajada de toques há limite? (a) falha em silêncio e sem limite, como hoje; (b) falha em silêncio e com intervalo mínimo entre vibrações]

Cenários:
- `tap` tocado 1 vez: 1 chamada lightImpact
- `selection` tocado 1 vez: 1 chamada selectionClick
- `success` tocado 1 vez: 1 chamada mediumImpact
- `achievement` tocado 1 vez: 1 chamada heavyImpact
- `error` tocado 1 vez: 1 chamada heavyImpact

## REQ-825 Vibração com reduzir movimento [rascunho]

Fonte: código, `lib/src/motion/app_haptic.dart:26`.

Enquanto reduzir movimento estiver ligado, o sistema deve tocar a vibração de `AppHaptic` do mesmo jeito.

[PENDENTE: os cenários de limite deste requisito não saem de teste, só do código; os valores são a regra?]

[PENDENTE: sem vibração e sem animação (reduzir movimento ligado em aparelho sem vibração), o erro precisa de um sinal visual? (a) não, o app mostra a mensagem; (b) sim, um estado estático; (c) por parâmetro]

Cenários:
- reduzir movimento ligado, `tap` tocado 1 vez: 1 chamada lightImpact
- reduzir movimento desligado, `tap` tocado 1 vez: 1 chamada lightImpact
- reduzir movimento ligado, `tap` tocado 0 vezes: 0 chamadas

## REQ-826 Dica pulando removida da tela [rascunho]

Fonte: crítica 2026-12-17, T14, em motion_touch.notes.txt.

Se a Dica pulando for removida da tela durante a espera ou durante uma rodada, então o sistema deve cancelar tudo, sem animação em andamento e sem nada pendente.

Cenários:
- removida aos 1000 ms (na espera): 0 animações em andamento e 0 pendências
- removida aos 2700 ms (durante a rodada): 0 animações em andamento e 0 pendências
- removida aos 5000 ms (no intervalo): 0 animações em andamento e 0 pendências
