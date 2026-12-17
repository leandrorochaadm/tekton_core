# Movimento de entrada

Origem: código-reverse, v2026-12-17, hash 9c1feba

## REQ-850 Reveal: entrada com fade e subida, uma vez [rascunho]

Fonte: código, `lib/src/motion/reveal.dart:57-76`; teste `test/motion/reveal_test.dart:20`.

Quando um `Reveal` for inserido na tela, o sistema deve animar o filho de opacidade 0 até opacidade 1 e de uma posição abaixo do lugar até o lugar, uma única vez.

Se o pai reconstruir o `Reveal` já montado, então o sistema não deve reiniciar a entrada.

[PENDENTE: a duração padrão de 250 ms (`AppMotion.medium`, usada quando `duration` é nulo) é a regra ou um acidente?]

Cenários:
- `Reveal` com `Text('Total')`, logo ao montar: opacidade 0
- `Reveal` com `Text('Total')`, depois de a animação terminar: opacidade 1
- `Reveal` já terminado, reconstruído pelo pai: 0 animações rodando, mesma posição de antes
- `Reveal` sem animação terminada, reconstruído pelo pai: 1 única entrada, sem reinício

## REQ-851 Reveal: deslocamento inicial por offsetY [rascunho]

Fonte: código, `lib/src/motion/reveal.dart:105-108`; teste `test/motion/reveal_test.dart:33`; esclarecimento 2026-12-17, P2, em `motion_entrance.notes.txt`; crítica 2026-12-17, E4, em motion_entrance.notes.txt.

Quando um `Reveal` for inserido com `offsetY` de N pixels lógicos, o sistema deve posicionar o filho N pixels abaixo do lugar final no início e subi-lo até o lugar final.

[PENDENTE: o valor padrão de `offsetY` é 12 pixels lógicos (`reveal.dart:18`); é a regra?]

[PENDENTE: cenários sem teste, confirmar: nenhum teste cobre `offsetY` 0; é permitido? (cenário: `offsetY` 0)]

Quando um `Reveal` for inserido com `offsetY` negativo, o sistema deve posicionar o filho acima do lugar final no início e descê-lo até o lugar final, sem erro.
Enquanto durar o `delay` do `Reveal`, o sistema deve manter o filho `offsetY` pixels abaixo do lugar final (ou acima, se `offsetY` for negativo); a subida e o fade começam juntos, depois do `delay`.

Cenários:
- `offsetY` 20: posição inicial 20 px abaixo da final (diferença de 20 px)
- `offsetY` 20, depois de a animação terminar: deslocamento 0 px
- `offsetY` 0: deslocamento inicial 0 px
- `offsetY` -20: posição inicial 20 px acima da final (diferença de -20 px)
- `offsetY` -20, depois de a animação terminar: deslocamento 0 px
- `delay` 200 ms e `offsetY` 20, aos 199 ms: deslocamento 20 px e opacidade 0
- `delay` 200 ms e `offsetY` 20, aos 200 ms: deslocamento 20 px e opacidade 0
- `delay` 200 ms e `offsetY` 20, aos 210 ms: deslocamento menor que 20 px e opacidade maior que 0

## REQ-852 Reveal: atraso antes de aparecer [rascunho]

Fonte: código, `lib/src/motion/reveal.dart:64-75`; teste `test/motion/reveal_test.dart:41`; crítica 2026-12-17, E3, em motion_entrance.notes.txt; crítica 2026-12-17, E5, em motion_entrance.notes.txt.

Quando um `Reveal` for inserido com `delay` maior que zero, o sistema deve manter o filho com opacidade 0 durante o `delay` e só então iniciar o fade, dentro da mesma animação, sem temporizador separado.

[PENDENTE: o valor padrão de `delay` é 0 ms (`reveal.dart:17`); é a regra?]

[PENDENTE: cenários sem teste, confirmar: o limite exato de 200 ms não é testado; confirmar (cenário: `delay` 200 ms e `duration` 100 ms, aos 200 ms); nenhum teste amostra logo depois do atraso; confirmar (cenário: `delay` 200 ms e `duration` 100 ms, aos 210 ms)]
Se o `delay` do `Reveal` for negativo, então o sistema deve tratá-lo como 0 ms.

Se a `duration` do `Reveal` for 0 ms, então o sistema deve respeitar o `delay` com o filho em opacidade 0 e, ao fim dele, mostrá-lo direto em opacidade 1, sem fade.

