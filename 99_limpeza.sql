-- ============================================================================
-- PROJETO FINAL BD1 - SISTEMA DE GERENCIAMENTO DE PROVEDOR DE INTERNET (ISP)
-- Arquivo: 99_limpeza.sql
-- ATENÇÃO: CÓDIGO SQL DESTRUTIVO!
--          Remove todas as tabelas do projeto em ordem inversa de dependência.
--          Uso opcional e restrito ao ambiente de testes / reinicialização.
-- ============================================================================

DROP TABLE IF EXISTS pagamento;
DROP TABLE IF EXISTS fatura;
DROP TABLE IF EXISTS chamado_suporte;
DROP TABLE IF EXISTS equipamento;
DROP TABLE IF EXISTS contrato_servico;
DROP TABLE IF EXISTS contrato;
DROP TABLE IF EXISTS tecnico;
DROP TABLE IF EXISTS servico_adicional;
DROP TABLE IF EXISTS plano;
DROP TABLE IF EXISTS endereco;
DROP TABLE IF EXISTS cliente;
