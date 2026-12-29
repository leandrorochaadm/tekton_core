# Changelog

## 0.21.0

- Added charts drawn by the kit (no new dependency), following the theme of the app they run in
  (`ColorScheme`, `TextTheme`, `AppMotion`; also apps that do not use `AppTheme`):
  - `AppBarChart`: vertical bars that grow one after the other with a spring; tap or drag shows a tooltip
    with the value and vibrates (`AppHaptic.selection`); the touched bar jumps and the others mute.
  - `AppLineChart`: trend line (smooth, never past the data) that draws from left to right, with a soft area
    and a pulsing last point; tap or drag shows the point and its value. `startAtZero: false` makes the axis
    span only the values (data far from zero, like a body weight) and says so under the chart.
  - `AppDonutChart`: part of a whole; arcs sweep in while the ring turns, the touched slice springs out, the
    center counts the total or the slice value; optional legend.
  - `AppRankingBars`: ranking with a thin bar per row, filling in cascade while the value counts up;
    `maxItems` sums the rest into "Outros"; optional `onTap`.
  - Shared: `AppChartEntry`, `AppChartTexts` (pt-BR texts, replaceable) and `AppChartTheme` (optional theme
    extension to tune chart colors per brand).
  - Under reduce motion every chart is drawn in its final state at once; the vibration stays.
  - The touch tooltip goes above the item, beside it when there is no room above, and stays inside the chart.
  - Turning reduce motion on in the middle of an animation shows the final state at once.
- Added `formatNumber` (pt-BR number, "1.234,5") to the formatters.
- Added the `AppSizes.chart*` and `AppOpacity.chartMuted` (0.45) / `AppOpacity.chartArea` tokens.
- Added the `example/` app: a gallery of the charts with fictional data (web).

## 0.20.0

- Added `AppPasswordRule` and `AppPasswordChecklist`: live list of password requirements that turns green (filled
  check, animated; at once with reduce motion) as the person types. Read by screen readers as "label, met/unmet".
- `AppSignUpScreen`: added `passwordRules` (shows the checklist below the password field; "required" and "too
  short" are then not written under the field, but still block sending), `maxPasswordLength` (the "too long"
  message shows as it is typed), `nameValidator` and `emailValidator` (the app's own rules; the name one runs only
  for a filled name, the e-mail one only after the standard format passed) and `submitOnlyWhenValid` (the button
  stays disabled until every field is valid and the required acceptance is checked; Enter does not send either).
- `AppSignUpScreen`: `onOpenPrivacy` without `onOpenTerms` now shows a required "I accept the privacy policy" check
  box (`AppSignUpTexts.privacyOnlyPrefix`). **Behavior change:** before, `onOpenPrivacy` alone showed nothing.
- Added `AppAuthFieldError.passwordTooLong`, `AppAuthFieldErrorTexts.passwordTooLong` and the `maxLength`
  parameter of `AppAuthValidators.newPassword` and `AppAuthFieldErrorTexts.messageFor`.
  **Breaking for apps that use `AppAuthFieldError` directly:** the new enum value breaks an exhaustive `switch`.
  Apps that only use the ready-made screens are not affected.

## 0.19.0

- Added `AppTextField.search`: a magnifier at the start, a placeholder (no floating label), no capitalization
  and the "search" keyboard action. Size and borders come from the app theme.
- `AppDropdownField`: the text uses the same style as `AppTextField` (`bodyLarge`) instead of the heavier
  Material default (`titleMedium`).

## 0.18.0

- Added `AppWidthFrame`: on wide web screens (desktop browser) keeps the app in a centered column of
  `AppSizes.appMaxWidth` (480) with a soft shadow, over a static horizontal gradient (light next to the
  column, dark at the screen edges, from the theme colors). Web only by default (`enabled`), and the app
  keeps its state when the window crosses the limit.
- Added `AppSizes.appMaxWidth` and the `AppSizes.frameShadow*` tokens.

