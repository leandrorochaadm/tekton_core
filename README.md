# tekton_core

Kit base compartilhado entre projetos Flutter: widgets, formatters e utilitários
reaproveitados em mais de um app.

## Instalação

```yaml
dependencies:
  tekton_core:
    git:
      url: https://github.com/leandrorochaadm/tekton_core.git
      ref: main
```

O consumo é pela branch: o commit resolvido fica preso no `pubspec.lock` do app,
e uma versão nova só chega depois de um `flutter pub upgrade tekton_core`.

```dart
import 'package:tekton_core/tekton_core.dart';
```

## Conteúdo

| Símbolo | O que é |
|---|---|
| `AppTextField` | Campo de texto com botão de limpar, rótulo flutuante, erro inline e estado desabilitado |
| `AppTextField.unit` | Campo numérico de qualquer grandeza, configurado por um `UnitSpec` |
| `AppTextField.currency` | Campo monetário — digita centavos, exibe `R$ 1.000,00` |
| `AppTextField.weight` | Campo de peso — digita gramas, exibe `1.000,000 kg` |
| `AppTextField.length` | Campo de comprimento — digita centímetros, exibe `1.000,00 m` |
| `AppTextField.volume` | Campo de volume — digita mililitros, exibe `1.000,000 L` |
| `AppDropdownField` | Lista suspensa com o visual do `AppTextField`, mola no toque e vibração ao escolher |
| `showAppDialog` | Abre um diálogo com fade + escala em mola; fecha mais rápido; reduzir movimento mostra pronto |
| `UnitSpec` | Preset da grandeza: amarra unidade base, casas decimais, prefixo e sufixo |
| `UnitInputFormatter` | Máscara pt_BR baseada na menor unidade da grandeza |
| `AppAuthScaffold` | Molde das telas de autenticação, para montar telas próprias com o mesmo visual |
| `AppLoginScreen` | Tela de login pronta: e-mail, senha, esqueci a senha e criar conta |
| `AppSignUpScreen` | Tela de cadastro pronta, com campos extras do app (`AppSignUpField`) e dados em `AppSignUpData` |
| `AppForgotPasswordScreen` | Tela de recuperar senha: confere o e-mail e pede o envio |
| `AppCheckEmailScreen` | Tela "Confira seu e-mail", com reenvio e tempo de espera |
| `AppResultScreen` | Tela cheia de resultado: sucesso, erro, aviso ou informação |
| `AppOpacity` | Opacidades fixas, como o véu sobre a imagem de fundo |
| `AppNavigationBar` | Barra de abas com indicador deslizante e ação central opcional |
| `TabSwitcher` | Corpo das abas: troca com crossfade e escala, mantendo o estado de cada uma |
| `AppBarChart` | Barras verticais que crescem em cascata com mola; tocar e arrastar mostra o valor |
| `AppLineChart` | Linha de tendência que se desenha da esquerda para a direita, com área suave e ponto que pulsa |
| `AppDonutChart` | Rosca (parte do todo): arcos giram ao entrar, fatia tocada salta e o centro conta o valor |
| `AppRankingBars` | Ranking com barra fina por item, que enche em cascata; agrupa o resto em "Outros" |
| `AppChartTheme` | Ajuste opcional das cores dos gráficos no tema do app (white label) |

Ação no meio da barra (não é destino) e corpo das abas:

```dart
AppNavigationBar(
  destinations: destinations,
  selectedIndex: index,
  onSelected: select,
  centerAction: AppFab(icon: AppIcons.add.regular, label: 'Adicionar', onPressed: add),
  centerActionIndex: 2,
);

TabSwitcher(currentIndex: index, children: tabs);
```

## Tema

```dart
MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: ThemeMode.system,
);
```

Outra paleta: `AppTheme.lightOf(palette)` e `AppTheme.darkOf(palette)`, com um
`TektonPalette` seu. A cor de sucesso vem de `context.status.success`. Os tokens
ficam em `AppRadius.all`, `AppInsets.button`, `AppSpacing` e `AppSizes`.

