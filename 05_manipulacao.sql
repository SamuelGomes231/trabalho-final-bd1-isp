-- ============================================================================
-- PROJETO FINAL BD1 - SISTEMA DE GERENCIAMENTO DE PROVEDOR DE INTERNET (ISP)
-- Arquivo: 05_manipulacao.sql
-- Objetivo: Operações DML (3 UPDATEs e 3 DELETEs) com SELECTs de conferência
--           antes e depois de cada operação.
-- Nota: Este código SQL altera o estado de referência da base. Para restaurar o
--       estado inicial, execute 99_limpeza.sql e depois 01, 02 e 03.
-- ============================================================================

-- ============================================================================
-- PARTE 1: OPERAÇÕES UPDATE
-- ============================================================================

-- U01 (Alteração individual): Atribuir o técnico 6 ao chamado OS-2026-0007 e
-- alterar o status para 'EM_ATENDIMENTO'.
SELECT id_chamado, protocolo, id_tecnico, status
FROM chamado_suporte
WHERE protocolo = 'OS-2026-0007';

UPDATE chamado_suporte
SET id_tecnico = 6,
    status     = 'EM_ATENDIMENTO'
WHERE protocolo = 'OS-2026-0007';

SELECT id_chamado, protocolo, id_tecnico, status
FROM chamado_suporte
WHERE protocolo = 'OS-2026-0007';


-- U02 (Alteração de vários registros por condição): Atualizar para 'ATRASADA'
-- todas as faturas com status 'ABERTA' cujo vencimento seja anterior a 2026-11-15.
SELECT id_fatura, id_contrato, competencia, data_vencimento, status
FROM fatura
WHERE status = 'ABERTA'
  AND data_vencimento < '2026-11-15';

UPDATE fatura
SET status = 'ATRASADA'
WHERE status = 'ABERTA'
  AND data_vencimento < '2026-11-15';

SELECT id_fatura, id_contrato, competencia, data_vencimento, status
FROM fatura
WHERE competencia = '2026-11'
ORDER BY id_fatura;


-- U03 (Alteração com expressão/cálculo): Aplicar reajuste de 5% no valor_mensal
-- dos planos ativos de tecnologia 'FIBRA'.
SELECT id_plano, nome, tecnologia, valor_mensal
FROM plano
WHERE tecnologia = 'FIBRA'
  AND ativo = TRUE
ORDER BY id_plano;

UPDATE plano
SET valor_mensal = ROUND(valor_mensal * 1.05, 2)
WHERE tecnologia = 'FIBRA'
  AND ativo = TRUE;

SELECT id_plano, nome, tecnologia, valor_mensal
FROM plano
WHERE tecnologia = 'FIBRA'
  AND ativo = TRUE
ORDER BY id_plano;


-- ============================================================================
-- PARTE 2: OPERAÇÕES DELETE
-- ============================================================================

-- D01 (Exclusão individual sem dependentes): Remover do cadastro o equipamento
-- obsoleto com status 'DESCARTADO' identificado pelo número de série.
SELECT id_equipamento, numero_serie, modelo, status
FROM equipamento
WHERE numero_serie = 'SN-TP-2023-0008';

DELETE FROM equipamento
WHERE numero_serie = 'SN-TP-2023-0008'
  AND status = 'DESCARTADO';

SELECT id_equipamento, numero_serie, modelo, status
FROM equipamento
WHERE numero_serie = 'SN-TP-2023-0008';


-- D02 (Exclusão por condição de negócio): Remover faturas com status
-- 'CANCELADA' que não possuam pagamentos vinculados.
SELECT id_fatura, id_contrato, competencia, valor_total, status
FROM fatura
WHERE status = 'CANCELADA';

DELETE FROM fatura
WHERE status = 'CANCELADA'
  AND NOT EXISTS (
      SELECT 1
      FROM pagamento p
      WHERE p.id_fatura = fatura.id_fatura
  );

SELECT id_fatura, id_contrato, competencia, valor_total, status
FROM fatura
WHERE status = 'CANCELADA';


-- D03 (Exclusão com tratamento de dependências CASCADE + SET NULL):
-- Excluir o contrato cancelado id_contrato = 8 (que não possui faturas).
-- Esperado:
--   - contrato_servico (id_contrato = 8) -> removido em cascata (ON DELETE CASCADE)
--   - chamado_suporte (id_contrato = 8)  -> removido em cascata (ON DELETE CASCADE)
--   - equipamento (id_contrato = 8)      -> desvinculado com NULL (ON DELETE SET NULL)
SELECT id_contrato, status FROM contrato WHERE id_contrato = 8;
SELECT id_contrato, id_servico FROM contrato_servico WHERE id_contrato = 8;
SELECT id_chamado, protocolo, id_contrato FROM chamado_suporte WHERE id_contrato = 8;
SELECT id_equipamento, numero_serie, id_contrato FROM equipamento WHERE id_contrato = 8;

DELETE FROM contrato
WHERE id_contrato = 8
  AND status = 'CANCELADO';

SELECT id_contrato, status FROM contrato WHERE id_contrato = 8;
SELECT id_contrato, id_servico FROM contrato_servico WHERE id_contrato = 8;
SELECT id_chamado, protocolo, id_contrato FROM chamado_suporte WHERE id_contrato = 8;
SELECT id_equipamento, numero_serie, id_contrato FROM equipamento WHERE numero_serie = 'SN-ZT-2024-0004';
