# Progresso, contagem e carregamento

Origem: código-reverse, v2026-12-17, hash 9c1feba

## REQ-1050 Valor da barra de progresso limitado de 0 a 1 [rascunho]

Fonte: código, lib/src/motion/animated_progress_bar.dart:42; teste test/motion/animated_progress_bar_test.dart:40; crítica 2026-12-17, P4, em motion_progress.notes.txt

Quando o app informar um valor à `AnimatedProgressBar`, o sistema deve desenhar o preenchimento com o valor limitado ao intervalo de 0 a 1.

Se o valor for menor que 0, então o sistema deve desenhar só o trilho, sem preenchimento.

Se o valor for maior que 1, então o sistema deve desenhar o trilho todo preenchido.

Se o valor não for um número (NaN) ou for infinito negativo, então o sistema deve tratá-lo como 0 e desenhar só o trilho.

Se o valor for infinito positivo, então o sistema deve tratá-lo como 1 e desenhar o trilho todo preenchido.


[PENDENTE: valor positivo muito pequeno (0,001) deixa o preenchimento da barra com largura real, quase invisível, ou com um tamanho mínimo visível? Largura real / Tamanho mínimo visível / O app decide]
Cenários:
- valor -1: preenchimento 0% da largura
- valor -0,01: preenchimento 0% da largura
- valor 0: preenchimento 0% da largura, só o trilho
- valor 0,01: preenchimento 1% da largura
- valor 0,99: preenchimento 99% da largura
- valor 1: preenchimento 100% da largura
- valor 1,01: preenchimento 100% da largura
- valor 1,7: preenchimento 100% da largura
- valor 0 dividido por 0 (NaN): preenchimento 0% da largura, anuncia 0%
- valor infinito negativo: preenchimento 0% da largura, anuncia 0%
- valor infinito positivo: preenchimento 100% da largura, anuncia 100%

## REQ-1051 Animação da barra até o novo valor [rascunho]

Fonte: código, lib/src/motion/animated_progress_bar.dart:56-58; teste test/motion/animated_progress_bar_test.dart:24; crítica 2026-12-17, P5, P6 e P11, em motion_progress.notes.txt

Quando o valor da `AnimatedProgressBar` mudar, o sistema deve animar o preenchimento do valor atual até o novo valor.

Quando a barra for exibida pela primeira vez, o sistema deve desenhar o valor informado sem animar.

Onde o app informar uma duração, o sistema deve usar essa duração no lugar da padrão.

Se o valor mudar no meio de uma animação, então o sistema deve iniciar a nova animação a partir do valor já desenhado naquele instante, sem salto.

Se a duração informada for zero, então o sistema deve desenhar o novo valor na hora, sem animação.

Se a duração informada for negativa, então o sistema deve tratá-la como zero.

Quando a barra for criada de novo do zero (por exemplo, o item de lista que volta ao rolar), o sistema deve tratar como primeira exibição e desenhar o valor informado sem animar; quem não quer essa repetição guarda a informação no app.

[PENDENTE: a duração padrão de 250 ms (`AppMotion.medium`) e a curva `AppMotion.emphasized` são a regra? Sim / Não, o valor certo é outro]


[PENDENTE: as durações e curvas da barra (250 ms, `emphasized`, duração configurável), do anel (400 ms, `move`, sem duração) e da contagem (400 ms, `emphasized`, com duração) devem ser padronizadas? Padronizar todas / Manter por widget]
Cenários:
- barra criada com valor 0,2: desenha 0,2 e não há animação em andamento
- valor muda de 0,2 para 0,8: após 40 ms o valor desenhado fica entre 0,2 e 0,8
- valor muda de 0,2 para 0,8: ao fim da animação o valor desenhado é 0,8
- barra com altura 6 e largura de 300: tamanho 300 por 6
- valor muda de 0,2 para 0,8 e, aos 100 ms, volta para 0,3: logo após a mudança o valor desenhado é o do quadro anterior (maior que 0,2 e menor que 0,8), sem salto; ao fim da nova animação o valor desenhado é 0,3
- duração 0 ms, valor muda de 0,2 para 0,8: 0 animações em andamento, valor desenhado 0,8
- duração -50 ms, valor muda de 0,2 para 0,8: 0 animações em andamento, valor desenhado 0,8
- duração 1 ms, valor muda de 0,2 para 0,8: ao fim da animação o valor desenhado é 0,8
- item de lista com barra de valor 0,6 sai da tela e volta ao rolar: a barra criada de novo desenha 0,6 e 0 animações em andamento

## REQ-1052 Barra sem animação com reduzir movimento [rascunho]

Fonte: código, lib/src/motion/animated_progress_bar.dart:56; teste test/motion/animated_progress_bar_test.dart:66; crítica 2026-12-17, P1, em motion_progress.notes.txt

