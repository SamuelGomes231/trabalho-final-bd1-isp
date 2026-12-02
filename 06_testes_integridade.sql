-- ============================================================================
-- PROJETO FINAL BD1 - SISTEMA DE GERENCIAMENTO DE PROVEDOR DE INTERNET (ISP)
-- Arquivo: 06_testes_integridade.sql
-- ATENÇÃO: TESTES INTENCIONALMENTE INVÁLIDOS!
--          Execute cada bloco INDIVIDUALMENTE para validar as restrições.
--          Este código SQL NÃO faz parte da execução normal em lote.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- T01 - Duplicidade de valor único (UNIQUE)
-- Regra testada: RN01 / uq_cliente_cpf_cnpj
-- Resultado esperado: Rejeição pelo PostgreSQL (SQLSTATE 23505 - unique_violation)
-- ----------------------------------------------------------------------------
INSERT INTO cliente (nome, tipo_pessoa, cpf_cnpj, email, telefone)
VALUES ('Teste Duplicado', 'PF', '111.222.333-44', 'duplicado@exemplo.com.br', '(18) 99999-0000');


-- ----------------------------------------------------------------------------
-- T02 - Referência a registro inexistente (FOREIGN KEY)
-- Regra testada: RN06 / fk_contrato_plano
-- Resultado esperado: Rejeição pelo PostgreSQL (SQLSTATE 23503 - foreign_key_violation)
-- ----------------------------------------------------------------------------
INSERT INTO contrato (id_cliente, id_endereco, id_plano, dia_vencimento, valor_contratado)
VALUES (1, 1, 999, 10, 99.90);


-- ----------------------------------------------------------------------------
-- T03 - Ausência de valor obrigatório (NOT NULL)
-- Regra testada: Obrigatoriedade do nome do técnico
-- Resultado esperado: Rejeição pelo PostgreSQL (SQLSTATE 23502 - not_null_violation)
-- ----------------------------------------------------------------------------
INSERT INTO tecnico (nome, cpf, email, telefone, especialidade)
VALUES (NULL, '799.899.999-00', 'sem.nome@isp.exemplo.br', '(18) 99999-1111', 'FIBRA');


-- ----------------------------------------------------------------------------
-- T04 - Violação de CHECK de valor positivo
-- Regra testada: RN02 / chk_plano_valor (valor_mensal > 0)
-- Resultado esperado: Rejeição pelo PostgreSQL (SQLSTATE 23514 - check_violation)
-- ----------------------------------------------------------------------------
INSERT INTO plano (nome, velocidade_download_mbps, velocidade_upload_mbps, tecnologia, valor_mensal)
VALUES ('Plano Inválido', 100, 50, 'FIBRA', -50.00);


-- ----------------------------------------------------------------------------
-- T05 - Violação de CHECK adicionado via ALTER TABLE (02_alteracoes.sql)
-- Regra testada: chk_chamado_resolucao_fechamento (RESOLVIDO exige data_fechamento)
-- Resultado esperado: Rejeição pelo PostgreSQL (SQLSTATE 23514 - check_violation)
-- ----------------------------------------------------------------------------
INSERT INTO chamado_suporte (id_contrato, protocolo, categoria, prioridade, status, data_fechamento, descricao)
VALUES (1, 'OS-TESTE-ERR05', 'LENTIDAO', 'BAIXA', 'RESOLVIDO', NULL, 'Tentativa de resolver sem data de fechamento');


-- ----------------------------------------------------------------------------
-- T06 - Violação de integridade referencial na exclusão (ON DELETE RESTRICT)
-- Regra testada: RN07 / fk_contrato_plano
-- Resultado esperado: Rejeição pelo PostgreSQL (SQLSTATE 23001 - restrict_violation)
-- ----------------------------------------------------------------------------
DELETE FROM plano
WHERE id_plano = 1;
