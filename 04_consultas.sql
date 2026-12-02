-- ============================================================================
-- PROJETO FINAL BD1 - SISTEMA DE GERENCIAMENTO DE PROVEDOR DE INTERNET (ISP)
-- Arquivo: 04_consultas.sql
-- Objetivo: 12 consultas DQL (Q01 a Q12) sobre o ESTADO DE REFERÊNCIA
--           (executar após 01_estrutura.sql, 02_alteracoes.sql e 03_dados.sql,
--            ANTES de 05_manipulacao.sql).
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Q01 (Filtros: comparações + AND)
-- Pergunta: Quais planos ativos de fibra óptica oferecem download igual ou
--           superior a 300 Mbps?
-- ----------------------------------------------------------------------------
SELECT
    id_plano,
    nome,
    velocidade_download_mbps,
    velocidade_upload_mbps,
    valor_mensal
FROM plano
WHERE tecnologia = 'FIBRA'
  AND velocidade_download_mbps >= 300
  AND ativo = TRUE
ORDER BY velocidade_download_mbps;

-- ----------------------------------------------------------------------------
-- Q02 (Filtros: ILIKE + OR)
-- Pergunta: Quais clientes cadastrados possuem "Silva" ou "Ltda" no nome?
-- ----------------------------------------------------------------------------
SELECT
    id_cliente,
    nome,
    tipo_pessoa,
    cpf_cnpj,
    email,
    ativo
FROM cliente
WHERE nome ILIKE '%Silva%'
   OR nome ILIKE '%Ltda%'
ORDER BY nome;

-- ----------------------------------------------------------------------------
-- Q03 (Filtros: IN + BETWEEN)
-- Pergunta: Quais faturas estão em aberto ou atrasadas com vencimento entre
--           01/09/2026 e 30/11/2026?
-- ----------------------------------------------------------------------------
SELECT
    id_fatura,
    id_contrato,
    competencia,
    data_vencimento,
    valor_total,
    status
FROM fatura
WHERE status IN ('ABERTA', 'ATRASADA')
  AND data_vencimento BETWEEN '2026-09-01' AND '2026-11-30'
ORDER BY data_vencimento;

-- ----------------------------------------------------------------------------
-- Q04 (Filtro: IS NULL)
-- Pergunta: Quais equipamentos não estão vinculados a nenhum contrato no
--           momento (estoque, manutenção ou descartados)?
-- ----------------------------------------------------------------------------
SELECT
    id_equipamento,
    numero_serie,
    tipo,
    fabricante,
    modelo,
    status
FROM equipamento
WHERE id_contrato IS NULL
ORDER BY status, tipo;

-- ----------------------------------------------------------------------------
-- Q05 (ORDER BY + LIMIT)
-- Pergunta: Quais são as 5 faturas pendentes (abertas ou atrasadas) de maior
--           valor para priorização de cobrança?
-- ----------------------------------------------------------------------------
SELECT
    id_fatura,
    id_contrato,
    competencia,
    data_vencimento,
    valor_total,
    status
FROM fatura
WHERE status IN ('ABERTA', 'ATRASADA')
ORDER BY valor_total DESC, data_vencimento ASC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Q06 (INNER JOIN com 4 tabelas - Atende à Pergunta 1 dos Requisitos)
-- Pergunta: Quais clientes ativos da cidade de Birigui possuem contratos
--           ativos, quais planos contrataram e quais são os valores mensais?
-- ----------------------------------------------------------------------------
SELECT
    c.nome              AS cliente,
    c.cpf_cnpj,
    e.bairro,
    e.cidade,
    ct.id_contrato,
    p.nome              AS plano,
    ct.valor_contratado AS valor_mensal
FROM cliente c
INNER JOIN contrato ct ON ct.id_cliente = c.id_cliente
INNER JOIN endereco e  ON e.id_endereco = ct.id_endereco
INNER JOIN plano p     ON p.id_plano    = ct.id_plano
WHERE c.ativo = TRUE
  AND ct.status = 'ATIVO'
  AND e.cidade = 'Birigui'
ORDER BY c.nome;

-- ----------------------------------------------------------------------------
-- Q07 (INNER JOIN com 3 tabelas - Atende à Pergunta 2 dos Requisitos)
-- Pergunta: Quais faturas estão com status ABERTA ou ATRASADA, exibindo os
--           dados do cliente, contrato, competência, vencimento e valor?
-- ----------------------------------------------------------------------------
SELECT
    f.id_fatura,
    c.nome         AS cliente,
    c.telefone,
    ct.id_contrato,
    f.competencia,
    f.data_vencimento,
    f.valor_total,
    f.status
FROM fatura f
INNER JOIN contrato ct ON ct.id_contrato = f.id_contrato
INNER JOIN cliente c   ON c.id_cliente   = ct.id_cliente
WHERE f.status IN ('ABERTA', 'ATRASADA')
ORDER BY f.data_vencimento ASC;