Enquanto reduzir movimento estiver ligado, o sistema deve desenhar a `AnimatedProgressBar` no novo valor na hora, sem animação.

O sistema deve ler reduzir movimento a cada reconstrução, e não só na primeira exibição.

Quando reduzir movimento for ligado no meio de uma animação da barra, o sistema deve desenhar na hora o valor final, sem terminar a animação.

Cenários:
- reduzir movimento ligado, valor muda de 0,2 para 0,9: 0 animações em andamento, valor desenhado 0,9
- barra animando de 0,2 para 0,8 e, aos 100 ms, reduzir movimento é ligado: preenchimento 0,8 e 0 animações em andamento

## REQ-1053 Leitura da barra por leitor de tela [rascunho]

Fonte: código, lib/src/motion/animated_progress_bar.dart:43-45; teste test/motion/animated_progress_bar_test.dart:48; crítica 2026-12-17, P12, em motion_progress.notes.txt

Quando um leitor de tela ler a `AnimatedProgressBar`, o sistema deve anunciar o rótulo informado e o percentual do valor final informado, limitado ao intervalo de 0 a 1 e arredondado para o inteiro mais próximo, e não o valor desenhado no quadro da animação.

Se o app não informar rótulo, então o sistema deve anunciar só o percentual.

Cenários:
- valor 0,456 com rótulo "Meta do mês": anuncia "Meta do mês" e 46%
- valor 0,454: anuncia 45%
- valor 0,455: anuncia 46%
- valor 0,456: anuncia 46%
- valor 1,7 limitado a 1: anuncia 100%
- valor 0,996: anuncia 100%
- valor 0,994: anuncia 99%
- valor muda de 0,2 para 0,996 e aos 100 ms o preenchimento desenhado está entre 0,2 e 0,996: anuncia 100%

## REQ-1054 Preenchimento da barra no sentido da leitura [rascunho]

Fonte: código, lib/src/motion/animated_progress_bar.dart:92-93; teste test/motion/animated_progress_bar_test.dart:58.

Enquanto o texto da tela for da direita para a esquerda, o sistema deve preencher a `AnimatedProgressBar` a partir da borda direita.

Enquanto o texto da tela for da esquerda para a direita, o sistema deve preencher a `AnimatedProgressBar` a partir da borda esquerda.

[PENDENTE: nenhum teste confere o lado do preenchimento (o teste só confirma que desenhar da direita para a esquerda não dá erro); o lado é a regra? Sim / Não]

Cenários:
- largura 300, valor 0,5, esquerda para a direita: preenchimento de 150 de largura, começando em 0
- largura 300, valor 0,5, direita para a esquerda: preenchimento de 150 de largura, começando em 150
- largura 300, valor 0, direita para a esquerda: 0 de preenchimento

## REQ-1055 Valor do anel de progresso limitado de 0 a 1 [rascunho]

Fonte: código, lib/src/motion/animated_progress_ring.dart:40; teste test/motion/animated_progress_ring_test.dart:24; crítica 2026-12-17, P4, em motion_progress.notes.txt

Quando o app informar um valor ao `AnimatedProgressRing`, o sistema deve desenhar o arco de preenchimento com o valor limitado ao intervalo de 0 a 1.

Se o valor for 0 ou menor, então o sistema deve desenhar só o trilho do anel.

Se o valor não for um número (NaN) ou for infinito negativo, então o sistema deve tratá-lo como 0 e desenhar só o trilho.

Se o valor for infinito positivo, então o sistema deve tratá-lo como 1 e desenhar o círculo todo preenchido.

[PENDENTE: nenhum teste cobre valor fora de 0 a 1 no anel; limitar a 0 e a 1, como na barra, é a regra? Sim / Não]


[PENDENTE: valor positivo muito pequeno (0,001) no anel desenha arco real, quase invisível, ou um arco mínimo visível? Arco real / Arco mínimo visível / O app decide]
Cenários:
- valor -0,01: arco de preenchimento 0% do círculo, só o trilho
- valor 0: arco de preenchimento 0% do círculo, só o trilho
- valor 0,01: arco de preenchimento 1% do círculo
- valor 0,99: arco de preenchimento 99% do círculo
- valor 1: arco de preenchimento 100% do círculo
- valor 1,01: arco de preenchimento 100% do círculo
- valor 0 dividido por 0 (NaN): arco 0% do círculo, anuncia 0%
- valor infinito negativo: arco 0% do círculo, anuncia 0%
- valor infinito positivo: arco 100% do círculo, anuncia 100%

## REQ-1056 Animação do anel até o novo valor [rascunho]

Fonte: código, lib/src/motion/animated_progress_ring.dart:46-48; teste test/motion/animated_progress_ring_test.dart:8; crítica 2026-12-17, P5 e P6, em motion_progress.notes.txt

Quando o valor do `AnimatedProgressRing` mudar, o sistema deve animar o arco do valor atual até o novo valor.