## 0.17.0

- `AppSignUpScreen`: added `showName` (hides the name field; `AppSignUpData.name` comes as `''`) and
  `nameRequired` (lets the name stay empty). Both default to the old behavior.
- `AppSignUpScreen`: while sending, the button shows the loading spinner (also when sent with the Enter key)
  and the fields are disabled; they come back when the answer arrives.
- `AppSignUpScreen`: after a sign up error the focus leaves the form and the message scrolls into view, so
  the keyboard does not hide it.

## 0.16.0

- Added `AppHighlightStyle.base`, `shine`, `onBase`, `shadow` and `focusRing`: color overrides for one
  highlight button; null keeps the color from `AppHighlightTheme`. Backwards compatible.
- Delight by default: `AppBanner` close button, toast action, `AppPasswordField` eye and `LargeText` chips now
  squash under the finger; the sign up terms text vibrates like its check box. Toast duration now follows
  `AppMotion.hold`.

## 0.15.0

- `AppTextField` and `AppPasswordField`: soft primary glow that fades in while the field has the focus
  (off while an error shows or the field is disabled; at once with reduce motion).
- Added tokens `AppOpacity.focusGlow`, `AppSizes.focusGlowBlur`, `AppSizes.focusGlowSpread`.

## 0.14.0

- Added `AppLoginScreen.onRememberMeChanged` and `initialRememberMe`: "Lembrar de mim" check box (label
  tappable), shown only when the callback is given, on the same row as "Esqueci a senha". The app keeps the
  choice. Backwards compatible.
- Added `AppLoginTexts.rememberMe`.

## 0.13.0

- Added `AppButtonVariant.highlight`: call to action de destaque com faixa de brilho em loop (para com
  reduzir movimento, desativado e carregando), sombra colorida (`glow`), sobe no hover, anel de foco por
  teclado e semântica de toque. Herda do `AppButton` async com trava, tremor, check, troca de rótulo, haptic,
  ícones, `expand` e alvo de 48.
- Added `AppHighlightStyle` (`AppButton.highlightStyle`): altura, raio, peso, `compact`, `glow`, `lift`.
- Added `AppHighlightTheme` (ThemeExtension opcional: `base`, `shine`, `onBase`, `shadow`, `focusRing`);
  sem registro, as cores saem do `ColorScheme`. Retrocompatível: as outras variantes não mudam.
- Added `AppButton.loading` (default `false`, backwards compatible): inline spinner over the invisible label
  (same width), locked (no tap, no haptic), full opacity (not the 50% disabled look), disabled semantics,
  in every variant. Does not double the spinner when an async `onPressed` is also running.

## 0.12.0

- Added `showAppDialog`: o diálogo abre com fade + escala em mola, fecha mais rápido e, com reduzir
  movimento, aparece pronto no primeiro frame (iOS e Android).
- Added `AppDropdownField`: `DropdownButtonFormField` com o visual do `AppTextField`, mola no toque e
  `AppHaptic.selection` ao escolher.
- Changed `showAppConfirmDialog` abre por `showAppDialog` em todas as plataformas.

## 0.11.0

- `AppNavigationBar`: `centerAction`/`centerActionIndex` (ação central que não é destino).
- `TabSwitcher`: troca de aba com crossfade e escala, estado final na hora com reduzir movimento.

## Não lançado

Delight no estilo Duolingo: o padrão do movimento passa a ser brincalhão. Muda o comportamento padrão.

**Movimento**
- `AppMotion()` agora é a personalidade brincalhona: `pressScale` 0,92 (era 0,96), `pressRelease`
  `AppMotion.playfulReleaseCurve` (passa bem do ponto e assenta) e `pressBack` 300 ms para a volta do toque.
  Para o jeito suave de antes: `AppMotion.calm()` (0,96, `Curves.easeOutBack`, volta em 150 ms).
- `AppMotion.pressBack`, `AppMotion.pop` (600 ms) e `AppMotion.springBouncy` (mola que balança), com
  `copyWith`. `PressScale` volta em `pressBack`.