Enquanto durar o `delay` do `Reveal`, o sistema deve manter o filho inerte: sem receber toque, sem receber foco e sem aparecer para o leitor de tela, até ele aparecer.

Cenários:
- `delay` 200 ms e `duration` 100 ms, aos 150 ms: opacidade 0
- `delay` 200 ms e `duration` 100 ms, aos 200 ms: opacidade 0
- `delay` 200 ms e `duration` 100 ms, aos 210 ms: opacidade maior que 0
- `delay` 200 ms e `duration` 100 ms, aos 310 ms: opacidade 1 e 0 animações rodando
- `delay` -50 ms e `duration` 100 ms, ao montar: opacidade 0 e a entrada começa na hora, como `delay` 0 ms
- `delay` 200 ms e `duration` 0 ms, aos 199 ms: opacidade 0
- `delay` 200 ms e `duration` 0 ms, aos 200 ms: opacidade 1
- `delay` 200 ms e `duration` 0 ms, aos 201 ms: opacidade 1
- `delay` 200 ms, aos 199 ms: toque no filho chega a 0 destinos e o filho tem 0 nós de semântica
- `delay` 200 ms, aos 201 ms: toque no filho chega ao filho e o filho tem 1 nó de semântica

## REQ-853 Reveal: id toca só na primeira vez da tela [rascunho]

Fonte: código, `lib/src/motion/reveal.dart:79-88`; teste `test/motion/reveal_test.dart:58` e `test/motion/reveal_test.dart:71`; esclarecimento 2026-12-17, P3, em `motion_entrance.notes.txt`; crítica 2026-12-17, E2, em motion_entrance.notes.txt.

Quando um `Reveal` com `id` for montado e o mesmo `id` já tiver tocado no `PageStorage` da tela, o sistema deve mostrar o filho no lugar, com opacidade 1 e sem animação.

Quando um `Reveal` sem `id` for montado de novo, o sistema deve repetir a entrada completa.

Se não houver `PageStorage` acima do `Reveal`, então o sistema deve animar a entrada em toda montagem, mesmo com `id`.

[PENDENTE: cenários sem teste, confirmar: nenhum teste cobre a ausência de `PageStorage`; é a regra? (cenário: `id` 'total' sem `PageStorage`, montado 2 vezes)]

Quando um `Reveal` com `id` iniciar a entrada, o sistema deve marcar o `id` como já tocado, sem esperar o fim da animação.

O sistema deve manter o registro do `id` enquanto a rota da tela existir: se a pessoa sair da tela e abri-la de novo, então a tela é nova e o `Reveal` anima outra vez.

Quando um `Reveal` com `id` for montado com reduzir movimento ligado, o sistema deve marcar o `id` como já tocado ao montar.

Se dois `Reveal` com o mesmo `id` estiverem na mesma tela, então o sistema deve mostrar o segundo sem animar, com opacidade 1.

Cenários:
- `id` 'total', montado a primeira vez: opacidade 0 ao montar e 1 ao terminar
- `id` 'total', removido e montado de novo: opacidade 1 e 0 animações rodando
- `id` 'total', removido aos 100 ms da primeira entrada e montado de novo: opacidade 1 e 0 animações rodando
- sem `id`, removido e montado de novo: opacidade 0 ao montar, depois 1 ao terminar
- `id` 'total' sem `PageStorage`, montado 2 vezes: opacidade 0 nas 2 montagens
- `id` 'total', rota fechada e aberta de novo: opacidade 0 ao montar e 1 ao terminar
- `id` 'total', montado com reduzir movimento ligado, depois reduzir movimento desligado e remontado: opacidade 1 e 0 animações rodando
- dois `Reveal` com `id` 'total' na mesma tela: o primeiro com opacidade 0 ao montar e o segundo com opacidade 1 e 0 animações rodando por ele

## REQ-854 Reveal: reduzir movimento mostra o filho no lugar [rascunho]

Fonte: código, `lib/src/motion/reveal.dart:60-63`; teste `test/motion/reveal_test.dart:82`; crítica 2026-12-17, E1, em motion_entrance.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema deve mostrar o filho do `Reveal` no lugar, com opacidade 1, ignorando o `delay`, porque o `delay` só existe para o movimento.

O sistema deve ler reduzir movimento a cada mudança da opção: quando ela for ligada com o `Reveal` no meio da entrada (inclusive durante o `delay`), o sistema deve levar o filho na hora ao lugar final, com opacidade 1 e deslocamento 0.