O sistema deve manter o conteúdo central informado centralizado no anel.

Se o valor mudar no meio de uma animação, então o sistema deve iniciar a nova animação a partir do arco já desenhado naquele instante, sem salto.

Se a duração do movimento do tema for zero, então o sistema deve desenhar o novo valor na hora, sem animação; se for negativa, então o sistema deve tratá-la como zero.

[PENDENTE: a duração de 400 ms (`AppMotion.slow`) e a curva `AppMotion.move`, sem parâmetro para trocar a duração, são a regra? Sim / Não, o valor certo é outro]


[PENDENTE: se o conteúdo central for maior que o anel (fonte a 200%), o conteúdo encolhe, o anel cresce ou o app responde por isso? Conteúdo encolhe / Anel cresce / O app responde]
Cenários:
- anel criado com valor 0,2 e texto "2/10": 0 animações em andamento
- valor muda de 0,2 para 0,8 e texto para "8/10": após 100 ms há 1 animação em andamento
- valor muda de 0,2 para 0,8: ao fim da animação, o texto "8/10" aparece 1 vez
- tamanho não informado: o anel mede 112 por 112
- valor muda de 0,2 para 0,8 e, aos 100 ms, volta para 0,3: logo após a mudança o arco desenhado é o do quadro anterior (maior que 20% e menor que 80% do círculo), sem salto; ao fim da nova animação o arco é 30% do círculo
- duração do movimento do tema 0 ms, valor muda de 0,2 para 0,8: 0 animações em andamento, arco de 80% do círculo
- duração do movimento do tema -50 ms, valor muda de 0,2 para 0,8: 0 animações em andamento, arco de 80% do círculo

## REQ-1057 Anel sem animação com reduzir movimento [rascunho]

Fonte: código, lib/src/motion/animated_progress_ring.dart:47; teste test/motion/animated_progress_ring_test.dart:38; crítica 2026-12-17, P1, em motion_progress.notes.txt

Enquanto reduzir movimento estiver ligado, o sistema deve desenhar o `AnimatedProgressRing` no novo valor na hora, sem animação.

O sistema deve ler reduzir movimento a cada reconstrução, e não só na primeira exibição.

Quando reduzir movimento for ligado no meio de uma animação do anel, o sistema deve desenhar na hora o arco do valor final, sem terminar a animação.

Cenários:
- reduzir movimento ligado, valor muda de 0,2 para 0,8: 0 animações em andamento, arco de 80% do círculo
- anel animando de 0,2 para 0,8 e, aos 100 ms, reduzir movimento é ligado: arco de 80% do círculo e 0 animações em andamento

## REQ-1058 Leitura do anel por leitor de tela [rascunho]

Fonte: código, lib/src/motion/animated_progress_ring.dart:41-44; teste test/motion/animated_progress_ring_test.dart:24; crítica 2026-12-17, P8 e P12, em motion_progress.notes.txt

Quando um leitor de tela ler o `AnimatedProgressRing`, o sistema deve anunciar o rótulo informado e o percentual do valor final informado, limitado ao intervalo de 0 a 1 e arredondado para o inteiro mais próximo, e não o valor desenhado no quadro da animação.

Se o app não informar rótulo, então o sistema deve anunciar só o percentual.

Cenários:
- valor 0,5 com rótulo "Meta do dia": anuncia "Meta do dia" e 50%
- valor 0,504: anuncia 50%
- valor 0,505: anuncia 51%
- valor 1,5 limitado a 1: anuncia 100%
- valor 0,996: anuncia 100%
- valor 0,994: anuncia 99%
- valor sem rótulo 0,5: anuncia só 50%
- valor muda de 0,2 para 0,996 e aos 100 ms o arco desenhado está entre 20% e 99,6%: anuncia 100%

## REQ-1059 Cor do anel pelo tom [rascunho]

Fonte: código, lib/src/motion/animated_progress_ring.dart:19-20,39,50-52.

O sistema deve desenhar o trilho do `AnimatedProgressRing` na cor de fundo do tom e o arco na cor de destaque do tom, tirando as duas do tema.

Onde o app não informar o tom, o sistema deve usar o tom de sucesso.

[PENDENTE: nenhum teste confere as cores do anel; trilho no fundo do tom e arco no destaque do tom, com tom de sucesso por padrão, é a regra? Sim / Não]

Cenários:
- tom não informado: 1 anel com as cores do tom de sucesso
- tom de perigo: 1 anel com as cores do tom de perigo

## REQ-1060 Primeira exibição da contagem [rascunho]

Fonte: código, lib/src/motion/animated_count.dart:68; teste test/motion/animated_count_test.dart:19; crítica 2026-12-17, P11, em motion_progress.notes.txt

Quando o `AnimatedCount` for exibido pela primeira vez sem valor inicial, o sistema deve mostrar o valor na hora, sem animar.

