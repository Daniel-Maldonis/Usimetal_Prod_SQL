-- =========================================================================
-- 02_CREATE_TABLES.SQL
-- Objetivo: Definição do esquema relacional com restrições de integridade.
-- Banco: MySQL
-- =========================================================================

USE usimetal_prod;

CREATE TABLE departamentos (
    id_departamento INT AUTO_INCREMENT PRIMARY KEY,
    nome_departamento VARCHAR(100) NOT NULL,
    custo_hora_departamento DECIMAL(10,2) NOT NULL
);

CREATE TABLE funcionarios (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cargo VARCHAR(50) NOT NULL,
    id_departamento INT,
    salario_hora DECIMAL(10,2) NOT NULL,
    data_admissao DATE NOT NULL,
    status_funcionario VARCHAR(20) DEFAULT 'Ativo',
    FOREIGN KEY (id_departamento) REFERENCES departamentos(id_departamento)
);

CREATE TABLE fornecedores (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    nome_fornecedor VARCHAR(100) NOT NULL,
    cnpj VARCHAR(18) UNIQUE NOT NULL,
    estado VARCHAR(2) NOT NULL,
    prazo_entrega_dias INT NOT NULL
);

CREATE TABLE materia_prima (
    id_mp INT AUTO_INCREMENT PRIMARY KEY,
    descricao_mp VARCHAR(100) NOT NULL,
    unidade_medida VARCHAR(10) NOT NULL,
    estoque_atual DECIMAL(12,2) NOT NULL,
    estoque_minimo DECIMAL(12,2) NOT NULL,
    custo_unitario DECIMAL(10,2) NOT NULL,
    id_fornecedor INT,
    FOREIGN KEY (id_fornecedor) REFERENCES fornecedores(id_fornecedor)
);

CREATE TABLE produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome_produto VARCHAR(100) NOT NULL,
    sku VARCHAR(50) UNIQUE NOT NULL,
    preco_venda DECIMAL(10,2) NOT NULL,
    tempo_padrao_ciclo_segundos INT NOT NULL,
    id_mp_principal INT,
    consumo_mp_principal DECIMAL(10,3) NOT NULL,
    FOREIGN KEY (id_mp_principal) REFERENCES materia_prima(id_mp)
);

CREATE TABLE maquinas (
    id_maquina INT AUTO_INCREMENT PRIMARY KEY,
    tag_maquina VARCHAR(20) UNIQUE NOT NULL,
    nome_maquina VARCHAR(100) NOT NULL,
    tipo_maquina VARCHAR(50) NOT NULL,
    capacidade_nominal_hora INT NOT NULL,
    status_maquina VARCHAR(20) DEFAULT 'Operacional',
    data_instalacao DATE NOT NULL
);

CREATE TABLE ordens_producao (
    id_op INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT,
    quantidade_planejada INT NOT NULL,
    quantidade_produzida INT DEFAULT 0,
    data_abertura DATETIME NOT NULL,
    data_promessa DATE NOT NULL,
    data_fechamento DATETIME NULL,
    situacao_op VARCHAR(20) DEFAULT 'Planejada',
    FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
);

CREATE TABLE apontamentos_producao (
    id_apontamento INT AUTO_INCREMENT PRIMARY KEY,
    id_op INT,
    id_maquina INT,
    id_operador INT,
    data_turno DATE NOT NULL,
    turno VARCHAR(10) NOT NULL,
    inicio_trabalho DATETIME NOT NULL,
    fim_trabalho DATETIME NOT NULL,
    tempo_parada_minutos INT DEFAULT 0,
    motivo_parada VARCHAR(100) DEFAULT 'Nenhum',
    pecas_produzidas INT NOT NULL,
    FOREIGN KEY (id_op) REFERENCES ordens_producao(id_op),
    FOREIGN KEY (id_maquina) REFERENCES maquinas(id_maquina),
    FOREIGN KEY (id_operador) REFERENCES funcionarios(id_funcionario)
);

CREATE TABLE qualidade (
    id_inspecao INT AUTO_INCREMENT PRIMARY KEY,
    id_apontamento INT,
    id_inspetor INT,
    pecas_inspecionadas INT NOT NULL,
    pecas_aprovadas INT NOT NULL,
    pecas_rejeitadas INT NOT NULL,
    data_inspecao DATETIME NOT NULL,
    FOREIGN KEY (id_apontamento) REFERENCES apontamentos_producao(id_apontamento),
    FOREIGN KEY (id_inspetor) REFERENCES funcionarios(id_funcionario)
);

CREATE TABLE refugos (
    id_refugo INT AUTO_INCREMENT PRIMARY KEY,
    id_inspecao INT,
    quantidade_refugada INT NOT NULL,
    motivo_refugo VARCHAR(100) NOT NULL,
    tipo_acao VARCHAR(20) NOT NULL,
    FOREIGN KEY (id_inspecao) REFERENCES qualidade(id_inspecao)
);

CREATE TABLE manutencoes (
    id_manutencao INT AUTO_INCREMENT PRIMARY KEY,
    id_maquina INT,
    id_tecnico INT,
    tipo_manutencao VARCHAR(20) NOT NULL,
    data_manutencao DATE NOT NULL,
    tempo_gasto_horas DECIMAL(5,2) NOT NULL,
    custo_pecas_reposicao DECIMAL(10,2) DEFAULT 0.00,
    FOREIGN KEY (id_maquina) REFERENCES maquinas(id_maquina),
    FOREIGN KEY (id_tecnico) REFERENCES funcionarios(id_funcionario)
);

CREATE TABLE estoque_movimentacoes (
    id_movimentacao INT AUTO_INCREMENT PRIMARY KEY,
    id_mp INT NULL,
    id_produto INT NULL,
    tipo_movimentacao VARCHAR(30) NOT NULL,
    quantidade DECIMAL(12,2) NOT NULL,
    data_movimentacao DATETIME NOT NULL,
    documento_ref VARCHAR(50) NULL,
    FOREIGN KEY (id_mp) REFERENCES materia_prima(id_mp),
    FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
);