Cenários:
- `delay` 1 s com reduzir movimento ligado: opacidade 1 ao montar
- `delay` 1 s com reduzir movimento ligado: 0 animações rodando
- `delay` 0 ms com reduzir movimento ligado: opacidade 1 ao montar
- `delay` 0 ms e `offsetY` 20, aos 100 ms de 250 ms, reduzir movimento ligado nesse instante: opacidade 1, deslocamento 0 px e 0 animações rodando
- `delay` 1 s, aos 500 ms, reduzir movimento ligado nesse instante: opacidade 1 e 0 animações rodando

## REQ-855 DelayedReveal: aparece só depois da espera [rascunho]

Fonte: código, `lib/src/motion/delayed_reveal.dart:44-60`; teste `test/motion/delayed_reveal_test.dart:18`; crítica 2026-12-17, E5, em motion_entrance.notes.txt; crítica 2026-12-17, E9, em motion_entrance.notes.txt.

Quando um `DelayedReveal` for inserido, o sistema deve manter o filho com opacidade 0 durante `wait` e então fazê-lo aparecer com um fade de `AppMotion.fast`.

Se `wait` e o fade somarem zero, então o sistema deve mostrar o filho direto, sem `FadeTransition`.

[PENDENTE: a espera padrão é 300 ms (`delayed_reveal.dart:7`) e o fade é 150 ms (`AppMotion.fast`); são a regra?]

[PENDENTE: cenários sem teste, confirmar: nenhum teste amostra logo abaixo do limite de 300 ms; confirmar (cenário: `wait` padrão, aos 299 ms); limite exato não testado; confirmar (cenário: `wait` padrão, aos 300 ms); nenhum teste amostra logo acima do limite; confirmar (cenário: `wait` padrão, aos 301 ms); nenhum teste cobre `wait` 0 (cenário: `wait` 0 ms com reduzir movimento ligado)]
Enquanto durar o `wait` do `DelayedReveal`, o sistema deve manter o filho inerte: sem receber toque, sem receber foco e sem aparecer para o leitor de tela, até ele aparecer.

Se o `DelayedReveal` for removido da árvore durante o `wait` ou durante o fade, então o sistema deve cancelar a espera e o fade: o filho nunca aparece e não há erro nem exceção.

Cenários:
- `wait` padrão, aos 250 ms: opacidade 0
- `wait` padrão, depois de a animação terminar: opacidade 1
- `wait` padrão, aos 299 ms: opacidade 0
- `wait` padrão, aos 300 ms: opacidade 0
- `wait` padrão, aos 301 ms: opacidade maior que 0
- `wait` 0 ms com reduzir movimento ligado: 0 animações rodando e filho visível ao montar
- `wait` padrão, aos 299 ms: toque no filho chega a 0 destinos e o filho tem 0 nós de semântica
- `wait` padrão, removido aos 100 ms de 300 ms: 0 widgets com o filho e 0 exceções, também aos 400 ms
- `wait` padrão, removido aos 100 ms do fade (aos 400 ms): 0 widgets com o filho e 0 exceções, também aos 600 ms

## REQ-856 DelayedReveal: reduzir movimento espera e aparece de uma vez [rascunho]

Fonte: código, `lib/src/motion/delayed_reveal.dart:47-58`; teste `test/motion/delayed_reveal_test.dart:27`; crítica 2026-12-17, E1, em motion_entrance.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema deve manter o filho do `DelayedReveal` com opacidade 0 durante `wait` e mostrá-lo com opacidade 1 de uma vez ao fim de `wait`, sem fade, porque a espera é parte da função (o indicador não aparece se o carregamento terminar antes dela) e reduzir movimento tira só o fade.

O sistema deve ler reduzir movimento a cada mudança da opção: a espera `wait` é função e continua correndo; quando a opção for ligada durante o `wait`, o filho segue com opacidade 0 e aparece com opacidade 1 de uma vez ao fim dele; quando for ligada durante o fade, o filho vai na hora a opacidade 1.

Cenários:
- `wait` padrão, reduzir movimento ligado, aos 250 ms: opacidade 0
- `wait` padrão, reduzir movimento ligado, aos 310 ms: opacidade 1
- `wait` padrão, reduzir movimento ligado, aos 299 ms: opacidade 0
- `wait` padrão, reduzir movimento ligado aos 100 ms, aos 299 ms: opacidade 0
- `wait` padrão, reduzir movimento ligado aos 100 ms, aos 300 ms: opacidade 1 e 0 animações rodando
- `wait` padrão, reduzir movimento ligado aos 350 ms (no meio do fade de 300 a 450 ms): opacidade 1 na hora e 0 animações rodando