-- ----------------------------------------------------------------------------
-- Q08 (LEFT JOIN com registros sem correspondência - Atende à Pergunta 3)
-- Pergunta: Quais planos cadastrados possuem ou ainda não possuem contratos
--           vinculados?
-- ----------------------------------------------------------------------------
SELECT
    p.id_plano,
    p.nome                   AS plano,
    p.tecnologia,
    p.valor_mensal,
    COUNT(ct.id_contrato)    AS total_contratos
FROM plano p
LEFT JOIN contrato ct ON ct.id_plano = p.id_plano
GROUP BY p.id_plano, p.nome, p.tecnologia, p.valor_mensal
ORDER BY total_contratos ASC, p.nome;

-- ----------------------------------------------------------------------------
-- Q09 (Agregação + GROUP BY: COUNT, SUM, AVG - Atende à Pergunta 4)
-- Pergunta: Qual é a quantidade, o faturamento total e o ticket médio das
--           faturas pagas agrupados por plano de internet?
-- ----------------------------------------------------------------------------
SELECT
    p.nome                          AS plano,
    COUNT(f.id_fatura)              AS qtd_faturas_pagas,
    SUM(f.valor_total)              AS faturamento_total,
    ROUND(AVG(f.valor_total), 2)    AS ticket_medio
FROM plano p
INNER JOIN contrato ct ON ct.id_plano    = p.id_plano
INNER JOIN fatura f    ON f.id_contrato  = ct.id_contrato
WHERE f.status = 'PAGA'
GROUP BY p.id_plano, p.nome
ORDER BY faturamento_total DESC;

-- ----------------------------------------------------------------------------
-- Q10 (Agregação + GROUP BY: COUNT, SUM, MIN, MAX)
-- Pergunta: Qual é o volume financeiro recebido (quantidade, soma, menor e
--           maior pagamento) por forma de pagamento?
-- ----------------------------------------------------------------------------
SELECT
    forma_pagamento,
    COUNT(*)          AS qtd_pagamentos,
    SUM(valor_pago)   AS total_recebido,
    MIN(valor_pago)   AS menor_pagamento,
    MAX(valor_pago)   AS maior_pagamento
FROM pagamento
GROUP BY forma_pagamento
ORDER BY total_recebido DESC;

-- ----------------------------------------------------------------------------
-- Q11 (GROUP BY + HAVING - Atende à Pergunta 5 dos Requisitos)
-- Pergunta: Quais clientes acumulam mais de uma fatura atrasada e qual é o
--           valor total em atraso de cada um?
-- ----------------------------------------------------------------------------
SELECT
    c.id_cliente,
    c.nome             AS cliente,
    COUNT(f.id_fatura) AS qtd_faturas_atrasadas,
    SUM(f.valor_total) AS valor_total_atrasado
FROM cliente c
INNER JOIN contrato ct ON ct.id_cliente  = c.id_cliente
INNER JOIN fatura f    ON f.id_contrato  = ct.id_contrato
WHERE f.status = 'ATRASADA'
GROUP BY c.id_cliente, c.nome
HAVING COUNT(f.id_fatura) > 1
ORDER BY valor_total_atrasado DESC;

-- ----------------------------------------------------------------------------
-- Q12 (Consulta elaborada com subconsulta + LEFT JOIN + COALESCE - Pergunta 6)
-- Pergunta: Quais contratos ativos possuem receita mensal total (plano +
--           serviços adicionais ativos) acima da média geral dos contratos
--           ativos?
-- ----------------------------------------------------------------------------
SELECT
    ct.id_contrato,
    c.nome                                                   AS cliente,
    p.nome                                                   AS plano,
    ct.valor_contratado                                      AS valor_plano,
    COALESCE(SUM(cs.valor_cobrado), 0.00)                    AS valor_servicos,
    ct.valor_contratado + COALESCE(SUM(cs.valor_cobrado), 0) AS receita_mensal_total
FROM contrato ct
INNER JOIN cliente c ON c.id_cliente = ct.id_cliente
INNER JOIN plano p   ON p.id_plano   = ct.id_plano
LEFT JOIN contrato_servico cs
       ON cs.id_contrato = ct.id_contrato
      AND cs.ativo = TRUE
WHERE ct.status = 'ATIVO'
GROUP BY ct.id_contrato, c.nome, p.nome, ct.valor_contratado
HAVING (ct.valor_contratado + COALESCE(SUM(cs.valor_cobrado), 0)) > (
    SELECT AVG(sub.receita_total)
    FROM (
        SELECT
            c2.valor_contratado + COALESCE(SUM(cs2.valor_cobrado), 0) AS receita_total
        FROM contrato c2
        LEFT JOIN contrato_servico cs2
               ON cs2.id_contrato = c2.id_contrato
              AND cs2.ativo = TRUE
        WHERE c2.status = 'ATIVO'
        GROUP BY c2.id_contrato, c2.valor_contratado
    ) AS sub
)
ORDER BY receita_mensal_total DESC;
