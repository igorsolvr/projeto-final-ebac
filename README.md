# Gestão de Estoque em E-commerce — Análise de Dados Olist

Projeto desenvolvido na formação de **Análise de Dados da EBAC**. O trabalho utiliza dados públicos da Olist para estudar o comportamento das vendas, a sazonalidade da demanda, o desempenho dos produtos e outros fatores relevantes para apoiar decisões de estoque em um e-commerce.

> **Observação importante:** o conjunto de dados da Olist não possui saldos históricos de estoque. Portanto, o projeto analisa demanda, vendas, categorias, clientes, avaliações e comportamento temporal como apoio ao planejamento de estoque, mas não mede diretamente rupturas ou excesso de estoque.

## Sumário

- [1. Contexto do projeto](#1-contexto-do-projeto)
- [2. Problema de negócio](#2-problema-de-negócio)
- [3. Objetivos](#3-objetivos)
- [4. Perguntas de análise](#4-perguntas-de-análise)
- [5. Fonte e escopo dos dados](#5-fonte-e-escopo-dos-dados)
- [6. Tecnologias utilizadas](#6-tecnologias-utilizadas)
- [7. Estrutura do repositório](#7-estrutura-do-repositório)
- [8. Arquitetura e fluxo dos dados](#8-arquitetura-e-fluxo-dos-dados)
- [9. Modelagem dos dados](#9-modelagem-dos-dados)
- [10. Desenvolvimento em SQL](#10-desenvolvimento-em-sql)
- [11. Desenvolvimento em Python](#11-desenvolvimento-em-python)
- [12. Tratamentos e regras de qualidade](#12-tratamentos-e-regras-de-qualidade)
- [13. Dashboard no Looker Studio](#13-dashboard-no-looker-studio)
- [14. Principais destaques do projeto](#14-principais-destaques-do-projeto)
- [15. Como reproduzir o projeto](#15-como-reproduzir-o-projeto)
- [16. Limitações](#16-limitações)
- [17. Conclusão](#17-conclusão)
- [18. Autor](#18-autor)

## 1. Contexto do projeto

A gestão de estoque em e-commerce precisa equilibrar disponibilidade de produtos, demanda dos clientes e custos operacionais. Uma quantidade insuficiente de produtos pode provocar perda de vendas e insatisfação, enquanto estoques elevados aumentam custos de armazenagem e o risco de produtos parados.

Este projeto utiliza o histórico de pedidos da Olist para identificar padrões que possam apoiar decisões relacionadas a:

- planejamento de compras e reposição;
- priorização de categorias e produtos;
- preparação para períodos de maior demanda;
- acompanhamento da experiência do cliente;
- redução de decisões baseadas apenas em percepção.

## 2. Problema de negócio

O problema analisado foi definido da seguinte forma:

> Como utilizar dados históricos de pedidos, itens vendidos, produtos, avaliações e comportamento temporal para apoiar o planejamento de estoque de um e-commerce?

O foco não foi construir um sistema operacional de estoque, mas desenvolver uma base analítica confiável que permita compreender a demanda e orientar futuras decisões de abastecimento.

## 3. Objetivos

### Objetivo geral

Construir uma análise de dados de e-commerce capaz de transformar dados brutos de pedidos em informações úteis para acompanhamento de vendas e apoio à gestão de estoque.

### Objetivos específicos

- importar e organizar os dados da Olist em um banco MySQL;
- tratar valores ausentes, tipos de dados e relacionamentos;
- validar a qualidade dos dados antes das análises;
- criar uma visão analítica com pedidos, itens, produtos, categorias e avaliações;
- realizar análises exploratórias em SQL e Python;
- preparar arquivos específicos para visualização;
- desenvolver um dashboard executivo no Looker Studio;
- documentar decisões, limitações e possibilidades de evolução.

## 4. Perguntas de análise

O projeto foi estruturado para responder, principalmente, às seguintes perguntas:

1. Como as vendas evoluem ao longo do tempo?
2. Existem períodos de maior ou menor demanda?
3. Quais categorias concentram mais itens vendidos e maior valor de vendas?
4. Quais produtos aparecem entre os mais vendidos?
5. Qual é a distribuição dos pedidos por status?
6. Como as avaliações variam entre pedidos e categorias?
7. Quantos clientes, pedidos e itens compõem a base analisada?
8. Quais informações podem apoiar a priorização de produtos e categorias no planejamento de estoque?

## 5. Fonte e escopo dos dados

Foi utilizado o conjunto público [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), disponibilizado no Kaggle.

O conjunto contém dados anonimizados de pedidos realizados em diferentes marketplaces brasileiros. Para este projeto, foram utilizadas cinco fontes principais:

| Fonte original | Tabela utilizada | Finalidade |
|---|---|---|
| `olist_orders_dataset.csv` | `pedidos` | Informações do pedido, cliente, status e datas |
| `olist_order_items_dataset.csv` | `itens_pedido` | Produtos, vendedores, valores e frete por item |
| `olist_products_dataset.csv` | `produtos` | Informações e características dos produtos |
| `product_category_name_translation.csv` | `categorias` | Tradução das categorias para inglês |
| `olist_order_reviews_dataset.csv` | `avaliacoes` | Notas, comentários e datas das avaliações |

### Volumes principais

- **99.441 pedidos** na base de pedidos;
- **112.650 registros de itens vendidos** na base analítica de vendas;
- granularidade de **um registro por pedido** na base de pedidos;
- granularidade de **um registro por item do pedido** na base de vendas.

Para manter consistência entre o EDA, as consultas de negócio e o dashboard, foi definido o período analítico de **01/01/2017 a 31/08/2018**. Nesse recorte, foram encontrados:

- **99.092 pedidos**;
- **109.880 itens vendidos** em pedidos entregues;
- **32.081 produtos diferentes vendidos**;
- **580 pedidos cancelados**;
- **602 pedidos indisponíveis**.

Essa diferença é importante: os primeiros números representam o volume total carregado, enquanto os números do período analítico representam o recorte efetivamente utilizado nas análises de negócio.

Os identificadores são anonimizados e não representam nomes comerciais de produtos ou clientes.

## 6. Tecnologias utilizadas

| Tecnologia | Utilização no projeto |
|---|---|
| Google Sheets | Inspeções e verificações iniciais dos arquivos |
| MySQL Server 8.0 | Armazenamento, tratamento, validação e consultas |
| MySQL Workbench | Execução e organização dos scripts SQL |
| Python | Análise exploratória e preparação das bases |
| Pandas | Manipulação, integração e exportação dos dados |
| Matplotlib e Seaborn | Geração dos gráficos da análise exploratória |
| Jupyter Notebook | Registro reproduzível das etapas em Python |
| Looker Studio | Construção do dashboard interativo |
| Git e GitHub | Versionamento, documentação e entrega do projeto |

O PySpark foi avaliado durante o planejamento, mas não foi utilizado, pois o volume de dados podia ser tratado adequadamente com MySQL e Pandas.

## 7. Estrutura do repositório

```text
projeto-final-ebac/
├── README.md
├── .gitignore
├── imagens_python/
│   ├── 01_total_pedidos_status.png
│   ├── 02_cancelamentos_indisponibilidades.png
│   ├── 03_evolucao_mensal_itens.png
│   ├── 04_categorias_mais_vendidas.png
│   ├── 05_produtos_mais_vendidos.png
│   ├── 06_distribuicao_giro_produtos.png
│   └── 07_nota_media_prazo_entrega.png
└── Projeto/
    ├── 06_analise_exploratoria_python.ipynb
    ├── criacao_base_dashboard.ipynb
    ├── dados/
    │   ├── pedidos.csv
    │   ├── vw_vendas_analitica.csv
    │   ├── base_dashboard_pedidos.csv
    │   ├── base_dashboard_produtos.csv
    │   └── base_dashboard_vendas.csv
    └── scripts sql/
        ├── 01_tratamento.sql
        ├── 02_dados_avaliacoes.sql
        ├── 03_validacao_qualidade.sql
        ├── 04_modelagem_analitica.sql
        └── 05_analises.sql
```

### Descrição dos principais arquivos

| Arquivo | Descrição |
|---|---|
| `01_tratamento.sql` | Estruturação e tratamento inicial das tabelas |
| `02_dados_avaliacoes.sql` | Preparação específica dos dados de avaliações |
| `03_validacao_qualidade.sql` | Consultas de validação, nulos, duplicidades e integridade |
| `04_modelagem_analitica.sql` | Criação da camada analítica integrada |
| `05_analises.sql` | Consultas utilizadas na exploração e geração de insights |
| `06_analise_exploratoria_python.ipynb` | Análise exploratória complementar em Python |
| `criacao_base_dashboard.ipynb` | Criação e exportação das bases do Looker Studio |
| `pedidos.csv` | Exportação da camada de pedidos |
| `vw_vendas_analitica.csv` | Exportação da visão analítica de vendas |
| `base_dashboard_pedidos.csv` | Base de pedidos preparada para o dashboard |
| `base_dashboard_produtos.csv` | Base de produtos e categorias preparada para o dashboard |
| `base_dashboard_vendas.csv` | Base detalhada de vendas preparada para o dashboard |

A pasta `.venv` não faz parte do repositório. Ela contém apenas o ambiente virtual local e está configurada no `.gitignore`.

## 8. Arquitetura e fluxo dos dados

O fluxo do projeto foi organizado em seis etapas principais:

```mermaid
flowchart TD
    A["Arquivos CSV da Olist"] --> B["Importação e tratamento no MySQL"]
    B --> C["Validação e criação da visão analítica"]
    C --> D["Análise e transformação com Python/Pandas"]
    D --> E["Bases CSV tratadas para o Looker Studio"]
    E --> F["Dashboard executivo e relatório de insights"]
```

## 9. Modelagem dos dados

As tabelas foram relacionadas utilizando os identificadores presentes no conjunto da Olist.

### Relacionamentos principais

- `pedidos` se relaciona com `itens_pedido` por meio do identificador do pedido;
- `itens_pedido` se relaciona com `produtos` pelo identificador do produto;
- `produtos` se relaciona com `categorias` pelo nome técnico da categoria;
- `pedidos` se relaciona com `avaliacoes` pelo identificador do pedido.

### Granularidade

A granularidade foi controlada para evitar contagens duplicadas:

- a base de pedidos possui um registro por pedido;
- a base de vendas possui um registro por item do pedido;
- as avaliações foram reduzidas para uma avaliação por pedido antes da integração analítica.

### Chaves e tipos

- identificadores foram armazenados como `VARCHAR(50)`;
- campos temporais foram convertidos para `DATETIME`;
- a tabela de itens utiliza uma chave primária composta para representar corretamente cada item dentro de um pedido;
- campos de categoria foram definidos como `VARCHAR(100)`;
- valores numéricos de preço e frete foram preservados para agregações financeiras.

## 10. Desenvolvimento em SQL

### 10.1 Tratamento inicial — `01_tratamento.sql`

O primeiro script organiza a estrutura utilizada no banco e realiza os tratamentos iniciais necessários para que os dados possam ser consultados de maneira consistente.

Principais atividades:

- criação e ajuste das tabelas;
- definição das chaves primárias;
- definição dos tamanhos dos identificadores;
- conversão de campos temporais;
- tratamento de campos vazios durante a importação;
- preparação dos relacionamentos entre pedidos, itens, produtos e categorias.


#### Tratamento de datas vazias

Após a importação para o MySQL, os campos de data vazios foram convertidos para `NULL` e as colunas temporais foram ajustadas para o tipo `DATETIME`.


```sql
UPDATE pedidos
SET
    order_approved_at = NULLIF(order_approved_at, ''),
    order_delivered_carrier_date = NULLIF(order_delivered_carrier_date, ''),
    order_delivered_customer_date = NULLIF(order_delivered_customer_date, ''),
    order_estimated_delivery_date = NULLIF(order_estimated_delivery_date, '');

ALTER TABLE pedidos
MODIFY order_purchase_timestamp DATETIME,
MODIFY order_approved_at DATETIME,
MODIFY order_delivered_customer_date DATETIME;
```


> Datas confiáveis são necessárias para analisar sazonalidade, tempo de entrega e períodos de maior demanda. Sem esse tratamento, o planejamento de reposição poderia ser baseado em datas inválidas.

#### Preservação da granularidade dos itens

Confirma que a combinação entre pedido e número do item é única e cria uma chave primária composta.

```sql
SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT CONCAT(order_id, '-', order_item_id)) AS itens_unicos
FROM itens_pedido;

ALTER TABLE itens_pedido
ADD PRIMARY KEY (order_id, order_item_id);
```


> Um pedido pode conter vários produtos. Preservar cada item separadamente permite calcular corretamente a quantidade vendida e o giro dos produtos.

### 10.2 Avaliações — `02_dados_avaliacoes.sql`

O segundo script prepara a tabela de avaliações.

Principais atividades:

- ajuste dos campos de data das avaliações;
- organização das notas e comentários;
- validação da relação entre avaliação e pedido;
- preparação para a seleção de uma avaliação por pedido.

#### Limpeza durante a carga das avaliações

Remove espaços desnecessários, converte campos vazios em nulos e padroniza a data da avaliação.

```sql
SET
    review_score = NULLIF(TRIM(@review_score), ''),
    review_comment_title = NULLIF(TRIM(@review_comment_title), ''),
    review_comment_message = NULLIF(TRIM(@review_comment_message), ''),
    review_creation_date = STR_TO_DATE(
        NULLIF(TRIM(@review_creation_date), ''),
        '%Y-%m-%d %H:%i:%s'
    );
```

> A nota do cliente complementa a análise de vendas. Produtos com grande demanda, mas avaliações ruins, exigem atenção antes de uma estratégia de reposição mais agressiva.

### 10.3 Qualidade dos dados — `03_validacao_qualidade.sql`

Antes da análise, foram executadas consultas de qualidade para verificar:

- quantidade de registros em cada tabela;
- presença de valores nulos em campos importantes;
- duplicidade de identificadores;
- integridade entre pedidos e itens;
- integridade entre produtos e categorias;
- consistência das datas do ciclo do pedido;
- valores de preço e frete;
- distribuição dos status de pedido;
- intervalo das notas de avaliação.

Essa etapa foi mantida separada das análises para distinguir problemas de qualidade de padrões reais do negócio.

#### Validação dos valores monetários

Identifica preços e fretes ausentes ou incompatíveis com as regras esperadas.

```sql
SELECT
    SUM(price IS NULL) AS precos_nulos,
    SUM(price <= 0) AS precos_invalidos,
    SUM(freight_value IS NULL) AS fretes_nulos,
    SUM(freight_value < 0) AS fretes_invalidos
FROM itens_pedido;
```

> Valores incorretos poderiam distorcer o GMV, o preço médio e a priorização financeira das categorias.

#### Coerência do ciclo do pedido

Procura pedidos cuja data de entrega é anterior à data da compra.

```sql
SELECT
    COUNT(*) AS entregas_inconsistentes
FROM pedidos
WHERE order_delivered_customer_date < order_purchase_timestamp;
``` 

> Validar a sequência temporal evita que erros de cadastro sejam interpretados como desempenho logístico real.

### 10.4 Modelagem analítica — `04_modelagem_analitica.sql`

O quarto script cria a visão analítica utilizada nas etapas seguintes. A modelagem reúne dados de:

- pedidos;
- itens vendidos;
- produtos;
- categorias traduzidas;
- avaliações.

A visão facilita as consultas e reduz a necessidade de repetir diversos `JOINs` em cada análise.

#### Consolidação das avaliações por pedido

reúne possíveis avaliações múltiplas e mantém uma linha por pedido.

```sql
CREATE OR REPLACE VIEW vw_avaliacao_pedido AS
SELECT
    order_id,
    ROUND(AVG(review_score), 2) AS review_score,
    COUNT(*) AS quantidade_avaliacoes
FROM avaliacoes
GROUP BY order_id;
```

> Impede que pedidos com mais de uma avaliação recebam peso indevido nos indicadores de satisfação.

#### Construção da visão analítica

Integra pedidos, itens, produtos e avaliações em uma visão com uma linha para cada item vendido.

```sql
CREATE OR REPLACE VIEW vw_vendas_analitica AS
SELECT
    p.order_id,
    p.customer_id,
    p.order_status,
    p.order_purchase_timestamp,
    ip.order_item_id,
    ip.product_id,
    ip.price,
    ip.freight_value,
    pr.product_category_name,
    a.review_score
FROM pedidos p
INNER JOIN itens_pedido ip
    ON p.order_id = ip.order_id
LEFT JOIN produtos pr
    ON ip.product_id = pr.product_id
LEFT JOIN vw_avaliacao_pedido a
    ON p.order_id = a.order_id;
```

> Essa visão permite relacionar demanda, categoria, valor, situação do pedido e satisfação do cliente sem repetir toda a modelagem em cada consulta.

### 10.5 Análises — `05_analises.sql`

O último arquivo SQL concentra as consultas analíticas do projeto. Elas foram selecionadas para manter uma complexidade compatível com o nível do curso e, ao mesmo tempo, responder às perguntas de negócio.

Os principais grupos de análise são:

- visão geral de pedidos, clientes, itens e valores;
- evolução temporal de pedidos e vendas;
- distribuição dos status dos pedidos;
- desempenho por categoria;
- produtos mais vendidos;
- comportamento das avaliações;
- informações relevantes para priorização de estoque.

#### Evolução mensal da demanda

Calcula pedidos, itens e valor dos produtos por mês dentro do período definido.

```sql
SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS ano_mes,
    COUNT(DISTINCT order_id) AS pedidos_entregues,
    COUNT(*) AS itens_vendidos,
    ROUND(SUM(price), 2) AS valor_produtos
FROM vw_vendas_analitica
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-09-01'
GROUP BY DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
ORDER BY ano_mes;
```

> A evolução mensal evidencia sazonalidade e ajuda a antecipar períodos em que o estoque pode precisar de reforço.

#### Classificação do giro dos produtos

Agrupa os produtos conforme a quantidade vendida.

```sql
SELECT
    product_id,
    CASE
        WHEN COUNT(*) = 1 THEN '1 item'
        WHEN COUNT(*) = 2 THEN '2 itens'
        WHEN COUNT(*) BETWEEN 3 AND 5 THEN '3 a 5 itens'
        WHEN COUNT(*) BETWEEN 6 AND 10 THEN '6 a 10 itens'
        ELSE 'Mais de 10 itens'
    END AS faixa_giro,
    COUNT(*) AS quantidade_vendida
FROM vw_vendas_analitica
WHERE order_status = 'delivered'
GROUP BY product_id
ORDER BY quantidade_vendida DESC;
```

> Produtos de maior giro podem exigir reposição mais frequente, enquanto produtos com baixo giro precisam de acompanhamento para evitar estoque parado.

#### Atraso e experiência do cliente

Compara a nota média de pedidos entregues no prazo e com atraso.

```sql
SELECT
    CASE
        WHEN p.order_delivered_customer_date > p.order_estimated_delivery_date
        THEN 'Atrasado'
        ELSE 'No prazo'
    END AS situacao_entrega,
    COUNT(*) AS total_pedidos,
    ROUND(AVG(a.review_score), 2) AS nota_media
FROM pedidos p
INNER JOIN vw_avaliacao_pedido a
    ON p.order_id = a.order_id
WHERE p.order_delivered_customer_date IS NOT NULL
  AND p.order_estimated_delivery_date IS NOT NULL
GROUP BY situacao_entrega;
```

> A disponibilidade do produto é apenas uma parte da experiência. Atrasos logísticos também influenciam a satisfação e precisam ser considerados junto à estratégia de estoque.

## 11. Desenvolvimento em Python

### 11.1 Análise exploratória — `06_analise_exploratoria_python.ipynb`

O notebook de análise exploratória complementa as consultas SQL com verificações e transformações em Pandas.

Principais etapas:

- importação das bases de pedidos e vendas;
- inspeção das dimensões, colunas e tipos;
- verificação de valores ausentes;
- conversão das colunas de data para `datetime64`;
- tratamento do campo `shipping_limit_date`;
- criação da variável `ano_mes`;
- seleção de uma avaliação por pedido;
- integração entre pedidos, avaliações e vendas;
- criação de tabelas de apoio para produtos mais vendidos;
- criação do campo `categoria_exibicao` para melhorar a leitura das categorias;
- validação dos resultados antes da exportação.

#### Leitura e inspeção das bases

Carrega as duas granularidades e confirma suas dimensões.

```python
pedidos = pd.read_csv("dados/pedidos.csv")
vendas = pd.read_csv("dados/vw_vendas_analitica.csv")

print("Pedidos:", pedidos.shape)
print("Vendas:", vendas.shape)
```

> Separar pedidos e itens evita contar um pedido várias vezes quando ele possui mais de um produto.

#### Padronização das datas

Converte as colunas temporais e transforma valores inválidos em ausentes.

```python
colunas_datas_vendas = [
    "order_purchase_timestamp",
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date",
    "order_estimated_delivery_date",
    "shipping_limit_date"
]

for coluna in colunas_datas_vendas:
    vendas[coluna] = pd.to_datetime(
        vendas[coluna],
        errors="coerce"
    )
```

> Essa padronização viabiliza cálculos temporais e reduz o risco de conclusões incorretas sobre demanda ou entrega.

#### Criação das variáveis analíticas

Cria o período mensal, o tempo de entrega e um indicador de atraso.

```python
pedidos["ano_mes"] = (
    pedidos["order_purchase_timestamp"]
    .dt.to_period("M")
    .dt.to_timestamp()
)

pedidos["tempo_entrega_dias"] = (
    pedidos["order_delivered_customer_date"]
    - pedidos["order_purchase_timestamp"]
).dt.days

pedidos["pedido_atrasado"] = (
    pedidos["order_delivered_customer_date"]
    > pedidos["order_estimated_delivery_date"]
)
```

> As variáveis permitem avaliar sazonalidade e desempenho logístico na mesma estrutura usada para construir o dashboard.

### 11.2 Resultados visuais e interpretação

Os gráficos a seguir foram gerados no notebook de análise exploratória. Além de apresentar os resultados, esta seção registra como cada visual se relaciona com o problema de negócio e quais cuidados devem ser considerados na interpretação.

#### Quantidade de pedidos por status

![Quantidade de pedidos por status](imagens_python/01_total_pedidos_status.png)

> Dos **99.441 pedidos** da base, **96.478 (97,0%)** foram registrados como entregues. Entre os demais status, os mais frequentes foram **enviado (1.107 pedidos)**, **cancelado (625)** e **indisponível (609)**.

Juntos, cancelamentos e indisponibilidades representam **1,24% dos pedidos**. Esse percentual resume o período inteiro, mas não mostra se as ocorrências se concentraram em determinados meses. É isso que o próximo gráfico investiga.

Os status refletem a situação registrada na base. Um pedido marcado como enviado não indica, por si só, falha na entrega, assim como o status indisponível não comprova falta de estoque.

#### Cancelamentos e indisponibilidades por mês

![Cancelamentos e indisponibilidades por mês](imagens_python/02_cancelamentos_indisponibilidades.png)

> As ocorrências variam ao longo do período, com destaque para **84 pedidos indisponíveis em novembro de 2017**. Os cancelamentos atingem níveis mais altos em **fevereiro de 2018, com 73 pedidos**, e em **agosto de 2018, com 84 pedidos**.

Picos de indisponibilidade e cancelamento merecem investigação conjunta com demanda, cadastro, integração de estoque e capacidade operacional. Esse acompanhamento pode ajudar a antecipar períodos que exigem maior controle de disponibilidade.

***A base não informa o motivo detalhado de cada status nem o saldo de estoque. Portanto, indisponibilidade não deve ser apresentada automaticamente como ruptura de estoque.***

#### Evolução mensal dos itens vendidos

![Evolução mensal dos itens vendidos](imagens_python/03_evolucao_mensal_itens.png)

> A quantidade de itens vendidos cresce ao longo de 2017, saindo de **913 itens em janeiro** e alcançando o pico de **8.475 itens em novembro**. Em 2018, o volume permanece em um patamar elevado, entre aproximadamente 7 mil e 8 mil itens por mês no período analisado.

A evolução temporal permite reconhecer mudanças no nível de demanda e preparar compras, fornecedores e cobertura de estoque antes dos meses de maior movimento. O pico de novembro reforça a importância de considerar eventos sazonais no planejamento.

O crescimento das vendas não informa, sozinho, a causa da variação. Promoções, entrada de vendedores, ampliação do catálogo e outros fatores podem ter contribuído para o resultado.

#### Categorias com maior quantidade vendida

![Categorias com maior quantidade vendida](imagens_python/04_categorias_mais_vendidas.png)

> **Cama, Mesa e Banho** lidera o ranking, com **10.945 itens**, seguida por **Beleza e Saúde**, com **9.422**, e **Esporte e Lazer**, com **8.414**. As dez categorias exibidas concentram aproximadamente **64% dos itens entregues** no período.

A concentração ajuda a identificar categorias prioritárias para acompanhamento de demanda, negociação com fornecedores e definição de níveis de serviço.

Produtos da mesma categoria podem apresentar comportamentos muito diferentes. A priorização da categoria não substitui a análise individual dos SKUs.

#### Produtos com maior quantidade vendida

![Produtos com maior quantidade vendida](imagens_python/05_produtos_mais_vendidos.png)

> O produto mais vendido registra **520 itens**, seguido por produtos com **484** e **477 itens**. Mesmo assim, os dez primeiros produtos representam apenas cerca de **3,5% dos itens entregues**, mostrando que as vendas estão distribuídas por muitos códigos.

Os produtos do topo podem exigir monitoramento frequente e ciclos de reposição mais curtos. Ao mesmo tempo, a baixa participação conjunta do Top 10 mostra que o planejamento não pode ignorar o restante do sortimento.

Os identificadores são anonimizados e não permitem reconhecer os nomes comerciais. Quantidade vendida também não equivale, necessariamente, a maior receita ou margem.

#### Distribuição do giro dos produtos

![Distribuição do giro dos produtos](imagens_python/06_distribuicao_giro_produtos.png)

> Dos **32.081 produtos vendidos**, **17.639** aparecem com apenas um item e **5.639** com dois itens. Assim, **23.278 produtos**, ou **72,56% do total**, venderam no máximo duas unidades no período analisado.

O resultado evidencia uma cauda longa de produtos com baixa saída e reforça a necessidade de políticas diferentes de reposição. Itens de maior giro podem receber revisão frequente, enquanto itens de baixa saída pedem compras mais cautelosas.

Baixo volume vendido não comprova excesso de estoque. Para essa conclusão seriam necessários dados de saldo, entrada no catálogo, compras, custos e cobertura.

#### Nota média por cumprimento do prazo de entrega

![Nota média por cumprimento do prazo de entrega](imagens_python/07_nota_media_prazo_entrega.png)

> Os **88.168 pedidos entregues no prazo** apresentam nota média de **4,29**, enquanto os **7.662 pedidos atrasados** registram média de **2,57**. A diferença é de **1,72 ponto**.

Disponibilidade e reposição precisam estar integradas ao desempenho logístico. Uma estratégia de estoque só gera valor ao cliente quando o produto também é processado e entregue dentro do prazo esperado.

O gráfico demonstra associação entre atraso e avaliação mais baixa, mas não prova que o prazo seja a única causa da nota recebida.

### 11.3 Preparação do dashboard — `criacao_base_dashboard.ipynb`

O segundo notebook transforma as bases analíticas em arquivos específicos para o Looker Studio.

Foram geradas bases com granularidades diferentes para evitar erros de agregação:

- base de pedidos para status, clientes, datas e avaliações;
- base de vendas para itens, categorias, produtos, preços e fretes;
- base de produtos para rankings e análises de desempenho.

Os arquivos foram exportados em `UTF-8-SIG`, garantindo melhor compatibilidade com acentuação e ferramentas de visualização.

## 12. Tratamentos e regras de qualidade

As principais decisões tomadas durante o projeto foram:

| Situação | Tratamento adotado | Motivo |
|---|---|---|
| Datas vazias | Conversão para `NULL` com `NULLIF` | Evitar erros de importação e preservar ausência real |
| Identificadores | Uso de `VARCHAR(50)` | Manter códigos alfanuméricos sem transformação |
| Itens de pedido | Chave primária composta | Um mesmo pedido pode possuir vários itens |
| Avaliações duplicadas por pedido | Seleção de uma avaliação por pedido | Evitar multiplicação de linhas após o `JOIN` |
| Categorias sem tradução | Campo de exibição com alternativa | Evitar categorias vazias nos gráficos |
| Pedidos e vendas | Bases separadas por granularidade | Evitar duplicação de pedidos e clientes |
| Arquivos de dashboard | Exportação em `UTF-8-SIG` | Garantir leitura correta de caracteres especiais |
| Ambiente Python | Exclusão da `.venv` no Git | Evitar arquivos locais e dependências desnecessárias |

## 13. Dashboard no Looker Studio

### Indicadores principais

- total de pedidos;
- total de clientes;
- quantidade de itens vendidos;
- GMV — valor bruto das vendas;
- nota média das avaliações.

### Acesso ao dashboard

> [Adicionar aqui o link público ou compartilhável do Looker Studio.](https://datastudio.google.com/reporting/a9a2513c-2821-44fb-a2ce-85086cc97849)

```text
LINK_DO_DASHBOARD
```

## 14. Principais destaques do projeto

### Resultados quantitativos do período analisado

No recorte de **janeiro de 2017 a agosto de 2018**, os principais resultados utilizados como referência no EDA foram:

| Indicador | Resultado | Relação com o tema |
|---|---:|---|
| Pedidos | 99.092 | Dimensão geral da operação analisada |
| Itens vendidos | 109.880 | Volume efetivamente realizado |
| Pedidos cancelados | 580 | Indício de perda operacional, sem atribuição automática ao estoque |
| Pedidos indisponíveis | 602 | Possível sinal de estoque ou sincronização, mas não comprova ruptura |
| Produtos vendidos | 32.081 | Diversidade do catálogo com vendas |
| Produtos de baixo giro | 23.278 | Produtos que venderam no máximo dois itens |
| Participação do baixo giro | 72,56% | Indica forte concentração de produtos com pouca saída |

O principal destaque relacionado ao estoque é a presença de **23.278 produtos de baixo giro**, equivalentes a **72,56% dos produtos vendidos**. Esse resultado sugere a necessidade de diferenciar políticas de reposição: produtos de maior giro podem demandar acompanhamento frequente, enquanto produtos de baixa saída exigem cautela para reduzir o risco de estoque parado.

Os **602 pedidos indisponíveis** foram tratados como um indicador para investigação. Como a base não possui saldo de estoque nem motivo detalhado da indisponibilidade, esse status não foi apresentado como prova direta de ruptura.

### Base analítica com granularidade controlada

O projeto diferencia corretamente dados de pedidos e dados de itens. Essa separação é essencial para que indicadores como pedidos, clientes, itens vendidos e GMV não sejam calculados com duplicidade.

### Pipeline completo de dados

O trabalho cobre todas as etapas principais de um projeto de análise:

1. dados brutos;
2. banco de dados;
3. tratamento;
4. validação;
5. modelagem;
6. análise exploratória;
7. preparação das bases;
8. visualização;
9. documentação.

### Integração entre SQL e Python

O MySQL foi utilizado para estruturação, integridade, tratamento e consultas. O Python foi empregado para análise complementar, transformação e exportação. A divisão evita concentrar todo o processo em uma única ferramenta.

### Controle de duplicidades nas avaliações

A seleção de uma avaliação por pedido impede que o cruzamento entre tabelas multiplique registros e altere indicadores como quantidade de pedidos, itens e nota média.

### Preparação específica para o dashboard

As bases foram exportadas de acordo com a granularidade de cada análise. Isso melhora o desempenho do dashboard e reduz o risco de métricas incorretas.

### Análise aplicável ao planejamento de estoque

Mesmo sem informações diretas de estoque, o histórico de vendas permite identificar:

- períodos de maior demanda;
- categorias e produtos prioritários;
- concentração das vendas;
- possíveis necessidades de preparação para sazonalidades;
- segmentos que merecem acompanhamento conjunto de vendas e avaliações.

### Ações recomendadas

- reforçar a disponibilidade dos produtos líderes de vendas;
- antecipar o planejamento de estoque para novembro e os demais períodos de alta;
- estabelecer estoques de segurança para categorias com demanda elevada e maior prazo de entrega;
- monitorar separadamente atrasos logísticos e indisponibilidade de produtos;
- utilizar previsões de demanda como apoio à reposição, sem tratá-las como valores definitivos.

## 15. Como reproduzir o projeto

### Pré-requisitos

- MySQL Server 8.0 ou superior;
- MySQL Workbench;
- Python 3.10 ou superior;
- Jupyter Notebook;
- bibliotecas `pandas`, `numpy`, `matplotlib` e `seaborn`;
- acesso ao Looker Studio para recriar o dashboard.

### 1. Obter o conjunto de dados

Baixe os arquivos no [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) e mantenha os arquivos originais em uma pasta local.

### 2. Configurar o MySQL

Crie uma conexão no MySQL Workbench e ajuste, quando necessário, os caminhos utilizados para importar os arquivos CSV. Caminhos absolutos variam de acordo com o computador.

### 3. Executar os scripts SQL

Execute os arquivos na seguinte ordem:

```text
01_tratamento.sql
02_dados_avaliacoes.sql
03_validacao_qualidade.sql
04_modelagem_analitica.sql
05_analises.sql
```

Não execute os scripts fora de ordem, pois as etapas seguintes dependem das tabelas e estruturas anteriores.

### 4. Criar o ambiente Python

Exemplo de criação de ambiente virtual:

```bash
python -m venv .venv
```

Ativação no Windows:

```bash
.venv\Scripts\activate
```

Instalação das dependências principais:

```bash
pip install pandas numpy matplotlib seaborn jupyter
```

### 5. Executar os notebooks

Execute primeiro:

```text
06_analise_exploratoria_python.ipynb
```

Depois execute:

```text
criacao_base_dashboard.ipynb
```

Os caminhos de leitura e gravação dos arquivos podem precisar de ajustes conforme a estrutura local de pastas.

## 16. Limitações

- O conjunto não contém níveis ou movimentações reais de estoque.
- Não é possível afirmar diretamente que houve ruptura de estoque.
- Os produtos são identificados por códigos anonimizados e não possuem nomes comerciais.
- Não existem informações detalhadas sobre custos, margem de lucro ou rentabilidade.
- Promoções e campanhas de marketing não estão identificadas diretamente.
- Os dados representam um período histórico específico e não refletem o cenário atual do e-commerce.
- Relações entre vendas e estoque devem ser interpretadas como apoio ao planejamento, não como comprovação de causalidade.

## 17. Conclusão

O projeto demonstra como dados transacionais podem ser transformados em uma estrutura analítica organizada e utilizada para apoiar decisões de negócio. A combinação de MySQL, Python, Pandas e Looker Studio permitiu construir um fluxo completo, desde o tratamento das fontes até a visualização dos indicadores.

O principal resultado técnico foi a criação de bases confiáveis, com granularidades definidas e regras de qualidade documentadas. Do ponto de vista de negócio, o projeto permite acompanhar padrões de demanda, produtos, categorias, clientes e avaliações, fornecendo uma base para futuras análises de previsão e gestão de estoque.

## 18. Autor

**Igor Oliveira**  
Projeto desenvolvido para fins acadêmicos na formação de Análise de Dados da EBAC.