Quando o `AnimatedCount` for exibido pela primeira vez com valor inicial diferente do valor, o sistema deve contar do valor inicial até o valor.

Se o app mudar o valor inicial depois da primeira exibição, então o sistema deve ignorar o novo valor inicial e contar a partir do número mostrado.

Quando o `AnimatedCount` for criado de novo do zero (por exemplo, o item de lista que volta ao rolar) com valor inicial diferente do valor, o sistema deve repetir a contagem e chamar o aviso de fim de novo; quem não quer essa repetição guarda a informação no app.

Cenários:
- valor 10 sem valor inicial: mostra "R$ 10", 0 animações em andamento
- valor 30 com valor inicial 0: mostra "R$ 0" e anima; após 80 ms o número fica entre 0 e 30; ao fim mostra "R$ 30"
- valor 30 já exibido, depois valor 40 com valor inicial 0: após 20 ms o número mostrado é 30 ou mais; ao fim mostra "R$ 40"
- valor 30 com valor inicial 30: mostra "R$ 30", 0 animações em andamento
- item de lista com valor 30 e valor inicial 0 conta até "R$ 30" (1 aviso de fim), sai da tela e volta ao rolar: o widget criado de novo mostra "R$ 0", conta de novo até "R$ 30" e o aviso de fim soma 2 chamadas

## REQ-1061 Contagem de inteiros e de decimais [rascunho]

Fonte: código, lib/src/motion/animated_count.dart:62,76; teste test/motion/animated_count_test.dart:27; teste test/motion/animated_count_test.dart:40; crítica 2026-12-17, P4 e P7, em motion_progress.notes.txt

Enquanto o valor do `AnimatedCount` for inteiro, o sistema deve passar ao formatador só números inteiros, arredondados para o mais próximo, durante a contagem.

Enquanto o valor do `AnimatedCount` for decimal, o sistema deve passar ao formatador o número decimal da contagem, sem arredondar.

Se o valor inicial e o valor tiverem tipos diferentes (um inteiro e o outro decimal), então só o valor final deve definir se o formatador recebe inteiros ou decimais.

Se o valor do `AnimatedCount` não for finito (NaN ou infinito), então o sistema deve tratá-lo como 0.


[PENDENTE: com valor negativo ou passando pelo zero, o sistema nunca mostra "-0" ou entrega o número ao formatador do app como está? Nunca mostra "-0" / O formatador do app decide]
Cenários:
- valor muda de 0 para 100: após 60 ms o número mostrado fica entre 0 e 100; ao fim mostra "R$ 100"
- valor 1,5 na primeira exibição: o formatador recebe 1,5 e mostra "d:1.5"
- valor 100,0 (decimal) muda de 0 para 100,0: o formatador recebe 1 número decimal por quadro, não inteiro
- valor 100 (inteiro) com valor inicial 0,5 (decimal): durante a contagem o formatador recebe só inteiros; ao fim mostra "R$ 100"
- valor 1,5 (decimal) com valor inicial 0 (inteiro): durante a contagem o formatador recebe decimais; ao fim recebe 1,5
- valor 0 dividido por 0 (NaN): mostra "R$ 0"
- valor infinito positivo: mostra "R$ 0"

## REQ-1062 Duração da contagem [rascunho]

Fonte: código, lib/src/motion/animated_count.dart:72; teste test/motion/animated_count_test.dart:27; crítica 2026-12-17, P6, em motion_progress.notes.txt

Quando o valor do `AnimatedCount` mudar, o sistema deve contar do número mostrado até o novo valor.

Onde o app informar uma duração, o sistema deve usar essa duração no lugar da padrão.

Se a duração informada for zero, então o sistema deve mostrar o valor final na hora, sem contar, e chamar o aviso de fim uma vez quando o valor inicial for diferente do valor.

Se a duração informada for negativa, então o sistema deve tratá-la como zero.

[PENDENTE: a duração padrão de 400 ms (`AppMotion.slow`) e a curva `AppMotion.emphasized` são a regra? Sim / Não, o valor certo é outro]

Cenários:
- valor muda de 0 para 100: após 60 ms o número mostrado fica entre 0 e 100
- valor muda de 0 para 100: ao fim da contagem mostra "R$ 100"
- valor muda de 0 para 50: após 60 ms o leitor de tela já anuncia "R$ 50"
- valor 30 com valor inicial 0 e duração 0 ms: mostra "R$ 30" no primeiro quadro, 0 animações em andamento, 1 chamada do aviso de fim; 1 s depois continua 1 chamada
- valor 30 com valor inicial 0 e duração -50 ms: mesmo resultado da duração 0 ms
- valor 30 com valor inicial 30 e duração 0 ms: mostra "R$ 30", 0 chamadas do aviso de fim
- valor 30 com valor inicial 0 e duração 1 ms: conta e ao fim mostra "R$ 30" com 1 chamada