## REQ-857 PopIn: cresce além do tamanho e assenta em 1 [rascunho]

Fonte: código, `lib/src/motion/pop_in.dart:53-69`; teste `test/motion/pop_in_test.dart:11`; crítica 2026-12-17, E5, em motion_entrance.notes.txt.

Quando um `PopIn` for inserido, o sistema deve crescer o filho a partir de `alignment` e fazê-lo passar do tamanho final antes de assentar na escala 1, uma única vez.

[PENDENTE: a escala inicial é 0,8 (`pop_in.dart:7`), a duração é 600 ms (`AppMotion.pop`) e a opacidade chega a 1 em 40% do tempo (`pop_in.dart:10`); são a regra?]

[PENDENTE: o valor padrão de `alignment` é o centro (`Alignment.center`) e o de `delay` é 0 ms; são a regra?]

[PENDENTE: cenários sem teste, confirmar: nenhum teste cobre `delay`; confirmar (cenário: `PopIn` com `delay` 200 ms, aos 100 ms); limite exato não testado; confirmar (cenário: `PopIn` com `delay` 200 ms, aos 200 ms); logo acima do atraso não testado; confirmar (cenário: `PopIn` com `delay` 200 ms, aos 250 ms)]

Enquanto durar o `delay` do `PopIn`, o sistema deve manter o filho no estado inicial (escala 0,8 e opacidade 0), ocupando o seu espaço, e inerte: sem receber toque, sem receber foco e sem aparecer para o leitor de tela, até ele aparecer.

Cenários:
- `PopIn` com `Text('Selo')`, amostrado a cada 50 ms por 600 ms: pico de escala maior que 1,0
- `PopIn` com `Text('Selo')`, depois de a animação terminar: escala 1,0
- `PopIn` com `delay` 200 ms, aos 100 ms: escala 0,8
- `PopIn` com `delay` 200 ms, aos 200 ms: escala 0,8
- `PopIn` com `delay` 200 ms, aos 250 ms: escala maior que 0,8
- `PopIn` com `delay` 200 ms, aos 100 ms: opacidade 0, toque no filho chega a 0 destinos e espaço ocupado igual ao do filho

## REQ-858 PopIn: reduzir movimento mostra o filho no lugar [rascunho]

Fonte: código, `lib/src/motion/pop_in.dart:56` e `lib/src/motion/pop_in.dart:84`; teste `test/motion/pop_in_test.dart:30`; crítica 2026-12-17, E1, em motion_entrance.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema deve mostrar o filho do `PopIn` no lugar, sem escala e sem fade, ignorando o `delay`, porque o `delay` só existe para o movimento.

O sistema deve ler reduzir movimento a cada mudança da opção: quando ela for ligada com o `PopIn` no meio da entrada (inclusive durante o `delay`), o sistema deve levar o filho na hora ao lugar final, com escala 1 e opacidade 1.

Cenários:
- reduzir movimento ligado: 0 widgets `Transform` dentro de `PopIn`
- reduzir movimento ligado: 0 animações rodando ao montar
- reduzir movimento ligado, com `delay` 1 s: 0 animações rodando ao montar
- `PopIn` aos 200 ms de 600 ms, reduzir movimento ligado nesse instante: escala 1,0, opacidade 1 e 0 animações rodando
- `PopIn` com `delay` 1 s, aos 500 ms, reduzir movimento ligado nesse instante: escala 1,0, opacidade 1 e 0 animações rodando

## REQ-859 ExpandReveal: fechado sai da árvore [rascunho]

Fonte: código, `lib/src/motion/expand_reveal.dart:64-69`; teste `test/motion/expand_reveal_test.dart:22`.

Enquanto `expanded` for falso e a animação estiver totalmente fechada, o sistema deve remover o filho da árvore e ocupar altura 0.

Quando o `ExpandReveal` terminar de fechar, o sistema deve descartar o filho com todo o seu estado (texto digitado, por exemplo); quando `expanded` voltar a ser verdadeiro, o sistema deve criar o filho de novo, do zero. Quem precisa guardar algo do filho é o app, fora dele. O `TabSwitcher` faz o contrário: mantém o estado das abas (REQ-1131).

