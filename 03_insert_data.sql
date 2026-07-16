-- =========================================================================
-- 03_INSERT_DATA.SQL
-- Objetivo: Carga inicial de dados para demonstração do sistema.
-- Banco: MySQL
-- =========================================================================

USE usimetal_prod;

INSERT INTO departamentos (nome_departamento, custo_hora_departamento) VALUES
('PCP', 45.00),
('Usinagem CNC', 65.00),
('Fresa/Torno Convencional', 40.00),
('Controle de Qualidade', 50.00),
('Manutenção Industrial', 55.00),
('Almoxarifado', 35.00);

INSERT INTO fornecedores (nome_fornecedor, cnpj, estado, prazo_entrega_dias) VALUES
('Aços Gerdau S.A.', '01.234.567/0001-89', 'SP', 5),
('Alumínio Belgo', '02.345.678/0001-90', 'MG', 7),
('Latão Metais Sul', '03.456.789/0001-91', 'PR', 4),
('Ferramentas Dynamic', '04.567.890/0001-92', 'SP', 3);

INSERT INTO materia_prima (descricao_mp, unidade_medida, estoque_atual, estoque_minimo, custo_unitario, id_fornecedor) VALUES
('Tarugo de Aço SAE 1045 Ø50mm', 'Kg', 12500.00, 3000.00, 15.50, 1),
('Barra Hexagonal Alumínio 6061', 'Kg', 4500.00, 1500.00, 28.00, 2),
('Tarugo de Latão CLA 360 Ø30mm', 'Kg', 2100.00, 800.00, 42.50, 3),
('Placa de Aço Inox 304 20mm', 'Kg', 800.00, 1000.00, 55.00, 1);

INSERT INTO funcionarios (nome, cargo, id_departamento, salario_hora, data_admissao) VALUES
('Carlos Silva', 'Operador CNC Master', 2, 28.50, '2021-03-15'),
('Marcio Souza', 'Operador CNC Junior', 2, 18.00, '2023-05-10'),
('Ana Costa', 'Analista PCP Pleno', 1, 35.00, '2020-01-22'),
('Roberto Alves', 'Inspetor de Qualidade Sênior', 4, 32.00, '2019-11-05'),
('Ricardo Dias', 'Técnico de Manutenção', 5, 27.00, '2022-06-14');

INSERT INTO maquinas (tag_maquina, nome_maquina, tipo_maquina, capacidade_nominal_hora, status_maquina, data_instalacao) VALUES
('CNC-01', 'Torno CNC ROMI Centur 30D', 'Torno CNC', 60, 'Operacional', '2018-05-10'),
('CNC-02', 'Torno CNC ROMI Centur 30D', 'Torno CNC', 60, 'Operacional', '2019-02-18'),
('CUM-01', 'Centro de Usinagem Discovery 760', 'Centro Usinagem', 45, 'Operacional', '2020-08-11'),
('FRE-01', 'Fresadora Ferramenteira ISO40', 'Fresadora', 30, 'Em Manutenção', '2015-03-12');

INSERT INTO produtos (nome_produto, sku, preco_venda, tempo_padrao_ciclo_segundos, id_mp_principal, consumo_mp_principal) VALUES
('Eixo de Transmissão Traseiro', 'SKU-EIXO-1045-01', 250.00, 120, 1, 2.500),
('Bucha de Alumínio Hidráulica', 'SKU-BUCHA-AL-02', 85.00, 45, 2, 0.450),
('Conector Cônico de Latão 3/4', 'SKU-CON-LAT-03', 115.00, 60, 3, 0.600),
('Flange de Inox Acoplamento', 'SKU-FLA-INOX-04', 420.00, 300, 4, 5.200);

INSERT INTO ordens_producao (id_produto, quantidade_planejada, quantidade_produzida, data_abertura, data_promessa, data_fechamento, situacao_op) VALUES
(1, 500, 500, '2026-05-01 06:00:00', '2026-05-10', '2026-05-10 17:00:00', 'Finalizada'),
(1, 300, 280, '2026-06-01 07:30:00', '2026-06-08', '2026-06-08 16:30:00', 'Finalizada'),
(2, 1000, 1000, '2026-06-10 06:00:00', '2026-06-15', '2026-06-15 18:00:00', 'Finalizada'),
(3, 400, 150, '2026-07-01 06:00:00', '2026-07-15', NULL, 'Em Andamento'),
(4, 100, 0, '2026-07-08 14:00:00', '2026-07-22', NULL, 'Planejada');

INSERT INTO apontamentos_producao (id_op, id_maquina, id_operador, data_turno, turno, inicio_trabalho, fim_trabalho, tempo_parada_minutos, motivo_parada, pecas_produzidas) VALUES
(1, 1, 1, '2026-05-02', 'Turno 1', '2026-05-02 06:00:00', '2026-05-02 14:00:00', 30, 'Troca de Pastilha Insert', 220),
(1, 1, 2, '2026-05-02', 'Turno 2', '2026-05-02 14:00:00', '2026-05-02 22:00:00', 120, 'Manutenção Corretiva Elétrica', 110),
(1, 2, 1, '2026-05-03', 'Turno 1', '2026-05-03 06:00:00', '2026-05-03 14:00:00', 0, 'Nenhum', 250),
(2, 1, 2, '2026-06-02', 'Turno 1', '2026-06-02 06:00:00', '2026-06-02 14:00:00', 45, 'Falta de Matéria-Prima', 180),
(3, 3, 2, '2026-06-11', 'Turno 2', '2026-06-11 14:00:00', '2026-06-11 22:00:00', 15, 'Regulagem de Setup', 480);

INSERT INTO qualidade (id_apontamento, id_inspetor, pecas_inspecionadas, pecas_aprovadas, pecas_rejeitadas, data_inspecao) VALUES
(1, 4, 220, 215, 5, '2026-05-02 14:15:00'),
(2, 4, 110, 108, 2, '2026-05-02 22:10:00'),
(3, 4, 250, 240, 10, '2026-05-03 14:30:00'),
(4, 4, 180, 175, 5, '2026-06-02 14:20:00'),
(5, 4, 480, 478, 2, '2026-06-11 22:15:00');

INSERT INTO refugos (id_inspecao, quantidade_refugada, motivo_refugo, tipo_acao) VALUES
(1, 3, 'Erro dimensional no diâmetro externo', 'Refugo Total'),
(1, 2, 'Rugosidade da superfície alta', 'Retrabalho'),
(3, 10, 'Trinca por superaquecimento na usinagem', 'Refugo Total'),
(4, 5, 'Acabamento ruim por quebra de ferramenta', 'Refugo Total');

INSERT INTO manutencoes (id_maquina, id_tecnico, tipo_manutencao, data_manutencao, tempo_gasto_horas, custo_pecas_reposicao) VALUES
(1, 5, 'Corretiva', '2026-05-02', 2.00, 350.00),
(4, 5, 'Preventiva', '2026-07-05', 4.50, 1200.00);

INSERT INTO estoque_movimentacoes (id_mp, id_produto, tipo_movimentacao, quantidade, data_movimentacao, documento_ref) VALUES
(1, NULL, 'ENTRADA FORNECEDOR', 5000.00, '2026-04-28 10:00:00', 'NF-9943'),
(1, NULL, 'SAIDA PRODUCAO', 1250.00, '2026-05-01 06:30:00', 'OP-001'),
(NULL, 1, 'ENTRADA PRODUCAO', 500.00, '2026-05-10 17:00:00', 'OP-001'),
(4, NULL, 'ENTRADA FORNECEDOR', 200.00, '2026-07-02 11:15:00', 'NF-1012');
