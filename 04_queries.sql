-- =========================================================================
-- 04_QUERIES.SQL
-- Objetivo: Extração de KPIs industriais, PCP, custos, estoque e qualidade.
-- Total: 50 consultas.
-- Banco: MySQL
-- =========================================================================

USE usimetal_prod;

-- =========================================================================
-- BLOCO 1: INDICADORES GERAIS DE PRODUÇÃO E PRODUTOS
-- =========================================================================

-- 1. Quantidade total produzida por produto
SELECT p.nome_produto, SUM(a.pecas_produzidas) AS total_produzido
FROM apontamentos_producao a
INNER JOIN ordens_producao o ON a.id_op = o.id_op
INNER JOIN produtos p ON o.id_produto = p.id_produto
GROUP BY p.nome_produto
ORDER BY total_produzido DESC;

-- 2. Top 3 produtos com maior volume de peças aprovadas
SELECT p.nome_produto, SUM(q.pecas_aprovadas) AS total_aprovado
FROM qualidade q
INNER JOIN apontamentos_producao a ON q.id_apontamento = a.id_apontamento
INNER JOIN ordens_producao o ON a.id_op = o.id_op
INNER JOIN produtos p ON o.id_produto = p.id_produto
GROUP BY p.nome_produto
ORDER BY total_aprovado DESC
LIMIT 3;

-- 3. Produtos menos fabricados
SELECT p.nome_produto, COALESCE(SUM(a.pecas_produzidas), 0) AS total_produzido
FROM produtos p
LEFT JOIN ordens_producao o ON p.id_produto = o.id_produto
LEFT JOIN apontamentos_producao a ON o.id_op = a.id_op
GROUP BY p.nome_produto
ORDER BY total_produzido ASC;

-- 4. Produção total por mês e ano
SELECT YEAR(a.data_turno) AS ano, MONTH(a.data_turno) AS mes, SUM(a.pecas_produzidas) AS volume_mensal
FROM apontamentos_producao a
GROUP BY YEAR(a.data_turno), MONTH(a.data_turno)
ORDER BY ano DESC, mes DESC;

-- 5. Volume de produção por turno
SELECT a.turno, SUM(a.pecas_produzidas) AS total_turno
FROM apontamentos_producao a
GROUP BY a.turno
ORDER BY total_turno DESC;

-- =========================================================================
-- BLOCO 2: EFICIÊNCIA, OCUPAÇÃO E DESEMPENHO DE MÁQUINAS
-- =========================================================================

-- 6. Total de peças produzidas por máquina
SELECT m.tag_maquina, m.nome_maquina, SUM(a.pecas_produzidas) AS pecas_maquina
FROM apontamentos_producao a
INNER JOIN maquinas m ON a.id_maquina = m.id_maquina
GROUP BY m.tag_maquina, m.nome_maquina
ORDER BY pecas_maquina DESC;

-- 7. Máquinas com maior tempo acumulado de parada
SELECT m.tag_maquina, m.nome_maquina, SUM(a.tempo_parada_minutos) AS total_minutos_parado
FROM apontamentos_producao a
INNER JOIN maquinas m ON a.id_maquina = m.id_maquina
WHERE a.tempo_parada_minutos > 0
GROUP BY m.tag_maquina, m.nome_maquina
ORDER BY total_minutos_parado DESC;

-- 8. Principais motivos de parada
SELECT a.motivo_parada, COUNT(*) AS ocorrencias, SUM(a.tempo_parada_minutos) AS minutos_perdidos
FROM apontamentos_producao a
WHERE a.motivo_parada <> 'Nenhum'
GROUP BY a.motivo_parada
ORDER BY minutos_perdidos DESC;

-- 9. Média de parada por tipo de máquina
SELECT m.tipo_maquina, AVG(a.tempo_parada_minutos) AS media_parada_minutos
FROM apontamentos_producao a
INNER JOIN maquinas m ON a.id_maquina = m.id_maquina
GROUP BY m.tipo_maquina;