Se `expanded` voltar a ser verdadeiro antes de o fechamento terminar, então o sistema deve manter o mesmo filho, com o estado que ele tinha.

Cenários:
- `expanded` falso desde o início: 0 widgets com o texto 'Detalhes'
- `expanded` falso desde o início: altura 0
- `expanded` falso, durante o fechamento, aos 50 ms: 1 widget com o texto 'Detalhes' ainda na árvore
- filho com contador de inicialização, aberto, fechado e fechamento terminado, aberto de novo: 2 inicializações no total
- filho com contador de inicialização, aberto, fechado e reaberto aos 50 ms do fechamento: 1 inicialização no total

## REQ-860 ExpandReveal: abre e fecha com altura animada [rascunho]

Fonte: código, `lib/src/motion/expand_reveal.dart:46-55` e `lib/src/motion/expand_reveal.dart:70-74`; teste `test/motion/expand_reveal_test.dart:28`; crítica 2026-12-17, E6, em motion_entrance.notes.txt.

Quando `expanded` mudar de falso para verdadeiro, o sistema deve crescer a altura do filho de zero até a altura natural, com fade, a partir do topo.

Quando `expanded` mudar de verdadeiro para falso, o sistema deve reduzir a altura a zero, com fade e remover o filho da árvore ao terminar.

[PENDENTE: a abertura dura 250 ms (`AppMotion.medium`) e o fechamento 150 ms (`AppMotion.exit`); são a regra?]

Quando `expanded` mudar no meio do movimento (inclusive abrir, fechar e abrir rápido), o sistema deve partir da altura atual, sem salto, com duração proporcional ao que falta.

Se a altura do filho mudar com a seção aberta, então o sistema deve animar a altura até a nova altura.

Se a altura do filho mudar durante a abertura, então o sistema deve fazer o destino acompanhar a altura atual do filho.

Quando `expanded` mudar para falso com um campo do filho em foco, o sistema deve tirar o foco e fechar o teclado quando o filho sair da árvore.

Se o filho tiver altura 0, então o sistema deve abrir e fechar sem erro.

Cenários:
- filho de altura 120, abrindo, aos 50 ms: altura entre 0 e 120 (exclusive)
- filho de altura 120, abrindo, depois de terminar: altura 120
- filho de altura 120, fechando, aos 50 ms: altura menor que 120
- filho de altura 120, fechando, depois de terminar: 0 widgets com o texto 'Detalhes' e 0 exceções
- filho de altura 120, abrindo, invertido com o controlador em 0,5: altura no quadro da inversão igual à de antes e fechamento termina em 75 ms (150 ms vezes 0,5)
- filho de altura 120, aberto, fechado aos 0 ms e reaberto aos 50 ms: altura nunca salta para 0 nem para 120 entre os quadros
- filho de altura 120 aberto, passa a altura 200: depois de terminar, altura 200 e 0 exceções
- filho de altura 120, abrindo aos 50 ms, passa a altura 200: depois de terminar, altura 200
- campo de texto em foco dentro do filho, `expanded` falso, depois de terminar: 0 campos em foco e teclado fechado
- filho de altura 0: abre e fecha com 0 exceções

## REQ-861 ExpandReveal: nasce no estado pedido, sem animar [rascunho]

Fonte: código, `lib/src/motion/expand_reveal.dart:22-25`; teste `test/motion/expand_reveal_test.dart:47`.

Quando um `ExpandReveal` for montado com `expanded` verdadeiro, o sistema deve mostrar o filho com a altura natural, sem animação.

Cenários:
- `expanded` verdadeiro desde o início, filho de altura 120: altura 120
- `expanded` verdadeiro desde o início: 0 animações rodando

## REQ-862 ExpandReveal: reduzir movimento abre e fecha de uma vez [rascunho]

Fonte: código, `lib/src/motion/expand_reveal.dart:37-38`; teste `test/motion/expand_reveal_test.dart:55`; esclarecimento 2026-12-17, P1, em `motion_entrance.notes.txt`.

Enquanto reduzir movimento estiver ligado, o sistema deve abrir e fechar o `ExpandReveal` no mesmo quadro, sem animação intermediária.

O sistema deve ler reduzir movimento a cada mudança da opção, e não só na inserção: a próxima abertura ou fechamento já usa o valor novo.

Quando reduzir movimento for ligado com uma abertura ou um fechamento em curso, o sistema deve levar o `ExpandReveal` ao estado final na hora.