- `AppHaptic` (`tap`, `selection`, `success`, `achievement`, `error`) com `play()`: o mapa de vibração do app
  num lugar só. `PressScale` usa `AppHaptic.tap`.
- `CelebratePop({trigger, child, haptic})`: o elemento que conquistou afunda, pula, balança e assenta quando o
  `trigger` muda; só vibra com "reduzir movimento".
- `CelebrationBurst(haptic:)`: vibra forte (`AppHaptic.achievement`) ao começar, também com "reduzir
  movimento". `null` desliga.
- `AppResultScreen` de sucesso vibra com `AppHaptic.success` (média; era leve).
- `AppMotion.hold` (1600 ms), com `copyWith`.
- Botões amassam ao apertar (mais largos e mais baixos, e esticam de leve ao soltar): `AppMotion.buttonPress`
  (`PressStyle.squash` por padrão; `PressStyle.shrink` encolhe como antes), `pressSquashWidth` e
  `pressSquashHeight` (1,06 × 0,88; 1,02 × 0,96 no `calm()`). `AppButton`, `AppIconButton`, `AppToggleButton`
  e `AppFab` aceitam `press:`; `PressScale(style:)`. `AppIconButton` e `AppFab` passam a vibrar no toque, sem
  a tinta do Material.

**Listas com cascata pronta**
- `AppListView.builder`/`.separated` e `AppGridView.builder`: os mesmos parâmetros do Flutter, com a entrada em
  cascata sem nada na tela. Só os itens do primeiro quadro com itens animam (até `staggerLimit`); rolar,
  atualizar e filtrar não repetem. `stagger: false` desliga.
- `StaggerScope`: a mesma regra para `Column` e slivers com `StaggeredEntrance`.
- `StaggeredEntrance(enabled:)` passa a ser opcional (padrão `true`) e anima com `FadeTransition` +
  `SlideTransition`, sem o `flutter_animate`. O `_firstLoad` das telas não é mais preciso.

**Widgets de movimento novos**
- `PopIn`: chegada com quique (selo, mascote, item novo).
- `Breathe` (`BreatheStyle.scale`/`.float`): movimento ocioso por `ambientCycles` ciclos.
- `NudgeHint`: pulinho que mostra o próximo passo, até 3 vezes; para no toque.
- `WordReveal`: frase que entra palavra por palavra; o leitor de tela lê a frase inteira.
- `KenBurns`: foto que se aproxima devagar, uma vez.
- `TiltOnTouch`: card que inclina para o dedo e volta com `springBouncy`.
- `HoldToConfirm`: segurar para confirmar, com vibração; leitor de tela confirma com toque duplo.
- `DelayedReveal`: indicador de espera que só aparece depois de 300 ms.
- `AnimatedProgressRing`: anel de meta que enche do valor antigo ao novo.
- `AppStepIndicator`: pontos de passos; o atual alonga.

**Componentes para o lions-club-points**
- `AppStatusPill({label, tone, icon, live})`: selo de status com fundo do tom; sem `icon`, mostra o
  `AppStatusDot`. Quando o tom ou o texto muda, o selo troca com `ValueSwitcher` e pula com `CelebratePop`, sem
  vibrar; o primeiro build não pula. Texto quebra em fonte grande.
- `AppIcon(tone:)`: cor do tom (`accent`), que vence o `role`. **Muda o padrão:** trocar o `icon` agora faz o
  cross-fade do `IconSwap` (na hora com "reduzir movimento").
- `AppBanner`: `tone` (ex.: `AppTone.neutral`) e `icon` vencem os do `type`; `actionKey` vai no botão de ação;
  `announce: false` tira o `liveRegion`. A ação que chega depois cresce com `ExpandReveal` (e encolhe ao sair);
  o ícone troca com `IconSwap`.
