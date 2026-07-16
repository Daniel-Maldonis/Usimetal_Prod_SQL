# Modelo de Dados

## Visão Geral

O projeto representa uma operação industrial de usinagem, conectando planejamento, execução da produção, qualidade, manutenção e estoque.

## Tabelas

| Tabela | Finalidade |
| --- | --- |
| `departamentos` | Armazena os setores da fábrica e o custo-hora de cada área. |
| `funcionarios` | Registra operadores, inspetores, analistas e técnicos. |
| `fornecedores` | Controla fornecedores de matéria-prima. |
| `materia_prima` | Controla insumos, estoque, custo unitário e fornecedor. |
| `produtos` | Registra produtos acabados, SKU, preço e consumo de matéria-prima. |
| `maquinas` | Lista máquinas produtivas e sua capacidade nominal. |
| `ordens_producao` | Controla OPs planejadas, produzidas, datas e situação. |
| `apontamentos_producao` | Registra produção por turno, máquina e operador. |
| `qualidade` | Registra inspeções e quantidade aprovada/rejeitada. |
| `refugos` | Detalha motivos de refugo e retrabalho. |
| `manutencoes` | Registra manutenções preventivas, corretivas e preditivas. |
| `estoque_movimentacoes` | Registra movimentações de entrada e saída de estoque. |

## Relacionamentos Principais

- Um departamento possui vários funcionários.
- Um fornecedor pode fornecer várias matérias-primas.
- Um produto utiliza uma matéria-prima principal.
- Uma ordem de produção é criada para um produto.
- Um apontamento de produção pertence a uma OP, uma máquina e um operador.
- Uma inspeção de qualidade pertence a um apontamento.
- Um refugo pertence a uma inspeção de qualidade.
- Uma manutenção pertence a uma máquina e a um técnico.

## Indicadores que o Modelo Permite Calcular

- Produção total por produto, turno, máquina e período.
- Ranking de máquinas por volume produzido ou tempo de parada.
- Produtividade por operador.
- Acurácia entre produção planejada e realizada.
- Índice de refugo e taxa de qualidade.
- Custo estimado de matéria-prima por produto.
- Custo de mão de obra por ordem de produção.
- Estoque crítico e valor financeiro do inventário.