## Gráficos

Os gráficos usam o tema do app onde rodam (`ColorScheme`, `TextTheme`, `AppMotion`), mesmo sem o `AppTheme`
do pacote. O app formata os valores com `valueFormat`.

Para ver os quatro funcionando, rode a demonstração em [`example/`](example/README.md):
`cd example && fvm flutter pub get && fvm flutter run -d chrome`.

No `AppLineChart`, `startAtZero: false` faz o eixo cobrir só os valores (bom para dados longe do zero, como peso) e,
quando o zero fica de fora, avisa abaixo do gráfico.

```dart
AppBarChart(
  semanticLabel: 'Gasto por mês',
  entries: const [
    AppChartEntry(label: 'set', value: 2210),
    AppChartEntry(label: 'out', value: 1980),
    AppChartEntry(label: 'nov', value: 3412),
  ],
  valueFormat: (v) => formatPrice(v.round()),
  highlightIndex: 2,
  onSelected: (index) {},
);
```

Cores por marca, sem mexer no `ColorScheme`:

```dart
ThemeData(extensions: [AppChartTheme(series: [brand, accent, scheme.tertiary])]);
```

## `AppTextField`

```dart
AppTextField(
  hintText: 'Descrição',
  errorText: state.descriptionError,
  onChanged: controller.onDescriptionChanged,
)
```

**Nada é obrigatório.** Sem `focusNode` e sem `controller`, o campo cria os seus
e os descarta no fim — os que vêm de fora nunca são descartados. Um formulário
comum não precisa mais criar os dois à mão, nem virar `StatefulWidget` só por
isso. Para abrir o campo com um texto, use `initialValue` (só vale quando o
`controller` é nulo; passar os dois juntos é erro de uso e dispara um `assert`).

- **Botão de limpar** aparece sozinho quando há texto; some quando o campo está
  desabilitado. Desligue com `showClearButton: false` na coluna estreita demais
  para gastar 24 px com ele.
- **Desabilitado** é `readOnly: true` **sem** `onTap`. Com `onTap`, o campo vira
  "toque para selecionar" e continua interativo.
- **`enabled: false`** é o campo indisponível durante um salvamento: não aceita
  toque nem digitação e esconde o `✕`, mas **sem** a tarja cinza do desabilitado.
- **`onSubmitted`** dispara só na ação "done" do teclado; `onChanged` dispara a
  cada tecla. Sem `onSubmitted`, o submit também chama `onChanged`.
- **`onTapOutside: (_) {}`** impede que toques na tela tirem o foco — útil quando
  a perda de foco é usada como sinal (ex.: "OK" do teclado numérico no iPhone).
- **`autofocus: true`** abre o teclado junto com a tela — para o diálogo de um
  campo só.
- **`textCapitalization`** e **`textInputAction`** trocam os padrões
  (`sentences` e `done`) — `none` para o campo de busca, `next` para o
  formulário que encadeia campos.
- **`disabledFillColor`** ajusta o fundo do estado desabilitado (padrão
  `Colors.grey.shade800`, pensado para tema escuro).

### `decoration` — o resto da decoração é do chamador

`helperText`, `errorMaxLines`, `prefixText`, `prefixIcon`, `border`, `isDense`,
`contentPadding` e qualquer outro campo da `InputDecoration` do Material vêm
daqui:

```dart
AppTextField(
  hintText: 'Descrição',
  decoration: const InputDecoration(
    helperText: 'Como aparece na etiqueta',
    prefixIcon: Icon(Icons.search),
  ),
)
```

O widget aplica **por cima** só o que é dele — rótulo flutuante, preenchimento,
botão de limpar, `errorText` e `suffixText`; o resto passa intacto. Duas
precedências que valem lembrar:

- `hintText` vence o `labelText` e o `hintText` da `decoration`. Deixe-o nulo
  para que o rótulo venha de lá.