Cenários:
- reduzir movimento ligado, abrir filho de altura 120: altura 120 e 0 animações rodando
- reduzir movimento ligado, fechar: 0 widgets com o texto 'Detalhes' e 0 animações rodando
- abrindo (filho de altura 120) aos 50 ms, reduzir movimento ligado nesse instante: altura 120 e 0 animações rodando

## REQ-863 WordReveal: palavras entram uma depois da outra [rascunho]

Fonte: código, `lib/src/motion/word_reveal.dart:79-101`; teste `test/motion/word_reveal_test.dart:17`; crítica 2026-12-17, E5, em motion_entrance.notes.txt; crítica 2026-12-17, E7, em motion_entrance.notes.txt.

Quando um `WordReveal` for inserido com texto, o sistema deve dividir o texto em palavras por espaços em branco e fazer cada palavra aparecer com fade e subida, uma depois da anterior.

[PENDENTE: o intervalo entre palavras é 40 ms (`AppMotion.staggerInterval`) e cada palavra dura 250 ms (`AppMotion.medium`); são a regra?]

[PENDENTE: a subida inicial é 0,35 do tamanho da palavra (`word_reveal.dart:7`); é a regra?]

[PENDENTE: cenários sem teste, confirmar: nenhum teste cobre `delay`; confirmar (cenário: texto 'Você conseguiu hoje' com `delay` 100 ms, aos 99 ms); limite exato não testado; confirmar (cenário: texto 'Você conseguiu hoje' com `delay` 100 ms, aos 100 ms); logo acima do atraso não testado; confirmar (cenário: texto 'Você conseguiu hoje' com `delay` 100 ms, aos 101 ms)]

Se o texto do `WordReveal` for vazio ou só com espaços, então o sistema deve mostrar vazio, sem animar e sem nó de semântica.

O sistema deve aceitar texto de qualquer número de palavras, sem limite.

Enquanto durar o `delay` do `WordReveal`, o sistema deve manter as palavras no estado inicial (opacidade 0, ocupando o seu espaço) e sem receber toque nem foco; o nó único de semântica com o texto completo continua exposto (REQ-864).

Quando o `text` mudar, o sistema deve cumprir o `delay` de novo (REQ-866).

Cenários:
- texto 'Você conseguiu hoje', aos 60 ms: opacidade de 'hoje' 0, abaixo da de 'Você ', maior que 0
- texto 'Você conseguiu hoje', depois de terminar: opacidade de 'hoje' 1
- texto 'Você conseguiu hoje' com `delay` 100 ms, aos 99 ms: opacidade de 'Você ' 0
- texto 'Você conseguiu hoje' com `delay` 100 ms, aos 100 ms: opacidade de 'Você ' 0
- texto 'Você conseguiu hoje' com `delay` 100 ms, aos 101 ms: opacidade de 'Você ' maior que 0
- texto vazio, sem reduzir movimento: 0 animações rodando e 0 nós de semântica
- texto '   ' (3 espaços), sem reduzir movimento: 0 animações rodando e 0 nós de semântica
- texto de 120 palavras: 120 palavras animadas e 0 exceções

## REQ-864 WordReveal: leitor de tela lê o texto inteiro [rascunho]

Fonte: código, `lib/src/motion/word_reveal.dart:126-128`; teste `test/motion/word_reveal_test.dart:25`; crítica 2026-12-17, E7, em motion_entrance.notes.txt.

O sistema deve expor ao leitor de tela sempre um único nó com o texto completo (durante o `delay`, durante a animação e depois dela) e excluir as palavras individuais da semântica.

Cenários:
- texto 'Você conseguiu hoje': 1 nó de semântica com o rótulo 'Você conseguiu hoje'
- texto 'Você conseguiu hoje' com `delay` 100 ms, aos 50 ms: 1 nó de semântica com o rótulo 'Você conseguiu hoje'
- texto 'Você conseguiu hoje', depois de terminar: 1 nó de semântica com o rótulo 'Você conseguiu hoje'
- texto 'Você conseguiu hoje', reduzir movimento ligado: 1 nó de semântica com o rótulo 'Você conseguiu hoje'

## REQ-865 WordReveal: reduzir movimento mostra o texto simples [rascunho]