- `AnimatedCount`: `from` (só no primeiro build, conta de `from` até `value`) e `onDone` (uma vez por contagem;
  com "reduzir movimento", no fim do quadro que mostra o valor final).
- `AppListView.builder`/`.separated`: `findItemIndexCallback` e `appendedFrom` (a página anexada entra em
  cascata; as linhas anteriores ficam paradas). A `LocalKey` do item passa para o `StaggeredEntrance`, mantendo o
  estado da linha. `StaggerScope(replay:)` reabre a cascata por um quadro.
- `ChoicePicker` e `AppSegmentedControl`: `keyOf` (chave por opção, no segmento e no chip). `ChoicePicker.selected`
  passa a `T?` (`null` = nada marcado) e vibra com `AppHaptic.selection` ao trocar de opção, nos dois modos.
- `showAppConfirmDialog(holdLabel:)`: o confirmar vira `HoldToConfirm` (segure para confirmar), no Material e no
  Cupertino; o leitor de tela lê o `confirmLabel`. Com `onConfirm`, a falha aparece no diálogo e o conteúdo treme.

**Tipografia**
- `AppFontFamily.rubik`: sans arredondada e amigável, com números tabulares (`tnum`), nos pesos 400, 500 e 600
  (latino e latino estendido, SIL OFL).
- `AppFontPairing.lively`: Rubik do título ao corpo, para apps práticos com personalidade. Entra em
  `AppFontPairing.values`.

**Correções**
- `AppNavigationBar` não agenda mais um quadro à toa a cada reconstrução sem mudança de aba (por exemplo, quando
  o selo muda); com "reduzir movimento" ligado, a tela fica parada de verdade.

**Tema claro, escuro ou automático**
- `AppThemeModeSelector({value, onChanged, labelOf, systemHint})`: escolha do tema para a tela de ajustes ou de
  perfil, em três linhas com rádio (Claro, Escuro, Automático — "Segue o tema do aparelho"). A linha afunda ao
  tocar, o ícone escolhido fica preenchido e dá um pulinho (`CelebratePop`), com vibração leve. Linhas, e não
  segmentos, para "Automático" não quebrar no meio da palavra em celular estreito. `ThemeModeLabel` dá o rótulo
  em pt-BR; `labelOf` e `systemHint` trocam os textos.
- `ThemeModeController`: guarda o `ThemeMode` (começa em automático), `load()` restaura e `select()` aplica e
  salva. Falha ao ler ou salvar é reportada pelo `FlutterError.reportError` e o tema continua aplicado.
- `ThemeModeStore` e `SharedPreferencesThemeModeStore` (chave `theme_mode`). Nova dependência:
  `shared_preferences`.

## 0.9.0

Máximo de efeitos: o toque fica mais vivo e as seções podem entrar ao rolar. Muda o comportamento padrão.

**Movimento**
- `PressScale` vibra de leve a cada toque por padrão (`haptic: true`), também quando o filho cuida do toque
  (`AppButton`, `AppListTile`); arrastar ou rolar a partir dele não vibra. Para desligar: `haptic: false`.
- `PressScale` volta com mola: passa um pouco do tamanho normal e assenta (`AppMotion.pressRelease`, padrão
  `Curves.easeOutBack`).
- `Reveal(id: ...)`: a entrada toca uma vez por visita à tela, mesmo numa lista que recria a seção ao rolar
  de volta. Sem `id`, nada muda. Pode envolver cada seção da tela, não só o momento principal.
- `AppFab` (redondo e `extended`) entra com mola ao aparecer: cresce de 95% até o tamanho normal
  (`AppMotion.medium`, curva `pressRelease`). Com "reduzir movimento", aparece pronto.

**Movimento e efeitos novos**
- `CelebrationBurst({play, onDone, particlesKey})`: confete de conquista com 4 rajadas ao longo de
  `AppMotion.celebration`; nada desenhado com "reduzir movimento".
