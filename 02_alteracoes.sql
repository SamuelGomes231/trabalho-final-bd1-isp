-- ============================================================================
-- PROJETO FINAL BD1 - SISTEMA DE GERENCIAMENTO DE PROVEDOR DE INTERNET (ISP)
-- Arquivo: 02_alteracoes.sql
-- Objetivo: Evoluções estruturais com ALTER TABLE executadas uma única vez
--           imediatamente após 01_estrutura.sql.
-- ============================================================================

-- 1. Adicionar coluna opcional de observações cadastrais na tabela cliente
ALTER TABLE cliente
    ADD COLUMN observacao VARCHAR(255);

-- 2. Ampliar o tamanho da coluna modelo em equipamento para comportar nomes extensos
ALTER TABLE equipamento
    ALTER COLUMN modelo TYPE VARCHAR(100);

-- 3. Adicionar restrição CHECK garantindo que chamados RESOLVIDOS tenham data_fechamento
ALTER TABLE chamado_suporte
    ADD CONSTRAINT chk_chamado_resolucao_fechamento
    CHECK (status <> 'RESOLVIDO' OR data_fechamento IS NOT NULL);