- um `suffixIcon` da `decoration` aparece só quando o widget não tem sufixo
  próprio (nem `✕`, nem chevron).

## Campos por unidade

O usuário digita **só dígitos**, sempre na **menor unidade** da grandeza; a
máscara insere separador de milhar e vírgula decimal, e a unidade é desenhada
pela decoração do campo — nunca entra no `controller.text`. Nunca é possível
digitar um formato inválido.

| Factory | Unidade digitada (e armazenada) | Exibição | Casas | Unidade na tela |
|---|---|---|---|---|
| `AppTextField.currency` | centavo | `R$ 1.000,00` | 2 | prefixo `R$` |
| `AppTextField.weight` | grama | `1.000,000 kg` | 3 | sufixo `kg` |
| `AppTextField.length` | centímetro | `1.000,00 m` | 2 | sufixo `m` |
| `AppTextField.volume` | mililitro | `1.000,000 L` | 3 | sufixo `L` |

```dart
AppTextField.currency(hintText: 'Valor');    // R$ 1.000,00
AppTextField.weight(hintText: 'Peso');      // 1.000,000  kg
AppTextField.length(hintText: 'Altura');    // 1.000,00   m
AppTextField.volume(hintText: 'Volume');    // 1.000,000  L
```

Nenhum deles expõe `decimalDigits`, `maxDigits` ou a unidade: a grandeza é
fechada pelo preset, então combinar grama com 2 casas deixa de ser possível.
Para uma grandeza fora da lista, use `AppTextField.unit` com um `UnitSpec`
próprio.

### Ler e escrever o valor

Sempre na **menor unidade** (`int`), pelo preset da grandeza:

```dart
final grams = UnitSpec.weight.parse(controller.text);   // "1.000,000" -> 1000000
controller.text = UnitSpec.weight.format(1000000);      // 1000000 -> "1.000,000"

final cents = UnitSpec.currency.parse(controller.text); // "R$ 1.000,00" -> 100000
controller.text = UnitSpec.currency.format(100000);     // 100000 -> "R$ 1.000,00"
```

> **Pré-preencha com `UnitSpec.currency.format(v)`**, não com
> `UnitInputFormatter.format(v)`: o padrão de `symbol` no formatter é `''`, então
> o campo abriria em `1.000,00` e o texto saltaria para `R$ 1.000,00` na primeira
> tecla.

### `symbol` é prefixo, e o separador é NBSP

O `symbol` sai à **esquerda** do número (é assim que o padrão `pt_BR` do `intl`
funciona) e **não** leva espaço à direita — o padrão do locale já insere o
separador. Uma unidade à direita, como `kg`, não passa por `symbol`: ela é o
`suffix` do preset, desenhado pela decoração.

Esse separador é um **NO-BREAK SPACE** (`U+00A0`), não o espaço da barra. Todo
literal comparado com o texto do campo precisa do escape:

```dart
expect(UnitSpec.currency.format(100000), 'R\$\u{A0}1.000,00');   // ✅ passa
expect(UnitSpec.currency.format(100000), r'R$ 1.000,00');        // ❌ falha
```

### `UnitSpec`

| Parâmetro | Padrão | Para quê |
|---|---|---|
| `decimalDigits` | — | Casas decimais; o expoente entre a menor unidade e a exibida. `0` = valor inteiro |
| `symbol` | `''` | Prefixo, à esquerda do número. Sem espaço à direita |
| `suffix` | `null` | Sufixo, à direita do número. Fica fora do `controller.text` |
| `maxDigits` | `9` | Teto de dígitos, evita overflow numérico |

`format` e `parse` aplicam o mesmo teto de `maxDigits`, então
`spec.parse(spec.format(v))` devolve `v` dentro do teto e o valor truncado acima
dele — nunca um terceiro número.

### Migrando da 0.1.x

`CurrencyInputFormatter` foi **removido** na 0.2.0:

| 0.1.x | 0.2.0 |
|---|---|
| `CurrencyInputFormatter(...)` | `UnitInputFormatter(...)`, ou `UnitSpec.currency.formatter()` |
| `CurrencyInputFormatter.parse(text)` | `UnitSpec.currency.parse(text)` |
| `CurrencyInputFormatter.format(v)` | `UnitSpec.currency.format(v)` |

Atenção às outras duas quebras: `AppTextField.currency` passa a exibir `R$` por
padrão (passe `symbol: ''` para voltar ao comportamento antigo) e o `maxDigits`
da moeda caiu de `12` para `9` (teto `R$ 9.999.999,99`).

## Telas prontas

As telas são só visuais e white label: cor, fonte e tamanho vêm do tema; logo, fundo e textos entram por parâmetro
(`AppLoginTexts`, `AppSignUpTexts`, `AppForgotPasswordTexts`, `AppCheckEmailTexts`). O callback de envio devolve
`null` quando deu certo (o app navega) ou a mensagem de erro que a tela mostra. Rotas e backend ficam no app.

### Cadastro com checklist de senha

```dart
AppSignUpScreen<String>(
  passwordRules: [
    AppPasswordRule(label: 'Pelo menos 8 caracteres', isMet: (p) => p.length >= 8),
    AppPasswordRule(label: 'Uma letra maiúscula', isMet: (p) => p.contains(RegExp('[A-Z]'))),
    AppPasswordRule(label: 'Um número', isMet: (p) => p.contains(RegExp(r'\d'))),
  ],
  maxPasswordLength: 71,
  submitOnlyWhenValid: true, // "Criar conta" fica apagado até tudo estar certo
  onOpenPrivacy: openPrivacyPolicy, // sozinho: caixa "Li e aceito a política de privacidade"
  onSignUp: (data) async => await auth.signUp(data.email, data.password), // null = deu certo
)
```

As regras de negócio (o que conta como senha boa, nome e e-mail válidos) ficam no app: o pacote só recebe as funções
(`passwordRules`, `passwordValidator`, `nameValidator`, `emailValidator`).

### Login

```dart
AppLoginScreen(
  logo: Image.asset('assets/images/logo.png'), // asset do app, não do pacote
  onSignIn: (email, password) async {
    final signedIn = await auth.signIn(email, password);
    if (!signedIn) return 'E-mail ou senha incorretos.';
    openHome();
    return null;
  },
  onForgotPassword: openForgotPassword,
  onSignUp: openSignUp,
)
```

### Cadastro com CPF e regra de senha

```dart
enum ProfileField { cpf }

AppSignUpScreen<ProfileField>(
  extraFields: [
    AppSignUpField(
      key: ProfileField.cpf,
      label: 'CPF',
      keyboardType: TextInputType.number,
      validator: (value) => isValidCpf(value) ? null : 'CPF inválido.',
    ),
  ],
  passwordValidator: (password) => password.contains(RegExp(r'\d')) ? null : 'Use pelo menos um número.',
  onSignUp: (data) async {
    final created = await auth.signUp(
      name: data.name,
      email: data.email,
      password: data.password,
      cpf: data.extra[ProfileField.cpf]!,
    );
    if (!created) return 'Não foi possível criar a conta. Tente de novo.';
    openHome();
    return null;
  },
)
```

Para uma tela de autenticação própria (ex.: código de verificação), use o `AppAuthScaffold`. Para avisar sucesso,
erro, aviso ou informação em tela cheia, use a `AppResultScreen`.

## Desenvolvimento

Versão do Flutter fixada em `.fvmrc` (3.41.9).

```bash
fvm flutter pub get
fvm flutter analyze
fvm flutter test
fvm flutter test --coverage   # cobertura mínima: 80% (hoje em 97%)
```

Cobertura é requisito do package: **mínimo de 80% de linhas**. Leia o resultado
com `lcov --summary coverage/lcov.info` ou `genhtml coverage/lcov.info -o coverage/html`.