-- 10. Máquinas com manutenção registrada
SELECT DISTINCT m.tag_maquina, m.nome_maquina
FROM maquinas m
WHERE EXISTS (
    SELECT 1 FROM manutencoes mn WHERE mn.id_maquina = m.id_maquina
);

-- =========================================================================
-- BLOCO 3: PRODUTIVIDADE E DESEMPENHO DE OPERADORES
-- =========================================================================

-- 11. Ranking de operadores por volume bruto de produção
SELECT f.nome AS operador, SUM(a.pecas_produzidas) AS volume_produzido
FROM apontamentos_producao a
INNER JOIN funcionarios f ON a.id_operador = f.id_funcionario
GROUP BY f.nome
ORDER BY volume_produzido DESC;

-- 12. Operadores com maior média de paradas nos turnos
SELECT f.nome AS operador, AVG(a.tempo_parada_minutos) AS media_minutos_parada
FROM apontamentos_producao a
INNER JOIN funcionarios f ON a.id_operador = f.id_funcionario
GROUP BY f.nome
ORDER BY media_minutos_parada DESC;

-- 13. Peças produzidas por hora trabalhada por operador
SELECT f.nome AS operador,
       SUM(a.pecas_produzidas) AS total_pecas,
       SUM(TIMESTAMPDIFF(HOUR, a.inicio_trabalho, a.fim_trabalho)) AS horas_disponiveis,
       SUM(a.pecas_produzidas) / SUM(TIMESTAMPDIFF(HOUR, a.inicio_trabalho, a.fim_trabalho)) AS pecas_por_hora
FROM apontamentos_producao a
INNER JOIN funcionarios f ON a.id_operador = f.id_funcionario
GROUP BY f.nome
HAVING horas_disponiveis > 0
ORDER BY pecas_por_hora DESC;

-- 14. Operadores sem registros de peças rejeitadas
SELECT f.nome
FROM funcionarios f
WHERE f.cargo LIKE '%Operador%'
AND f.id_funcionario NOT IN (
    SELECT DISTINCT a.id_operador
    FROM apontamentos_producao a
    INNER JOIN qualidade q ON a.id_apontamento = q.id_apontamento
    WHERE q.pecas_rejeitadas > 0
);

-- 15. Quantidade de apontamentos por operador
SELECT f.nome, COUNT(a.id_apontamento) AS total_apontamentos
FROM apontamentos_producao a
INNER JOIN funcionarios f ON a.id_operador = f.id_funcionario
GROUP BY f.nome;

-- =========================================================================
-- BLOCO 4: GESTÃO DE PCP
-- =========================================================================

-- 16. Quantidade de ordens por situação
SELECT o.situacao_op, COUNT(*) AS quantidade_ops
FROM ordens_producao o
GROUP BY o.situacao_op;

-- 17. OPs em atraso
SELECT o.id_op, p.nome_produto, o.quantidade_planejada, o.data_promessa
FROM ordens_producao o
INNER JOIN produtos p ON o.id_produto = p.id_produto
WHERE o.data_promessa < CURDATE()
AND o.situacao_op <> 'Finalizada';

-- 18. Diferença entre planejado e realizado por OP
SELECT o.id_op, p.nome_produto, o.quantidade_planejada, o.quantidade_produzida,
       o.quantidade_produzida - o.quantidade_planejada AS desvio
FROM ordens_producao o
INNER JOIN produtos p ON o.id_produto = p.id_produto
WHERE o.situacao_op = 'Finalizada';

-- 19. Tempo médio de fechamento das OPs por produto
SELECT p.nome_produto, AVG(DATEDIFF(o.data_fechamento, o.data_abertura)) AS media_dias_fechamento
FROM ordens_producao o
INNER JOIN produtos p ON o.id_produto = p.id_produto
WHERE o.data_fechamento IS NOT NULL
GROUP BY p.nome_produto;