Fonte: código, `lib/src/motion/word_reveal.dart:83` e `lib/src/motion/word_reveal.dart:122-124`; teste `test/motion/word_reveal_test.dart:33` e `test/motion/word_reveal_test.dart:43`; esclarecimento 2026-12-17, P1, em `motion_entrance.notes.txt`; crítica 2026-12-17, E7, em motion_entrance.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema deve mostrar o texto inteiro num único `Text`, sem animação e ignorando o `delay`.

O sistema deve ler reduzir movimento na inserção e a cada mudança da opção: ao ligar a opção no meio de uma entrada, o sistema deve mostrar o texto inteiro na hora, e o texto novo seguinte já aparece simples.

Enquanto reduzir movimento estiver ligado, o sistema deve mostrar o texto original, sem normalizar espaços nem quebras de linha.

O sistema deve alinhar o texto do `WordReveal` do mesmo modo animado e reduzido: `WrapAlignment.start` e os `space*` = início, `WrapAlignment.end` = fim, `WrapAlignment.center` = centro.

Se o texto for vazio ou só com espaços e reduzir movimento estiver ligado, então o sistema deve mostrar vazio e sem nó de semântica, como na entrada animada.

Cenários:
- texto 'Você conseguiu hoje', reduzir movimento ligado: 1 widget `Text` com o texto inteiro e 0 animações rodando
- texto 'Você conseguiu hoje' aos 100 ms, reduzir movimento ligado nesse instante: 1 widget `Text` com o texto inteiro e 0 animações rodando
- reduzir movimento ligado e `alignment` centro: 1 widget `Text` com `textAlign` centro
- texto vazio, reduzir movimento ligado: 0 widgets `Text` com caracteres e 0 nós de semântica
- texto 'Olá   Maria\nbom dia', reduzir movimento ligado: 1 widget `Text` com exatamente o texto 'Olá   Maria\nbom dia'
- `alignment` `start`, `end`, `center` e `spaceBetween`, animado ou reduzido: alinhamento início, fim, centro e início


## REQ-866 WordReveal: texto novo reinicia a entrada [rascunho]

Fonte: código, `lib/src/motion/word_reveal.dart:65-68`; teste `test/motion/word_reveal_test.dart:57`; crítica 2026-12-17, E7, em motion_entrance.notes.txt.

Quando o `text` de um `WordReveal` mudar, o sistema deve recriar as animações, levar todas as palavras (inclusive as que já estavam na tela) a opacidade 0, tocar a entrada de novo e cumprir o `delay` de novo, sem erro.

[PENDENTE: cenários sem teste, confirmar: nenhum teste cobre texto igual; confirmar (cenário: texto 'Olá' trocado por 'Olá' (igual))]

Cenários:
- texto 'Olá' trocado por 'Olá, Maria', aos 30 ms: opacidade de 'Maria' menor que 1 e 0 exceções
- texto 'Olá' trocado por 'Olá, Maria', depois de terminar: opacidade de 'Maria' 1
- texto 'Olá' trocado por 'Olá' (igual): 0 animações novas
- texto 'Olá' trocado por 'Olá, Maria' com `delay` 100 ms, aos 99 ms depois da troca: opacidade de 'Olá,' 0
- texto 'Olá' trocado por 'Olá, Maria' com `delay` 100 ms, aos 101 ms depois da troca: opacidade de 'Olá,' maior que 0

## REQ-867 KenBurns: zoom lento uma vez, mantido no fim [rascunho]

Fonte: código, `lib/src/motion/ken_burns.dart:50-55` e `lib/src/motion/ken_burns.dart:64-76`; teste `test/motion/ken_burns_test.dart:18`; crítica 2026-12-17, E8, em motion_entrance.notes.txt.

Quando um `KenBurns` for inserido, o sistema deve ampliar o filho de escala 1 até a escala 1,08 a partir do ponto `focus`, uma única vez, cortando o excesso na caixa do widget, e manter a escala 1,08 no fim.

[PENDENTE: a passada dura 4 vezes `AppMotion.ambient` (9,6 s) e a escala final é 1,08 (`ken_burns.dart:7`); são a regra?]

[PENDENTE: o valor padrão de `focus` é o centro (`Alignment.center`); é a regra?]

[PENDENTE: cenários sem teste, confirmar: nenhum teste confirma a duração de 9,6 s; confirmar (cenário: caixa de 200 por 100 px, aos 9,6 s)]

O sistema deve iniciar o relógio do zoom ao inserir o `KenBurns`, sem esperar a imagem carregar.