## REQ-1063 Contagem sem animação com reduzir movimento [rascunho]

Fonte: código, lib/src/motion/animated_count.dart:72; teste test/motion/animated_count_test.dart:73; crítica 2026-12-17, P1, em motion_progress.notes.txt

Enquanto reduzir movimento estiver ligado, o sistema deve mostrar o valor final do `AnimatedCount` na hora, sem contar.

O sistema deve ler reduzir movimento a cada reconstrução, e não só na primeira exibição.

Quando reduzir movimento for ligado no meio de uma contagem, o sistema deve mostrar na hora o valor final e chamar o aviso de fim no quadro seguinte.

Cenários:
- reduzir movimento ligado, valor muda de 0 para 100: 0 animações em andamento, mostra "R$ 100"
- contagem de 0 para 100 e, aos 100 ms, reduzir movimento é ligado: mostra "R$ 100" na hora, 0 animações em andamento; no quadro seguinte 1 chamada do aviso de fim

## REQ-1064 Leitura da contagem por leitor de tela [rascunho]

Fonte: código, lib/src/motion/animated_count.dart:63-65; teste test/motion/animated_count_test.dart:63; crítica 2026-12-17, P10, em motion_progress.notes.txt

Quando um leitor de tela ler o `AnimatedCount`, o sistema deve anunciar só o texto do valor final, como região viva, sem anunciar os números do meio da contagem.

Quando o `AnimatedCount` for exibido pela primeira vez, o sistema deve anunciar o valor final uma vez, como região viva.

Quando o valor mudar com reduzir movimento ligado, o sistema deve anunciar o valor final uma vez, como região viva.


[PENDENTE: se o valor mudar a cada segundo, o leitor de tela anuncia todas as mudanças, limita a frequência dos anúncios ou o app escolhe por parâmetro? Anuncia todas / Limita a frequência / Parâmetro do app]
Cenários:
- valor muda de 0 para 50: após 60 ms o anúncio é "R$ 50", 1 anúncio
- valor muda de 0 para 100: ao fim o anúncio é "R$ 100", 1 anúncio
- primeira exibição com valor 10 sem valor inicial: anúncio "R$ 10", 1 anúncio
- reduzir movimento ligado, valor muda de 0 para 100: anúncio "R$ 100", 1 anúncio

## REQ-1065 Aviso de fim da contagem [rascunho]

Fonte: código, lib/src/motion/animated_count.dart:73,82-90; teste test/motion/animated_count_test.dart:131; teste test/motion/animated_count_test.dart:177; crítica 2026-12-17, P2, em motion_progress.notes.txt

Quando uma contagem do `AnimatedCount` terminar no valor, o sistema deve chamar o aviso de fim uma vez.

Se nada contar (sem valor inicial, ou valor inicial igual ao valor), então o sistema não deve chamar o aviso de fim.

O sistema não deve vibrar nem celebrar por conta própria ao fim da contagem; isso fica com o app.


[PENDENTE: se um valor novo interromper a contagem, o aviso de fim sai só na última contagem, uma vez por contagem (inclusive a interrompida) ou nenhuma vez na interrompida? E se o widget sair da tela antes do fim, o aviso sai ou não? Só na última / Uma por contagem / Nenhum na interrompida; Sai ao sair da tela / Não sai]
Cenários:
- valor 30 com valor inicial 0: após 80 ms 0 chamadas; ao fim 1 chamada; 1 s depois continua 1 chamada
- depois, valor muda para 45 sem valor inicial: ao fim 2 chamadas no total
- valor 30 com valor inicial 30: 0 chamadas
- valor 30 sem valor inicial, reduzir movimento ligado: 0 chamadas
- valor 30: 0 vibrações registradas

## REQ-1066 Aviso de fim com reduzir movimento [rascunho]

Fonte: código, lib/src/motion/animated_count.dart:82-90; teste test/motion/animated_count_test.dart:152; crítica 2026-12-17, P2, em motion_progress.notes.txt

Enquanto reduzir movimento estiver ligado e houver contagem no caso normal (primeira exibição com valor inicial diferente do valor, ou mudança de valor), o sistema deve chamar o aviso de fim do `AnimatedCount` uma vez, no quadro seguinte ao que mostra o valor final.

Se, com reduzir movimento ligado, o valor for exibido pela primeira vez sem valor inicial ou com valor inicial igual ao valor, então o sistema não deve chamar o aviso de fim.

Cenários:
- reduzir movimento ligado, valor 30 com valor inicial 0: após o primeiro quadro mostra "R$ 30" e 1 chamada; 1 s depois continua 1 chamada
- depois, valor 50: mostra "R$ 50" e 2 chamadas no total
- reduzir movimento ligado, valor 30 sem valor inicial: mostra "R$ 30" e 0 chamadas
- reduzir movimento ligado, valor 30 com valor inicial 30: mostra "R$ 30" e 0 chamadas

