# tekton_core

Kit base compartilhado entre projetos Flutter: widgets, formatters e utilitários
reaproveitados em mais de um app. Publicado por Git (`ref: main`), sem `pub.dev`.

## Idioma — regra obrigatória

Duas camadas, dois idiomas. Não misture.

### Código: inglês americano

Tudo o que só o desenvolvedor lê é escrito em **inglês americano**:

- nomes de classes, métodos, variáveis, parâmetros, enums, arquivos e diretórios;
- comentários de linha e de bloco;
- doc comments (`///`);
- mensagens de `assert`, nomes de testes e descrições de `group`/`test`;
- mensagens de commit e nomes de branch.

```dart
// ✅ certo
/// Formats the minor unit (1000000) as displayed text ("1.000,000").
///
/// The suffix is drawn by the decoration, never by the controller text.
String format(int value, {bool withSuffix = true}) { ... }

// ❌ errado
/// Formata a menor unidade (1000000) no texto exibido ("1.000,000").
String format(int value, {bool withSuffix = true}) { ... }
```

### Telas: português do Brasil, para leigos

Todo texto que o **usuário final** lê é escrito em **português do Brasil**, em
linguagem que alguém sem conhecimento técnico entende de primeira:

- rótulos, `hintText`, placeholders e títulos;
- textos de botão, mensagens de erro, avisos e confirmações;
- estados vazios e mensagens de carregamento;
- unidades e formatação seguem o padrão brasileiro (`1.000,000 kg`, vírgula
  decimal e ponto de milhar).

```dart
// ✅ certo — código em inglês, texto de tela em português
AppTextField.weight(
  focusNode: focusNode,
  controller: controller,
  hintText: 'Peso',
  errorText: 'Informe um peso maior que zero',
)

// ❌ errado — texto de tela em inglês
AppTextField.weight(hintText: 'Weight', errorText: 'Weight must be positive')
```

Escreva a mensagem que o usuário lê pensando em quem não é da área: prefira
"Não foi possível salvar. Tente de novo." a "Erro 500 na requisição".

### Onde a regra não se aplica

Documentação de projeto voltada a quem desenvolve — `README.md`, `CHANGELOG.md`,
`CLAUDE.md` e os planos em `temp/plan/` — permanece em português, como já está hoje.

## Estrutura

- `lib/tekton_core.dart` — barrel; **único** ponto de `export` do package.
- `lib/src/theme/` — tema, paleta (`TektonPalette`), tokens (`tokens.dart`), `AppMotion` e `theme_context`.
- `lib/src/typography/` — famílias e pares de fontes embutidas.
- `lib/src/icons/` — `AppIcons` (Phosphor embutido como fonte).
- `lib/src/components/` — componentes prontos (botões, listas, cards, seleção, retorno, folhas, navegação).
- `lib/src/motion/` — widgets de movimento (`PressScale`, `Reveal`, `ShakeOnError`…).
- `lib/src/craft/` — acabamento (sombras, linha fina, números tabulares…).
- `lib/src/effects/` — efeitos de fundo e textura.
- `lib/src/formatters/` — formatters de entrada (`TextInputFormatter`) e presets.
- `lib/src/widgets/` — widgets de base (campos de texto e senha, fonte grande, entrada escalonada).
- `lib/src/screens/` — telas prontas (autenticação, resultado), só visual: dados entram, ações saem por callback.
- `test/` — espelha a estrutura de `lib/src/`.

Dentro de `lib/src/`, os imports são **relativos**. Só o barrel é importado pelos
apps consumidores.

## Telas e widgets — skill `flutter-ui-design` (obrigatório)

- **Sempre** usar a skill `flutter-ui-design` ao criar ou alterar qualquer widget, componente ou tela pronta do
  pacote, mesmo sem pedido: modo criar (novo), redesenhar (alterado) ou auditar (revisão).
- O pacote já tem tema aprovado: a skill começa no Passo 3 (movimento), sem perguntar direção nem gerar prévia; token
  novo vai para `lib/src/theme/tokens.dart`.
- O `scaffold.py kit` não roda aqui; os modelos da skill (`templates/kit/`, `templates/screens/`) servem de
  base e são adaptados para `lib/src/`, com imports relativos.

## Delight em todo widget, por padrão (obrigatório)

- **Todo widget do pacote** (campo, botão, seleção, lista, cartão, folha, navegação, tela pronta) nasce com delight
  no estilo Duolingo, com juiciness, **ligado por padrão**: o app não configura nada para ganhar o efeito.
- Personalidade **brincalhona** (`AppMotion()`): toque com mola e vibração (`PressScale`, `AppHaptic`), troca de
  valor animada (`IconSwap`), foco com brilho (`FocusGlow`), erro com tremor (`ShakeOnError`), entrada escalonada
  (`StaggeredEntrance`), sucesso com check animado e confete só em conquista, carregamento e vazio animados.
  `AppMotion.calm()` só com pedido explícito do dono.
- Widget novo ou alterado sem efeito não é entregue: nada de "só funcional, enfeita depois". Reaproveitar os efeitos
  do próprio pacote antes de criar outro.
- Desligar é a exceção, nunca o padrão: só por parâmetro explícito e documentado, e sempre com **reduzir movimento**
  ligado no aparelho (estado final na hora, sem animação).
- Todo widget com efeito tem teste: o efeito acontece por padrão e não acontece com reduzir movimento.

## White label — nada fixo (obrigatório)

Os widgets e as telas do pacote são usados em projetos white label (a mesma base com marcas diferentes). Por isso,
**nunca** cor, fonte ou tamanho hard coded:

- **Cor** só do tema: `context.colors` (papéis do `ColorScheme`), `context.status`, `context.tone(...)`. Nunca
  `Colors.*` (exceto `transparent`), `Color(0x...)`, hex ou referência direta a uma paleta
  (`TektonPalette.financialSober`) dentro de widget ou tela.
- **Fonte** só do tema: `context.text` (`textTheme`), `AppTypography`, `context.figures`. Nunca `fontSize`,
  `fontFamily` ou `fontWeight` com valor fixo; para destacar, usar o peso de outro estilo do tema.
- **Tamanho, espaço, raio, opacidade e duração** só pelos tokens (`AppSpacing`, `AppRadius`, `AppSizes`,
  `AppInsets`, `AppMotion`). Faltou um token: criar em `lib/src/theme/tokens.dart` antes de usar.
- **Logo, imagem e ilustração** entram por parâmetro (`Widget?`); o pacote não guarda asset de marca.
- **Textos de tela** em pt-BR com padrão trocável pelo app.
- Toda tela pronta tem teste desenhando com duas paletas diferentes e conferindo que a cor vem do tema.

## Qualidade

- `fvm flutter analyze` sem issues e `fvm flutter test` verde antes de qualquer commit.
- Cobertura de linhas **mínima de 80%** (`fvm flutter test --coverage`).
- Lints ativos em `analysis_options.yaml`: `prefer_const_constructors`,
  `prefer_final_locals`, `require_trailing_commas`.
- Linhas com no máximo 120 caracteres.
- Mudança de API pública sobe a versão no `pubspec.yaml` **e** ganha entrada no
  `CHANGELOG.md`, na mesma alteração.
