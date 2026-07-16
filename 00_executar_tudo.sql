-- =========================================================================
-- 00_EXECUTAR_TUDO.SQL
-- Objetivo: Executa a criação completa do banco Usimetal Prod.
-- Banco: MySQL
-- =========================================================================

SOURCE sql/01_create_database.sql;
SOURCE sql/02_create_tables.sql;
SOURCE sql/03_insert_data.sql;

-- Após executar este arquivo, utilize sql/04_queries.sql para analisar os dados.