## REQ-1067 Texto da contagem com algarismos de largura fixa [rascunho]

Fonte: código, lib/src/motion/animated_count.dart:55-60; teste test/motion/animated_count_test.dart:47; teste test/motion/animated_count_test.dart:82; teste test/motion/animated_count_test.dart:89.

O sistema deve mostrar o texto do `AnimatedCount` com algarismos de largura fixa, mantendo o estilo informado pelo app.

Onde o app não informar escala de texto, o sistema deve seguir a escala de fonte do aparelho.

Onde o app informar escala de texto, o sistema deve aplicar essa escala ao texto.


[PENDENTE: se o conteúdo for maior que o espaço (fonte a 200%), o texto da contagem encolhe, quebra, ou o app responde? Encolhe / Quebra / O app responde]
Cenários:
- estilo com tamanho 30 e valor 7: tamanho 30 e 1 recurso de algarismos de largura fixa
- escala não informada: 0 escalas aplicadas ao texto
- escala 1,5: 1 escala de 1,5 aplicada ao texto

## REQ-1068 Indicador de passos: passo atual alongado [rascunho]

Fonte: código, lib/src/motion/step_indicator.dart:9,41; teste test/motion/step_indicator_test.dart:8; crítica 2026-12-17, P3, em motion_progress.notes.txt

Quando o app informar o passo atual ao `AppStepIndicator`, o sistema deve mostrar o ponto do passo atual mais largo que os demais.

Se o passo atual for menor que 0, então o sistema deve limitá-lo ao primeiro passo (passo 0).

Se o passo atual for maior que o total menos 1, então o sistema deve limitá-lo ao último passo.

Se o total de passos for 0, então o sistema deve mostrar nenhum ponto.

Se o total de passos for 1, então o sistema deve mostrar um único ponto alongado.

[PENDENTE: o ponto atual com 24 px (3 vezes o ponto de 8 px) e os demais com 8 px são a regra? Sim / Não, o valor certo é outro]

Cenários:
- 3 passos, passo atual 0: o primeiro ponto mede 24 de largura e os outros 2 medem 8
- 3 passos, passo atual 1: o segundo ponto mede 24 de largura e os outros 2 medem 8
- 3 passos, passo atual 2: o terceiro ponto mede 24 de largura e os outros 2 medem 8
- 4 passos, passo atual -1: o primeiro ponto mede 24 de largura e os outros 3 medem 8
- 4 passos, passo atual 3: o quarto ponto mede 24 de largura e os outros 3 medem 8
- 4 passos, passo atual 4: o quarto ponto mede 24 de largura e os outros 3 medem 8
- 4 passos, passo atual 5: o quarto ponto mede 24 de largura e os outros 3 medem 8
- total 0: 0 pontos
- total 1, passo atual 0: 1 ponto de 24 de largura

## REQ-1069 Indicador de passos: troca animada [rascunho]

Fonte: código, lib/src/motion/step_indicator.dart:25-26,38-39; teste test/motion/step_indicator_test.dart:8; crítica 2026-12-17, P3, P5 e P6, em motion_progress.notes.txt

Quando o passo atual do `AppStepIndicator` mudar, o sistema deve animar a largura dos pontos até a nova posição.

Se o passo atual mudar no meio de uma animação, então o sistema deve iniciar a nova animação a partir das larguras já desenhadas naquele instante, sem salto.

Se o total de passos mudar (por exemplo, de 4 para 6) com a largura em transição, então o sistema deve seguir a animação até a nova largura, sem salto.

Se a duração do movimento do tema for zero, então o sistema deve trocar na hora, sem animação; se for negativa, então o sistema deve tratá-la como zero.

[PENDENTE: a duração de 250 ms (`AppMotion.medium`) e a curva `AppMotion.move`, sem parâmetro para trocar, são a regra? Sim / Não, o valor certo é outro]

Cenários:
- 3 passos, passo atual muda de 0 para 1: após 50 ms há 1 animação em andamento
- 3 passos, passo atual muda de 0 para 1: ao fim, o segundo ponto mede 24 de largura, igual ao primeiro no início
- 3 passos, passo atual muda de 0 para 1: ao fim, o primeiro ponto mede 8 de largura
- 3 passos, passo atual muda de 0 para 1 e, aos 50 ms, volta para 0: logo após a mudança o primeiro ponto mede o que media no quadro anterior (mais que 8 e menos que 24), sem salto; ao fim mede 24
- 4 passos, passo atual 1, total muda de 4 para 6 aos 50 ms de uma troca de 0 para 1: 6 pontos, 1 animação em andamento; ao fim o segundo ponto mede 24 e os outros 5 medem 8
- duração do movimento do tema 0 ms, passo atual muda de 0 para 1: 0 animações em andamento, o segundo ponto mede 24 de largura

## REQ-1070 Indicador de passos sem animação com reduzir movimento [rascunho]

