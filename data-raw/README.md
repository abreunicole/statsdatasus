# Créditos e Reprodutibilidade do Logo (`statsdatasus`)

## Referência Histórica: Os Experimentos de São Paulo (1902–1903)

O logotipo hexagonal do pacote **`statsdatasus`** presta homenagem aos experimentos históricos conduzidos pelo médico sanitarista **Emílio Ribas** (então diretor do Serviço Sanitário do Estado de São Paulo) e pelo cientista **Adolpho Lutz** no **Hospital de Isolamento de São Paulo** (atual Instituto de Infectologia Emílio Ribas), entre dezembro de 1902 e maio de 1903.

Inspirados pelos achados recentes de Carlos Finlay e da Comissão Reed em Cuba, Ribas e Lutz delinearam um experimento controlado para testar definitivamente duas hipóteses concorrentes sobre a transmissão da febre amarela: a **teoria vetorial** (transmissão pela picada do mosquito *Stegomyia fasciata*, atual *Aedes aegypti*) e a **teoria do contágio direto/fômites** (contato com roupas e secreções de doentes).

Para demonstrar publicamente a segurança e a validade da hipótese vetorial, os próprios Emílio Ribas e Adolpho Lutz participaram como voluntários na primeira etapa de inoculação por mosquitos infectados. Na etapa seguinte, estruturaram o isolamento experimental em ambientes protegidos por telas milimétricas à prova de insetos:

* **Câmara Esquerda (Exposição ao Vetor):** Voluntários expostos a espécimes de *Stegomyia fasciata* previamente alimentados em pacientes com febre amarela desenvolveram a doença (representados pelos pontos vermelhos e pela curva epidemiológica dourada), comprovando o papel do vetor.
* **Câmara Direita (Fômites Isolados por Tela Milimétrica):** Voluntários alojados em ambiente rigorosamente telado (representado pela malha azul-clara), dormindo em lençóis e vestindo roupas contaminadas por secreções de pacientes em fase aguda — mas sem a presença de mosquitos — permaneceram completamente saudáveis (representado pelo círculo de controle nulo), refutando definitivamente o contágio por fômites e inaugurando o controle vetorial moderno na saúde pública brasileira.

## Significado dos Elementos Gráficos

* **Moldura e Faixa Inferior (`#001437`):** Azul-marinho institucional que delimita o formato padrão de *hex sticker* dos pacotes R.
* **Divisória Central Tracejada (`#e0a800`):** Representa a tela milimétrica de proteção utilizada nas enfermarias experimentais de 1903 para barrar a passagem do *Aedes aegypti*.
* **Pontos Vermelhos (`#d00000`) e Curva Dourada:** Simbolizam a ocorrência empírica dos casos confirmados no grupo exposto ao vetor e a inferência estatística extraída a partir de dados observacionais e experimentais.

## Como Reproduzir o Logo

O logotipo é gerado de forma 100% programática e reprodutível sem dependências externas pesadas:

### Opção 1: Via R (`data-raw/logo.R`)
No Console do R, a partir da raiz do repositório `statsdatasus`, execute:

```r
source("data-raw/logo.R")
```

Esse script gera o vetor escalável em `man/figures/logo.svg` e, caso o pacote `rsvg` esteja instalado (`install.packages("rsvg")`), converte-o automaticamente para `man/figures/logo.png` (`518 x 600` pixels).

### Opção 2: Via Python + R (`data-raw/logo.py`)
Caso utilize o gerador em Python no terminal:

```bash
python data-raw/logo.py
Rscript -e 'rsvg::rsvg_png("man/figures/logo.svg", "man/figures/logo.png", width = 518, height = 600)'
```

## Referências Bibliográficas

1. **Ribas, E.** (1903). *O Mosquito considerado como agente da propagação da febre amarela*. São Paulo: Typographia do "Diario Official" / Serviço Sanitário do Estado de São Paulo.
2. **Lutz, A.** (1903). *Relatório sobre as experiências relativas à transmissão da febre amarela pelo Stegomyia fasciata*. Revista Médica de São Paulo, 6(15), 315–322.
3. **Benchimol, J. L.** (1999). *Dos micróbios aos mosquitos: febre amarela e a revolução pasteuriana no Brasil*. Rio de Janeiro: Editora Fiocruz / Editora UFRJ.