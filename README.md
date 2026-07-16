# Usimetal Prod SQL

Projeto de banco de dados relacional para controle de produção industrial, inspirado em uma empresa de usinagem e manufatura metalmecânica.

O banco contempla áreas como PCP, chão de fábrica, máquinas, operadores, qualidade, manutenção, estoque, matéria-prima, fornecedores e indicadores de desempenho.

## Objetivo

Criar uma base SQL em MySQL capaz de demonstrar:

- Modelagem relacional com chaves primárias e estrangeiras.
- Cadastro de departamentos, funcionários, fornecedores, matérias-primas, produtos e máquinas.
- Registro de ordens de produção e apontamentos de fábrica.
- Controle de inspeções de qualidade, refugos e retrabalhos.
- Registro de manutenções e movimentações de estoque.
- Consultas gerenciais para análise de produção, qualidade, custos, estoque e performance.

## Estrutura

```text
Usimetal_prod_SQL_apresentavel/
├── README.md
├── sql/
│   ├── 00_executar_tudo.sql
│   ├── 01_create_database.sql
│   ├── 02_create_tables.sql
│   ├── 03_insert_data.sql
│   └── 04_queries.sql
└── docs/
    └── modelo_de_dados.md
```

## Como Executar

1. Abra o MySQL Workbench, DBeaver, HeidiSQL ou outro cliente MySQL.
2. Execute o arquivo `sql/00_executar_tudo.sql`.
3. Depois da carga, execute as consultas do arquivo `sql/04_queries.sql`.

Também é possível executar os arquivos separadamente nesta ordem:

1. `01_create_database.sql`
2. `02_create_tables.sql`
3. `03_insert_data.sql`
4. `04_queries.sql`

## Principais Entidades

- `departamentos`: setores da fábrica.
- `funcionarios`: operadores, inspetores, PCP e manutenção.
- `fornecedores`: fornecedores de matéria-prima.
- `materia_prima`: estoque de insumos industriais.
- `produtos`: peças acabadas fabricadas.
- `maquinas`: equipamentos produtivos.
- `ordens_producao`: planejamento e controle das OPs.
- `apontamentos_producao`: produção real por turno.
- `qualidade`: inspeções realizadas.
- `refugos`: motivos de rejeição e retrabalho.
- `manutencoes`: registros de manutenção.
- `estoque_movimentacoes`: entradas e saídas de estoque.

## Consultas Incluídas

O arquivo `04_queries.sql` contém 50 consultas organizadas por tema:

- Volume de produção.
- Eficiência e uso de máquinas.
- Produtividade de operadores.
- Gestão de PCP.
- Qualidade, refugo e retrabalho.
- Indicadores de performance.
- Custos industriais.
- Estoque e fornecedores.
- Subconsultas, `CASE`, `EXISTS` e `UNION`.

## Tecnologias

- MySQL 8+
- SQL relacional
- Modelagem de dados industrial

## Autor

Daniel Maldonis