Fonte: código, lib/src/motion/step_indicator.dart:25; teste test/motion/step_indicator_test.dart:28; crítica 2026-12-17, P1, em motion_progress.notes.txt

Enquanto reduzir movimento estiver ligado, o sistema deve trocar o passo atual do `AppStepIndicator` na hora, sem animação.

O sistema deve ler reduzir movimento a cada reconstrução, e não só na primeira exibição.

Quando reduzir movimento for ligado no meio da animação dos pontos, o sistema deve mostrar na hora as larguras finais, sem terminar a animação.

Cenários:
- reduzir movimento ligado, passo atual muda de 0 para 2: 0 animações em andamento, o terceiro ponto mede 24 de largura
- passo atual animando de 0 para 2 e, aos 100 ms, reduzir movimento é ligado: o terceiro ponto mede 24 de largura, os outros 2 medem 8 e 0 animações em andamento

## REQ-1071 Leitura do indicador de passos por leitor de tela [rascunho]

Fonte: código, lib/src/motion/step_indicator.dart:33; teste test/motion/step_indicator_test.dart:21; crítica 2026-12-17, P3, em motion_progress.notes.txt

Quando um leitor de tela ler o `AppStepIndicator`, o sistema deve anunciar "Passo X de Y", com X igual ao passo atual (já limitado ao primeiro ou ao último passo) mais 1 e Y igual ao total de passos.

Se o total de passos for 0, então o sistema não deve anunciar nada.

Cenários:
- 4 passos, passo atual 1: anuncia "Passo 2 de 4"
- 4 passos, passo atual 0: anuncia "Passo 1 de 4"
- 4 passos, passo atual 3: anuncia "Passo 4 de 4"
- 4 passos, passo atual 5: anuncia "Passo 4 de 4"
- 4 passos, passo atual -1: anuncia "Passo 1 de 4"
- total 1, passo atual 0: anuncia "Passo 1 de 1"
- total 0: 0 anúncios

## REQ-1072 Cor dos pontos do indicador de passos [rascunho]

Fonte: código, lib/src/motion/step_indicator.dart:47.

O sistema deve pintar na cor primária do tema o ponto do passo atual e os pontos dos passos anteriores, e na cor de contorno suave do tema os pontos dos passos seguintes.

[PENDENTE: nenhum teste confere as cores dos pontos; passos feitos e atual na cor primária e os seguintes na cor de contorno suave é a regra? Sim / Não]

Cenários:
- 3 passos, passo atual 1: 2 pontos na cor primária e 1 na cor de contorno suave
- 3 passos, passo atual 0: 1 ponto na cor primária e 2 na cor de contorno suave
- 3 passos, passo atual 2: 3 pontos na cor primária e 0 na cor de contorno suave

## REQ-1073 Bloco de carregamento com tamanho padrão [rascunho]

Fonte: código, lib/src/motion/skeleton.dart:23-30; teste test/motion/skeleton_test.dart:19.

Quando o app não informar altura ao `SkeletonBox`, o sistema deve usar a altura de 16.

Quando o app não informar raio ao `SkeletonBox`, o sistema deve usar o raio de 8.

O sistema deve pintar o `SkeletonBox` com a cor de superfície mais alta do tema.

Cenários:
- bloco com largura 100 e sem altura: tamanho 100 por 16
- bloco sem raio: raio de borda 8
- bloco com altura 24: tamanho de 24 de altura
- bloco com raio 12: raio de borda 12

## REQ-1074 Brilho do carregamento [rascunho]

Fonte: código, lib/src/motion/skeleton.dart:52,86-108; teste test/motion/skeleton_test.dart:29; crítica 2026-12-17, P9, em motion_progress.notes.txt

Enquanto o `Skeleton` estiver ligado e reduzir movimento estiver desligado, o sistema deve repetir um brilho que atravessa os blocos da esquerda para a direita.

Quando o `Skeleton` for religado, o sistema deve recomeçar o brilho da esquerda, a cada religação.

[PENDENTE: o ciclo de 1400 ms, que não vem do `AppMotion`, é a regra? Sim / Não, o valor certo é outro]

Cenários:
- skeleton com 2 blocos: 1 camada de brilho
- skeleton com 2 blocos, após 3 s: 1 animação em andamento, 0 erros
- skeleton ligado, desligado aos 700 ms e religado: o brilho começa na borda esquerda, 1 animação em andamento

## REQ-1075 Anúncio de carregamento [rascunho]

Fonte: código, lib/src/motion/skeleton.dart:109-112; teste test/motion/skeleton_test.dart:37.

Enquanto o `Skeleton` estiver ligado, o sistema deve anunciar "Carregando" uma vez ao leitor de tela, sem ler os blocos.