- `AppMotion.celebration` (3 s), `AppMotion.ambient` (2400 ms) e `AppMotion.ambientCycles` (3), com
  `copyWith`/`lerp`.
- `AppSizes.illustration` (112).
- `AppLivingIllustration({icon, tone, size, semanticLabel})`: ilustração que respira por `ambientCycles` ciclos e
  para; parada com "reduzir movimento".
- `AppErrorState(illustration:)`.
- `appFadeThroughTransition(context, animation, secondaryAnimation, child)`: transição de aba com fade e escala,
  na assinatura do `transitionsBuilder` do go_router; devolve `child` com "reduzir movimento".

**Navegação**
- `AppNavDestination(key:)`, aplicada à aba desenhada pelo `AppNavigationBar`.

## 0.8.0

Telas prontas white label (autenticação e resultado). Compatível com a 0.7.0: só acrescenta.

**Telas prontas — autenticação**
- `AppAuthFieldError` e `AppAuthValidators`: conferência de nome, e-mail, senha nova com tamanho mínimo e
  confirmação.
- Textos trocáveis em pt-BR: `AppAuthFieldErrorTexts`, `AppLoginTexts`, `AppSignUpTexts`,
  `AppForgotPasswordTexts`, `AppCheckEmailTexts`.
- `AppAuthScaffold`: molde comum das telas de autenticação (formulário centralizado, logo que encolhe com o
  teclado, fundo com véu, voltar opcional), público para telas próprias do app.
- `AppLoginScreen` e `AppSignInCallback`: tela de login pronta (e-mail, senha, esqueci a senha, criar conta e
  espaço para login social em `extraActions`), com conferência dos campos, botão travado durante o envio e erro
  com tremida. Texto em pt-BR.
- `AppSignUpScreen`, `AppSignUpData`, `AppSignUpCallback` e `AppSignUpField`: tela de cadastro pronta (nome,
  e-mail, campos extras do app como CPF, senha com mínimo e regra própria opcional, confirmação e termos
  opcionais), com conferência ao sair de cada campo, botão travado durante o envio e erro com tremida. Texto em
  pt-BR.
- `AppForgotPasswordScreen` e `AppSendResetCallback`: tela de recuperar senha pronta (confere o e-mail, botão
  travado durante o envio, erro com tremida; com sucesso chama `onSent` para o app abrir a tela de confirmação).
  Texto em pt-BR.
- `AppCheckEmailScreen`: tela "Confira seu e-mail" pronta (envelope ou ilustração do app, botão de reenviar com
  espera em contagem regressiva, aviso de reenviado, botões opcionais de abrir o e-mail e de reenviar). Texto em
  pt-BR.
- README com a seção "Telas prontas".

**Telas prontas — resultado**
- `AppResultScreen`: tela cheia de resultado (sucesso, erro, aviso ou informação) com check animado e vibração
  leve no sucesso, ícone na cor do tipo, ilustração e detalhes do app, ação principal com botão travado durante o
  envio, ação secundária e fechar opcionais.

**Tema e tokens**
- `AppOpacity.veil`: opacidade do véu sobre a imagem de fundo.

## 0.7.0

Biblioteca de movimento, acabamento, efeitos, fontes, ícones e componentes. Regra de movimento: efeito em
todo ponto que muda de estado, o resto quieto; tudo respeita "reduzir movimento".

**Quebra (pequena):**
- `AppStatusColors` pede também `warning`. Quem monta o tema pelo `AppTheme` não muda nada.
- `AppMotion.enter` passou de `easeOutCubic` para a curva forte de saída `Cubic(0.23, 1, 0.32, 1)`: as
  entradas ficam mais rápidas no começo.
- White label: nada de cor fixa nos widgets, tudo vem do `ColorScheme`. `AppShadows.soft/raised` recebem
  o `ColorScheme` (antes `Brightness`) e usam `shadow` e `onSurface`; `ImageOutline.colorFor` recebe o
  `ColorScheme` (texto a 10%); `GrainTile.of` recebe a cor do texto; `Vignette.color` vira opcional e usa
  `scrim`; o fundo do `AppTextField` desabilitado usa `surfaceContainerHighest` (antes cinza fixo). O peso
  de destaque dos botões vem do `titleSmall` do tema. Novo token `AppRadius.small`.