-- 20. Percentual de conclusão das OPs em andamento
SELECT o.id_op, p.nome_produto, o.quantidade_planejada, o.quantidade_produzida,
       (o.quantidade_produzida / o.quantidade_planejada) * 100 AS percentual_conclusao
FROM ordens_producao o
INNER JOIN produtos p ON o.id_produto = p.id_produto
WHERE o.situacao_op = 'Em Andamento';

-- =========================================================================
-- BLOCO 5: QUALIDADE, REFUGO E RETRABALHO
-- =========================================================================

-- 21. Total de peças rejeitadas por produto
SELECT p.nome_produto, SUM(q.pecas_rejeitadas) AS total_rejeitado
FROM qualidade q
INNER JOIN apontamentos_producao a ON q.id_apontamento = a.id_apontamento
INNER JOIN ordens_producao o ON a.id_op = o.id_op
INNER JOIN produtos p ON o.id_produto = p.id_produto
GROUP BY p.nome_produto
ORDER BY total_rejeitado DESC;

-- 22. Índice de refugo por produto
SELECT p.nome_produto,
       SUM(q.pecas_inspecionadas) AS total_inspecionado,
       SUM(q.pecas_rejeitadas) AS total_rejeitado,
       (SUM(q.pecas_rejeitadas) / SUM(q.pecas_inspecionadas)) * 100 AS indice_refugo_percentual
FROM qualidade q
INNER JOIN apontamentos_producao a ON q.id_apontamento = a.id_apontamento
INNER JOIN ordens_producao o ON a.id_op = o.id_op
INNER JOIN produtos p ON o.id_produto = p.id_produto
GROUP BY p.nome_produto
ORDER BY indice_refugo_percentual DESC;

-- 23. Principais causas de refugo
SELECT r.motivo_refugo, SUM(r.quantidade_refugada) AS total_pecas
FROM refugos r
GROUP BY r.motivo_refugo
ORDER BY total_pecas DESC;

-- 24. Peças destinadas a retrabalho versus refugo total
SELECT r.tipo_acao, SUM(r.quantidade_refugada) AS total_pecas
FROM refugos r
GROUP BY r.tipo_acao;

-- 25. Inspetores com mais inspeções realizadas
SELECT f.nome AS inspetor, COUNT(q.id_inspecao) AS total_inspecoes
FROM qualidade q
INNER JOIN funcionarios f ON q.id_inspetor = f.id_funcionario
GROUP BY f.nome;

-- =========================================================================
-- BLOCO 6: PERFORMANCE INDUSTRIAL
-- =========================================================================

-- 26. Disponibilidade média da máquina
SELECT m.tag_maquina,
       AVG(((480 - a.tempo_parada_minutos) / 480) * 100) AS taxa_disponibilidade_percentual
FROM apontamentos_producao a
INNER JOIN maquinas m ON a.id_maquina = m.id_maquina
GROUP BY m.tag_maquina;

-- 27. Taxa de qualidade por máquina
SELECT m.tag_maquina,
       (SUM(q.pecas_aprovadas) / SUM(q.pecas_inspecionadas)) * 100 AS taxa_qualidade_percentual
FROM qualidade q
INNER JOIN apontamentos_producao a ON q.id_apontamento = a.id_apontamento
INNER JOIN maquinas m ON a.id_maquina = m.id_maquina
GROUP BY m.tag_maquina;

-- 28. Performance real versus capacidade nominal
SELECT m.tag_maquina,
       SUM(a.pecas_produzidas) AS produzido_real,
       SUM((480 - a.tempo_parada_minutos) * (m.capacidade_nominal_hora / 60)) AS capacidade_esperada,
       (SUM(a.pecas_produzidas) / SUM((480 - a.tempo_parada_minutos) * (m.capacidade_nominal_hora / 60))) * 100 AS taxa_performance_percentual
FROM apontamentos_producao a
INNER JOIN maquinas m ON a.id_maquina = m.id_maquina
GROUP BY m.tag_maquina;

