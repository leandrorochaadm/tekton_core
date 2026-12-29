# Demonstração dos gráficos do tekton_core

Galeria web com os quatro gráficos do pacote, todos com dados fictícios.

## O que mostra

| Gráfico | Exemplo | O que dá para trocar |
|---|---|---|
| Barras (`AppBarChart`) | gasto de uma casa por mês | 6 ou 12 meses |
| Linha (`AppLineChart`) | peso de uma pessoa por dia, com `startAtZero: false` | 7 ou 30 dias |
| Rosca (`AppDonutChart`) | orçamento do mês por categoria | outubro ou novembro |
| Ranking (`AppRankingBars`) | produtos mais vendidos de um mercado | semana ou mês; manter a ordem da lista |

No topo da tela:

- **Marca** (white label): Pinho, Brasa ou Anil, para ver os mesmos gráficos seguirem outra paleta.
- **Aparência**: claro, escuro ou o padrão do aparelho.
- **Reduzir movimento**: mostra os gráficos prontos, sem animação.

Em tela larga (navegador no computador), o app fica numa coluna central de 480 px (`AppWidthFrame`).

## Como rodar

```bash
cd example
fvm flutter pub get
fvm flutter run -d chrome
```

## Como testar

Dentro de `example/`:

```bash
fvm flutter test
```

## Dados de exemplo

Ficam em `lib/data/` (`example/lib/data/` na raiz do repositório), um arquivo por gráfico, nunca dentro das telas:

- `mock_spending.dart`: barras;
- `mock_weight.dart`: linha;
- `mock_budget.dart`: rosca;
- `mock_sales.dart`: ranking.

As cores das marcas também são dados e ficam em `lib/data/demo_brands.dart`.

## Pastas

```
example/
├── lib/
│   ├── main.dart        # ponto de entrada
│   ├── app/             # app (tema, idioma, coluna) e as opções do topo
│   ├── data/            # dados fictícios e marcas
│   └── screens/         # a galeria
│       └── sections/    # um cartão por gráfico, mais a moldura comum (demo_section.dart)
├── test/                # teste da galeria
│   └── sections/        # um teste por gráfico
└── web/                 # arquivos da versão web
```