**Tema e tokens**
- `AppMotion`: `press` (120 ms), `exit` (150 ms), curvas `emphasized`, `move`, `sheet`, `exitCurve`,
  `swap`, `pressScale` (0,96) e as molas `springSnappy` e `springGentle`.
- `TektonColors.warning` (opcional) e `AppStatusColors.warning`; sem cor na paleta, um âmbar que passa
  4,5:1. `AppTone.warning` usa essa cor, não mais o `secondary`.
- `AppRadius.nested`/`nestedMin`, tamanhos de ícone, botão, item de lista, selo, FAB e toast em `AppSizes`.

**Movimento** — `PressScale`, `IconSwap`, `AnimatedCount`, `ValueSwitcher`, `ShakeOnError`,
`SuccessCheck`, `Reveal`, `ExpandReveal`, `StateSwitcher`, `Skeleton`/`SkeletonBox`, `LivePulse`,
`AnimatedProgressBar`.

**Acabamento** — `TabularText`, `ImageOutline`, `NestedSurface`, `ExpandedHitArea`, `AppShadows`,
`Hairline`/`HairlineDivider`.

**Efeitos** — `GrainOverlay`, `MeshGradient`, `Vignette`, `SpotlightCard`.

**Fontes** — 8 famílias novas embutidas (OFL, pesos 400/500/600): Host Grotesk, Figtree, Fredoka,
Atkinson Hyperlegible Next, Literata, Besley, Bricolage Grotesque e IBM Plex Mono. `AppFontFamily`,
`AppFontPairing` (technical, precise, warm, editorial, literary, friendly, expressive, institutional),
`AppTypography`, `AppFontTheme`, `context.figures` e `AppTheme.lightOf/darkOf(palette, fontPairing:)`.

**Ícones** — Phosphor 2.1 (MIT) embutido como fonte, sem o pacote `phosphor_flutter` (ele quebra no
Flutter 3.44). `AppIcons` com 259 conceitos, cada um em `thin`/`light`/`regular`/`bold` e `fill`;
`AppIconPair`, `AppIconWeight` e `AppIconView` (vazado, preenchido quando ativo). Só os glifos usados vão
para o app.

**Componentes** (ícones Phosphor por padrão)
- Botões: `AppButton` (6 variantes, 3 tamanhos; ação assíncrona travada contra toque duplo, ✓ no sucesso,
  tremida no erro), `AppIconButton`, `AppToggleButton`, `AppFab`, `AppSegmentedControl`.
- Listas: `AppListTile`, `AppSwipeTile` + `AppSwipeAction` (`.delete`, `.archive`), `AppExpandableTile`,
  `AppSelectableTile`, `AppValueTile`, `AppNavigationTile`, `AppChangeIndicator`.
- Ícones: `AppIcon`, `AppBadgeIcon`, `AppIconTile`, `AppStateIcon`, `AppFavoriteIcon`, `AppStatusDot`.
- Cards: `AppCard`, `AppStatCard`, `AppMediaCard`.
- Seleção: `AppChip`, `AppFilterChip`, `AppSwitchTile`, `AppCheckbox`, `AppSearchField`.
- Retorno: `AppEmptyState`, `AppErrorState`, `AppBanner`, `showAppToast`, `AppLoadingList`.
- Folhas e diálogos: `showAppBottomSheet`, `AppSheetHeader`, `showAppConfirmDialog`.
- Navegação: `AppNavigationBar` + `AppNavDestination`.
- `AppTone` / `context.tone(...)`: neutro, info, sucesso, aviso e perigo.