-- 29. Tempo teórico versus tempo real por OP
SELECT o.id_op, p.nome_produto,
       SUM(a.pecas_produzidas * p.tempo_padrao_ciclo_segundos) / 60 AS minutos_teoricos_esperados,
       SUM(TIMESTAMPDIFF(MINUTE, a.inicio_trabalho, a.fim_trabalho)) AS minutos_reais_gastos
FROM apontamentos_producao a
INNER JOIN ordens_producao o ON a.id_op = o.id_op
INNER JOIN produtos p ON o.id_produto = p.id_produto
GROUP BY o.id_op, p.nome_produto;

-- 30. Produtividade diária geral
SELECT a.data_turno, SUM(a.pecas_produzidas) AS total_pecas_dia
FROM apontamentos_producao a
GROUP BY a.data_turno
ORDER BY a.data_turno DESC;

-- =========================================================================
-- BLOCO 7: CUSTOS, MATÉRIA-PRIMA E FORNECEDORES
-- =========================================================================

-- 31. Custo direto de matéria-prima por produto
SELECT p.nome_produto, p.consumo_mp_principal * mp.custo_unitario AS custo_mp_por_produto
FROM produtos p
INNER JOIN materia_prima mp ON p.id_mp_principal = mp.id_mp;

-- 32. Custo de mão de obra direta por OP
SELECT a.id_op, SUM(TIMESTAMPDIFF(HOUR, a.inicio_trabalho, a.fim_trabalho) * f.salario_hora) AS custo_mod_total
FROM apontamentos_producao a
INNER JOIN funcionarios f ON a.id_operador = f.id_funcionario
GROUP BY a.id_op;

-- 33. Margem teórica: preço de venda versus custo de matéria-prima
SELECT p.nome_produto, p.preco_venda,
       p.consumo_mp_principal * mp.custo_unitario AS custo_mp,
       p.preco_venda - (p.consumo_mp_principal * mp.custo_unitario) AS margem_contribuicao_estimada
FROM produtos p
INNER JOIN materia_prima mp ON p.id_mp_principal = mp.id_mp;

-- 34. Fornecedores por valor de estoque fornecido
SELECT f.nome_fornecedor, SUM(mp.estoque_atual * mp.custo_unitario) AS valor_estoque_fornecido
FROM materia_prima mp
INNER JOIN fornecedores f ON mp.id_fornecedor = f.id_fornecedor
GROUP BY f.nome_fornecedor;

-- 35. Custo de manutenções corretivas por máquina
SELECT m.tag_maquina, SUM(mn.custo_pecas_reposicao) AS custo_total_pecas
FROM manutencoes mn
INNER JOIN maquinas m ON mn.id_maquina = m.id_maquina
WHERE mn.tipo_manutencao = 'Corretiva'
GROUP BY m.tag_maquina;

-- =========================================================================
-- BLOCO 8: ESTOQUE
-- =========================================================================

-- 36. Matérias-primas abaixo do estoque mínimo
SELECT mp.descricao_mp, mp.estoque_atual, mp.estoque_minimo
FROM materia_prima mp
WHERE mp.estoque_atual < mp.estoque_minimo;

-- 37. Movimentações de estoque por tipo
SELECT em.tipo_movimentacao, COUNT(*) AS total_movimentacoes, SUM(em.quantidade) AS volume_total
FROM estoque_movimentacoes em
GROUP BY em.tipo_movimentacao;

-- 38. Consumo histórico de matéria-prima pela produção
SELECT mp.descricao_mp, SUM(em.quantidade) AS total_consumido
FROM estoque_movimentacoes em
INNER JOIN materia_prima mp ON em.id_mp = mp.id_mp
WHERE em.tipo_movimentacao = 'SAIDA PRODUCAO'
GROUP BY mp.descricao_mp;

-- 39. Produtos com maior consumo unitário de matéria-prima
SELECT p.nome_produto, p.consumo_mp_principal
FROM produtos p
ORDER BY p.consumo_mp_principal DESC;