[PENDENTE: o `Skeleton` religado anuncia "Carregando" de novo a cada vez que liga, só na primeira vez? E ao desligar anuncia "Carregado"? Anuncia a cada vez / Só na primeira; Anuncia "Carregado" / Não anuncia]
Cenários:
- skeleton ligado com 2 blocos: 1 anúncio "Carregando"
- skeleton ligado com reduzir movimento ligado: 1 anúncio "Carregando"

## REQ-1076 Skeleton desligado [rascunho]

Fonte: código, lib/src/motion/skeleton.dart:87; teste test/motion/skeleton_test.dart:44; crítica 2026-12-17, P9, em motion_progress.notes.txt

Enquanto o `Skeleton` estiver desligado, o sistema deve mostrar o conteúdo como está, sem brilho e sem o anúncio "Carregando".

Quando o `Skeleton` for ligado ou desligado, o sistema deve mudar só a aparência e manter o que o conteúdo de dentro já guardava (texto digitado, posição de rolagem e foco).

Quando o `Skeleton` for desligado, o sistema deve fazer o brilho e os blocos sumirem na hora, sem transição.

Enquanto o `Skeleton` estiver desligado, o sistema deve manter o mesmo espaço que o conteúdo ocupa.

Cenários:
- skeleton desligado com o texto "Pronto": 1 texto "Pronto", 0 camadas de brilho, 0 animações em andamento
- skeleton desligado: 0 anúncios "Carregando"
- campo com o texto "Maria", skeleton ligado e depois desligado: o campo continua com 5 caracteres
- lista rolada a 120, skeleton ligado e depois desligado: a rolagem continua em 120
- campo com foco, skeleton ligado e depois desligado: 1 campo com foco
- skeleton desligado depois de ligado: no mesmo quadro 0 camadas de brilho, 0 blocos e 0 animações em andamento
- conteúdo de 48 de altura: o skeleton desligado mede 48 de altura, igual ao ligado

## REQ-1077 Skeleton parado com reduzir movimento [rascunho]

Fonte: código, lib/src/motion/skeleton.dart:57,59-65; teste test/motion/skeleton_test.dart:54.

Enquanto reduzir movimento estiver ligado, o sistema deve manter os blocos do `Skeleton` parados, sem brilho.

Quando reduzir movimento for ligado com o `Skeleton` na tela, o sistema deve parar o brilho na hora; quando for desligado de novo, o sistema deve voltar a repetir o brilho. O `Skeleton` lê a opção na inserção e a cada mudança dela.

Cenários:
- reduzir movimento ligado, skeleton com 2 blocos: 0 camadas de brilho, 0 animações em andamento, 2 blocos visíveis
- skeleton animando e reduzir movimento ligado depois: 0 camadas de brilho, 0 animações em andamento
- skeleton parado por reduzir movimento e a opção desligada depois: 1 camada de brilho, 1 animação em andamento

## REQ-1078 Padrões visuais da barra de progresso [rascunho]

Fonte: código, lib/src/motion/animated_progress_bar.dart:12-33,56-57; crítica 2026-12-17, P8, em motion_progress.notes.txt.

Onde o app não informar altura à `AnimatedProgressBar`, o sistema deve usar a altura de 6.

Onde o app não informar a cor do preenchimento, o sistema deve usar a cor primária do tema.

Onde o app não informar a cor do trilho, o sistema deve usar a cor de superfície mais alta do tema (`surfaceContainerHighest`).

Cenários:
- barra sem altura e com largura 300: tamanho 300 por 6
- barra com altura 10: tamanho de 10 de altura
- barra sem cores: preenchimento na cor primária e trilho na cor `surfaceContainerHighest` do tema
- barra com tema trocado para outra paleta: as duas cores seguem a nova paleta

## REQ-1079 Padrões do anel de progresso [rascunho]

Fonte: código, lib/src/motion/animated_progress_ring.dart:22,38-60; crítica 2026-12-17, P8 e P11, em motion_progress.notes.txt.

Onde o app não informar tamanho ao `AnimatedProgressRing`, o sistema deve usar o tamanho de 112 (`AppSizes.illustration`).

Se o app não informar rótulo ao `AnimatedProgressRing`, então o sistema deve anunciar só o percentual, como a barra.

Quando o `AnimatedProgressRing` for exibido pela primeira vez, o sistema deve desenhar o arco do valor informado sem animar, como a barra.

Quando o `AnimatedProgressRing` for criado de novo do zero (por exemplo, o item de lista que volta ao rolar), o sistema deve tratar como primeira exibição e desenhar o valor sem animar; quem não quer essa repetição guarda a informação no app.

Cenários:
- anel sem tamanho: mede 112 por 112
- anel com tamanho 80: mede 80 por 80
- anel sem rótulo e valor 0,5: anuncia só 50%
- anel criado com valor 0,6: arco de 60% do círculo e 0 animações em andamento
- item de lista com anel de valor 0,6 sai da tela e volta ao rolar: o anel criado de novo desenha 60% do círculo e 0 animações em andamento