**Ajustes vindos dos moldes de tela**
- `AppButton`: variante `AppButtonVariant.dangerText` (botão de texto na cor de erro, para a ação
  destrutiva discreta, como "Apagar conta"). Quando o `label` muda, o texto antigo some e o novo aparece
  (troca suave com `AppMotion.swap`, a largura acompanha); com "reduzir movimento", troca na hora.
- `AppTextField`: `autofillHints` (e-mail e usuário no `AutofillGroup` do login) e `labelText` separado
  do `hintText` (sem `labelText`, o rótulo continua sendo o `hintText`). O "x" de limpar e a seta usam
  `AppIcons` no tamanho `AppSizes.iconLarge`, no lugar dos ícones do Material e do Cupertino.
- `AppPasswordField`: o olho usa `AppIcons.eye`/`AppIcons.eyeOff`.
- `AnimatedCount`: `textScaler` opcional, para o número de destaque seguir a fonte do usuário com teto.
- `AppEmptyState` e `AppErrorState`: rolam quando falta espaço (fonte grande, tela deitada) e continuam
  centralizados quando sobra; dentro de algo que já rola, ficam como antes.
- Tokens: `AppSizes.formMaxWidth` (440), `logoLarge` (96), `logoSmall` (48), `avatarLarge` (80) e
  `AppAspectRatio` (`photo` 4:3, `wide` 16:9, `square` 1:1).

## 0.6.0

Compatível com a 0.5.0: só acrescenta.

- `AppPasswordField` — campo de senha com olho (mostrar/esconder), `autofillHints`
  (padrão `password`; use `newPassword` no cadastro), sem correção automática, sem
  sugestões e sem maiúscula. Rótulo padrão "Senha"; `toggleKey` põe uma chave no olho para os testes.
  Trazido do login do Meu Tempo.
- `resetAutofillForm()` — fecha o contexto de preenchimento automático sem salvar.
  O `AppPasswordField` já chama a cada clique no olho; a tela chama quando o envio
  falha (no web, evita o campo de senha travado com a senha antiga).

## 0.5.0

Tema "Financeiro sóbrio" (claro e escuro) e kit de design. Flutter mínimo: 3.41.

- `TektonPalette` / `TektonColors` — paleta como dado; `TektonPalette.financialSober`.
- `AppStatusColors` — cor de sucesso como `ThemeExtension`; `context.status`.
- `AppTheme` — `light`, `dark`, `lightOf(palette)` e `darkOf(palette)`.
- Kit de tokens e movimento: `AppSpacing`, `AppRadius`, `AppInsets`, `AppSizes`,
  `AppMotion` e `ThemeContext`.
- Widgets de fonte grande, `StaggeredEntrance`, `HeroScope`,
  `keepTogether` e `formatPrice`.
- Fonte Manrope embutida (4 pesos) e dependência `flutter_animate`.

## 0.4.0

Compatível com a 0.3.0: o parâmetro novo é opcional e o default repete o
comportamento de hoje.

- `AppTextField.obscureText` — esconde o texto digitado (campo de senha). Exige
  `maxLines: 1`; outro valor dispara um `assert`.

## 0.3.0

Compatível com a 0.2.0: tudo o que entra é opcional e o default repete o
comportamento de hoje — nenhum app existente muda de aparência.

- `AppTextField.focusNode`, `.controller` e `.hintText` deixam de ser
  obrigatórios. Sem `focusNode` ou `controller`, o widget cria o seu e o
  descarta no fim — nunca o que veio de fora. Adotar o campo num formulário
  comum deixa de cobrar um `FocusNode` e um `TextEditingController` criados à
  mão, e de transformar em `StatefulWidget` toda tela que não fosse uma.
- `AppTextField.initialValue` — texto de abertura do campo, quando o
  `controller` é nulo. Passar os dois juntos dispara um `assert`.