Quando o filho do `KenBurns` for trocado depois do zoom, o sistema não deve reiniciar o zoom: o filho novo já nasce na escala 1,08.

Cenários:
- caixa de 200 por 100 px com `Placeholder`, ao montar: escala 1,0
- caixa de 200 por 100 px com `Placeholder`, aos 4 s: escala maior que 1,0
- caixa de 200 por 100 px com `Placeholder`, depois de terminar: escala 1,08
- caixa de 200 por 100 px, aos 9,6 s: escala 1,08
- imagem que carrega aos 3 s, aos 4 s: escala maior que 1,0 (o relógio começou ao inserir)
- zoom terminado, filho trocado: escala 1,08 e 0 animações rodando

## REQ-868 KenBurns: reduzir movimento mantém a foto parada [rascunho]

Fonte: código, `lib/src/motion/ken_burns.dart:52`; teste `test/motion/ken_burns_test.dart:35`; crítica 2026-12-17, E1, em motion_entrance.notes.txt; crítica 2026-12-17, E8, em motion_entrance.notes.txt.

Enquanto reduzir movimento estiver ligado, o sistema deve manter o filho do `KenBurns` na escala 1, sem animação.

O sistema deve ler reduzir movimento a cada mudança da opção: quando ela for ligada com o zoom em curso, o sistema deve levar o filho na hora à escala 1,0, o estado do modo reduzido.

A escala 1,0 com reduzir movimento é exceção deliberada ao "estado final" do glossário: o zoom é o movimento, e sem ele a foto fica no enquadramento original.

Cenários:
- caixa de 200 por 100 px com `Placeholder`, reduzir movimento ligado: escala 1,0
- caixa de 200 por 100 px com `Placeholder`, reduzir movimento ligado: 0 animações rodando
- caixa de 200 por 100 px, aos 4 s, reduzir movimento ligado nesse instante: escala 1,0 e 0 animações rodando

## REQ-869 Entrada repete a cada montagem [rascunho]

Fonte: crítica 2026-12-17, E10, em motion_entrance.notes.txt.

Quando um `PopIn`, `WordReveal`, `KenBurns`, `DelayedReveal` ou `Reveal` sem `id` for recriado do zero (item de lista que volta ao rolar, chave nova), o sistema deve repetir a entrada completa, com `delay`, `wait` e duração.

O sistema não deve guardar se a entrada já tocou nesses widgets; quem não quer repetir guarda a informação no app (o `Reveal` com `id` é o caso que guarda, REQ-853).

Cenários:
- `PopIn` removido e montado de novo: escala 0,8 ao montar e 1,0 ao terminar
- `WordReveal` com 'Olá', removido e montado de novo: opacidade de 'Olá' 0 ao montar e 1 ao terminar
- `KenBurns` removido e montado de novo: escala 1,0 ao montar e 1,08 ao terminar
- `DelayedReveal` com `wait` padrão, removido e montado de novo: opacidade 0 aos 299 ms e 1 ao terminar
- `Reveal` sem `id`, item de lista que sai e volta ao rolar: opacidade 0 ao remontar e 1 ao terminar

## REQ-870 Parâmetro alterado depois de montado vale só na próxima montagem [rascunho]

Fonte: crítica 2026-12-17, E11, em motion_entrance.notes.txt.

Se `offsetY`, `delay`, `duration`, `wait`, `focus`, `style`, `alignment` ou `id` mudar depois de o widget montado, então o sistema deve manter a animação em curso como está e usar o valor novo só na próxima montagem.

O `text` do `WordReveal` (REQ-866) e o `expanded` do `ExpandReveal` (REQ-860) são as exceções: reagem na hora.

Cenários:
- `Reveal` com `offsetY` 12 passa a 40 aos 100 ms: posição inicial já usada não muda e o fim fica em deslocamento 0 px
- `Reveal` com `offsetY` 12 passa a 40, removido e montado de novo: posição inicial 40 px abaixo
- `Reveal` com `delay` 200 ms passa a 500 ms aos 100 ms: a entrada começa aos 200 ms
- `DelayedReveal` com `wait` 300 ms passa a 800 ms aos 100 ms: o filho aparece aos 300 ms
- `WordReveal` com `alignment` `start` passa a `end` com a animação em curso: alinhamento início até a próxima montagem
- `WordReveal` com texto 'Olá' passa a 'Olá, Maria': reinicia a entrada (exceção)
- `ExpandReveal` com `expanded` falso passa a verdadeiro: abre (exceção)