-- 40. Valor financeiro atual do inventário de matéria-prima
SELECT SUM(mp.estoque_atual * mp.custo_unitario) AS valor_total_inventario_mp
FROM materia_prima mp;

-- =========================================================================
-- BLOCO 9: SUBCONSULTAS, CASE E JOINS
-- =========================================================================

-- 41. Criticidade de refugo por produto
SELECT p.nome_produto, SUM(q.pecas_rejeitadas) AS rejeitadas,
       CASE
           WHEN SUM(q.pecas_rejeitadas) > 20 THEN 'CRÍTICO'
           WHEN SUM(q.pecas_rejeitadas) BETWEEN 5 AND 20 THEN 'ALERTA'
           ELSE 'ACEITÁVEL'
       END AS status_qualidade
FROM qualidade q
INNER JOIN apontamentos_producao a ON q.id_apontamento = a.id_apontamento
INNER JOIN ordens_producao o ON a.id_op = o.id_op
INNER JOIN produtos p ON o.id_produto = p.id_produto
GROUP BY p.nome_produto;

-- 42. OPs com quantidade planejada acima da média
SELECT o.id_op, o.quantidade_planejada
FROM ordens_producao o
WHERE o.quantidade_planejada > (
    SELECT AVG(quantidade_planejada) FROM ordens_producao
);

-- 43. Produtos que usam a matéria-prima mais cara
SELECT p.nome_produto, mp.descricao_mp, mp.custo_unitario
FROM produtos p
INNER JOIN materia_prima mp ON p.id_mp_principal = mp.id_mp
WHERE mp.custo_unitario = (
    SELECT MAX(custo_unitario) FROM materia_prima
);

-- 44. Fornecedores ativos com matéria-prima vinculada
SELECT f.nome_fornecedor
FROM fornecedores f
WHERE EXISTS (
    SELECT 1 FROM materia_prima mp WHERE mp.id_fornecedor = f.id_fornecedor
);

-- 45. Consolidação de entradas e saídas de estoque
SELECT data_movimentacao, tipo_movimentacao, quantidade
FROM estoque_movimentacoes
WHERE tipo_movimentacao LIKE 'ENTRADA%'
UNION ALL
SELECT data_movimentacao, tipo_movimentacao, quantidade
FROM estoque_movimentacoes
WHERE tipo_movimentacao LIKE 'SAIDA%';

-- =========================================================================
-- BLOCO 10: REGRAS DE NEGÓCIO ADICIONAIS
-- =========================================================================

-- 46. Funcionários da Usinagem CNC com salário acima da média do setor
SELECT nome, cargo, salario_hora
FROM funcionarios
WHERE id_departamento = 2
AND salario_hora > (
    SELECT AVG(salario_hora) FROM funcionarios WHERE id_departamento = 2
);

-- 47. Produção diária comparada ao menor registro histórico
SELECT data_turno, SUM(pecas_produzidas) AS produzido,
       (SELECT MIN(pecas_produzidas) FROM apontamentos_producao) AS minimo_historico
FROM apontamentos_producao
GROUP BY data_turno;

-- 48. Máquinas com manutenção em datas iguais às datas de apontamento
SELECT m.tag_maquina, mn.data_manutencao, mn.tipo_manutencao
FROM manutencoes mn
INNER JOIN maquinas m ON mn.id_maquina = m.id_maquina
WHERE mn.data_manutencao IN (
    SELECT DISTINCT data_turno FROM apontamentos_producao
);

-- 49. Custo total de mão de obra por hora agregado por departamento
SELECT d.nome_departamento, SUM(f.salario_hora) AS custo_total_mo_hora
FROM funcionarios f
INNER JOIN departamentos d ON f.id_departamento = d.id_departamento
GROUP BY d.nome_departamento;

-- 50. Registros duplicados ou inconsistentes de documentos de estoque
SELECT documento_ref, COUNT(*) AS repeticoes
FROM estoque_movimentacoes
WHERE documento_ref IS NOT NULL
GROUP BY documento_ref
HAVING repeticoes > 1;