- `AppTextField.decoration` — a `InputDecoration` do chamador. O widget
  sobrepõe só o que é dele (rótulo flutuante, preenchimento, botão de limpar,
  `errorText` e `suffixText`); `helperText`, `errorMaxLines`, `prefixText`,
  `prefixIcon`, `border`, `isDense` e `contentPadding` passam a vir daqui. Um
  `suffixIcon` passado por aqui aparece quando o widget não tem sufixo próprio.
- `AppTextField.enabled` — campo indisponível durante um salvamento, **sem** a
  tarja cinza do `readOnly` sem `onTap`. Enquanto `false`, o `✕` não aparece.
- `AppTextField.showClearButton` — desliga o `✕` no campo estreito demais para
  gastar 24 px com ele.
- `AppTextField.autofocus` — o campo pega o foco assim que aparece.
- `AppTextField.textCapitalization` e `.textInputAction` — antes fixos em
  `sentences` e `done`.
- As cinco factories (`unit`, `currency`, `weight`, `length`, `volume`) recebem
  todos os parâmetros acima, com um teste por factory que a constrói sem
  `focusNode`, sem `controller` e sem `hintText`.

## 0.2.0

**Quebra de compatibilidade.** Três mudanças exigem ajuste nos apps consumidores:

1. `CurrencyInputFormatter` foi renomeado para `UnitInputFormatter` e **não há
   alias de compatibilidade** — o mecanismo sempre foi genérico (menor unidade +
   casas decimais), só o nome dizia o contrário.
2. `AppTextField.currency` passa a exibir `R$` por padrão (o `symbol` antes nem
   chegava ao formatter). Passe `symbol: ''` para voltar ao comportamento antigo.
3. O `maxDigits` da moeda caiu de `12` para `9`, teto único do package — o campo
   monetário agora para em `R$ 9.999.999,99`.

Novidades:

- `UnitSpec` — preset da grandeza, amarrando unidade base, casas decimais,
  prefixo e sufixo num lugar só. Presets `currency` (centavo, 2 casas, `R$`),
  `weight` (grama, 3 casas, `kg`), `length` (centímetro, 2 casas, `m`) e
  `volume` (mililitro, 3 casas, `L`).
- `AppTextField.unit`, `.weight`, `.length` e `.volume` — campos numéricos por
  grandeza, sem nenhum parâmetro de configuração na chamada. `.currency` passa a
  delegar ao `.unit`, de modo que teclado, máscara e unidade são montados num
  ponto só.
- `AppTextField.suffixText` — texto fixo à direita do valor, desenhado pela
  decoração. Fica **fora** do `controller.text`: o usuário não o apaga e ele
  nunca chega ao `parse`.
- `UnitInputFormatter.parse` e `.format` aceitam `maxDigits` opcional e truncam
  no mesmo ponto que a máscara, de modo que o ida-e-volta é fiel dentro do teto.
- Doc comments do package traduzidos para inglês americano, conforme a regra de
  idioma do `CLAUDE.md`.

## 0.1.1

- Cobertura de testes em 100% das linhas (mínimo do package: 80%).

- `CurrencyInputFormatter` passa a reaproveitar as instâncias de `NumberFormat`
  por configuração (`locale`, `symbol`, `decimalDigits`). Ao parametrizar as
  casas decimais na 0.1.0, o formatador deixou de ser estático e era
  reconstruído a cada campo e a cada chamada de `format()`.

## 0.1.0

Primeira versão, extraída do app `limit_spending`.

- `AppTextField` — campo de texto com botão de limpar, rótulo flutuante, erro
  inline (`errorText`), `onSubmitted` distinto de `onChanged` e estado
  desabilitado (`readOnly` sem `onTap`).
  - Novo `disabledFillColor`: a cor do estado desabilitado deixa de ser fixa.
- `AppTextField.currency` — variante monetária com máscara automática.
  - Novos `decimalDigits` (padrão `2`) e `maxDigits`.
- `CurrencyInputFormatter` — máscara de moeda baseada na menor unidade.
  - Novos `decimalDigits`, `locale` e `symbol`; `format` aceita `decimalDigits`.
