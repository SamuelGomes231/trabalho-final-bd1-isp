-- ============================================================================
-- PROJETO FINAL BD1 - SISTEMA DE GERENCIAMENTO DE PROVEDOR DE INTERNET (ISP)
-- Arquivo: 03_dados.sql
-- Objetivo: Carga inicial de dados exclusivamente fictícios para as 11 tabelas
-- ============================================================================

-- 1. Clientes (8 registros: 6 PF, 2 PJ; 7 ativos, 1 inativo)
INSERT INTO cliente (nome, tipo_pessoa, cpf_cnpj, email, telefone, data_cadastro, ativo, observacao) VALUES
('Ana Clara Silva',        'PF', '111.222.333-44',     'ana.silva@exemplo.com.br',      '(18) 99101-1001', '2025-03-10', TRUE,  'Cliente residencial pontual'),
('Bruno Henrique Souza',   'PF', '222.333.444-55',     'bruno.souza@exemplo.com.br',    '(18) 99102-2002', '2025-05-18', TRUE,  NULL),
('Padaria Pão Dourado Ltda','PJ','12.345.678/0001-90', 'contato@paodourado.exemplo.br', '(18) 3642-3003',  '2025-06-02', TRUE,  'Solicita suporte em horário comercial'),
('Carlos Eduardo Lima',    'PF', '333.444.555-66',     'carlos.lima@exemplo.com.br',    '(18) 99104-4004', '2025-08-14', TRUE,  NULL),
('Mariana Costa Oliveira', 'PF', '444.555.666-77',     'mariana.costa@exemplo.com.br',  '(18) 99105-5005', '2026-01-09', TRUE,  'Prefere contato via WhatsApp'),
('TechSolucoes Birigui Ltda','PJ','23.456.789/0001-01','ti@techsolucoes.exemplo.br',    '(18) 3644-6006',  '2026-02-20', TRUE,  'Link corporativo principal'),
('Fernanda Alves Rocha',   'PF', '555.666.777-88',     'fernanda.rocha@exemplo.com.br', '(18) 99107-7007', '2026-04-05', TRUE,  NULL),
('Roberto Mendes Ferreira','PF', '666.777.888-99',     'roberto.mendes@exemplo.com.br', '(18) 99108-8008', '2024-11-12', FALSE, 'Cadastro inativo após encerramento');

-- 2. Endereços (10 registros; alguns clientes com 2 endereços)
INSERT INTO endereco (id_cliente, logradouro, numero, complemento, bairro, cidade, uf, cep) VALUES
(1, 'Rua Saudades',              '450',  'Casa',       'Centro',          'Birigui',   'SP', '16200-010'),
(2, 'Avenida Euclides Miragaia', '1280', 'Apto 24',    'Vila Silvares',   'Birigui',   'SP', '16200-120'),
(3, 'Rua Barão do Rio Branco',   '89',   'Loja 01',    'Centro',          'Birigui',   'SP', '16200-025'),
(3, 'Rua Anhanguera',            '310',  'Depósito',   'Jardim Toselar',  'Birigui',   'SP', '16202-110'),
(4, 'Avenida Brasília',          '905',  NULL,         'Nova Yorque',     'Araçatuba', 'SP', '16018-000'),
(5, 'Rua Bahia',                 '215',  'Fundos',     'Vila Industrial', 'Penápolis', 'SP', '16300-050'),
(6, 'Avenida Nelson Calixto',    '740',  'Sala 03',    'Patrimônio Silvares','Birigui','SP', '16201-200'),
(7, 'Rua Minas Gerais',          '112',  NULL,         'Centro',          'Bilac',     'SP', '16210-000'),
(8, 'Rua Tupi',                  '55',   NULL,         'Jardim Pérola',   'Birigui',   'SP', '16201-040'),
(1, 'Estrada Municipal BGI-04',  'S/N',  'Chácara Sol','Zona Rural',      'Birigui',   'SP', '16209-899');

-- 3. Planos (6 registros; plano 6 sem contratos para demonstrar LEFT JOIN)
INSERT INTO plano (nome, velocidade_download_mbps, velocidade_upload_mbps, tecnologia, valor_mensal, fidelidade_meses, ativo) VALUES
('Fibra 200 Mega Essencial',  200,  100, 'FIBRA',  89.90,  12, TRUE),
('Fibra 400 Mega Família',    400,  200, 'FIBRA',  119.90, 12, TRUE),
('Fibra 600 Mega Ultra',      600,  300, 'FIBRA',  149.90, 12, TRUE),
('Fibra 800 Mega Corporativo',800,  400, 'FIBRA',  249.90, 24, TRUE),
('Rádio 50 Mega Rural',       50,   25,  'RADIO',  79.90,  12, TRUE),
('Fibra 1000 Mega Gamer',     1000, 500, 'FIBRA',  299.90, 12, TRUE);

-- 4. Serviços Adicionais (5 registros)
INSERT INTO servico_adicional (nome, descricao, valor_mensal, ativo) VALUES
('IP Fixo Público',       'Endereço IPv4 fixo dedicado para acesso remoto e servidores', 35.00, TRUE),
('Wi-Fi Mesh Adicional',  'Ponto repetidor Mesh em comodato para ampliar cobertura',      25.00, TRUE),
('Telefonia VoIP Ilimitada','Linha fixa digital com ligações ilimitadas locais',         29.90, TRUE),
('Suporte Prioritário 24h','SLA reduzido com atendimento técnico prioritário',           40.00, TRUE),
('Segurança Residencial', 'Filtro DNS contra malware e controle parental na rede',       15.00, TRUE);

-- 5. Contratos (8 registros; contrato 8 cancelado e sem faturas para teste de exclusão)
INSERT INTO contrato (id_cliente, id_endereco, id_plano, data_inicio, data_fim, dia_vencimento, valor_contratado, status) VALUES
(1, 1,  2, '2025-03-15', NULL,         10, 119.90, 'ATIVO'),
(2, 2,  1, '2025-05-20', NULL,         15,  89.90, 'ATIVO'),
(3, 3,  4, '2025-06-05', NULL,         5,  249.90, 'ATIVO'),
(4, 5,  3, '2025-08-20', NULL,         20, 149.90, 'ATIVO'),
(5, 6,  2, '2026-01-12', NULL,         10, 119.90, 'ATIVO'),
(6, 7,  4, '2026-02-25', NULL,         5,  249.90, 'ATIVO'),
(7, 8,  5, '2026-04-10', NULL,         25,  79.90, 'SUSPENSO'),
(8, 9,  1, '2024-11-15', '2025-02-10', 10,  89.90, 'CANCELADO');

-- 6. Contrato x Serviço Adicional (10 registros, incluindo 1 no contrato 8)
INSERT INTO contrato_servico (id_contrato, id_servico, data_adesao, valor_cobrado, ativo) VALUES
(1, 2, '2025-03-15', 25.00, TRUE),
(1, 5, '2025-09-01', 15.00, TRUE),
(2, 5, '2025-05-20', 15.00, TRUE),
(3, 1, '2025-06-05', 35.00, TRUE),
(3, 4, '2025-06-05', 40.00, TRUE),
(4, 2, '2025-08-20', 25.00, TRUE),
(5, 3, '2026-01-12', 29.90, TRUE),
(6, 1, '2026-02-25', 35.00, TRUE),
(6, 4, '2026-02-25', 40.00, TRUE),
(8, 2, '2024-11-15', 25.00, FALSE);

-- 7. Faturas (14 registros; contrato 8 propositalmente sem faturas)
INSERT INTO fatura (id_contrato, competencia, data_emissao, data_vencimento, valor_total, status) VALUES
(1, '2026-09', '2026-09-01', '2026-09-10', 159.90, 'PAGA'),
(1, '2026-10', '2026-10-01', '2026-10-10', 159.90, 'PAGA'),
(1, '2026-11', '2026-11-01', '2026-11-10', 159.90, 'ABERTA'),
(2, '2026-09', '2026-09-05', '2026-09-15', 104.90, 'PAGA'),
(2, '2026-10', '2026-10-05', '2026-10-15', 104.90, 'ATRASADA'),
(2, '2026-11', '2026-11-05', '2026-11-15', 104.90, 'ATRASADA'),
(3, '2026-09', '2026-08-26', '2026-09-05', 324.90, 'PAGA'),
(3, '2026-10', '2026-09-25', '2026-10-05', 324.90, 'PAGA'),
(4, '2026-10', '2026-10-10', '2026-10-20', 174.90, 'PAGA'),
(4, '2026-11', '2026-11-10', '2026-11-20', 174.90, 'ABERTA'),
(5, '2026-10', '2026-10-01', '2026-10-10', 149.80, 'PAGA'),
(6, '2026-10', '2026-09-25', '2026-10-05', 324.90, 'PAGA'),
(7, '2026-09', '2026-09-15', '2026-09-25',  79.90, 'ATRASADA'),
(7, '2026-10', '2026-10-15', '2026-10-25',  79.90, 'CANCELADA');

-- 8. Pagamentos (10 registros cobrindo as 8 faturas PAGAS; faturas 1 e 7 quitadas em 2 parcelas)
INSERT INTO pagamento (id_fatura, data_pagamento, valor_pago, forma_pagamento, codigo_transacao) VALUES
(1,  '2026-09-09 14:20:00', 100.00, 'PIX',      'PIX-20260909-0001A'),
(1,  '2026-09-10 09:10:00',  59.90, 'PIX',      'PIX-20260910-0001B'),
(2,  '2026-10-08 16:45:00', 159.90, 'BOLETO',   'BOL-20261008-0002'),
(4,  '2026-09-14 11:05:00', 104.90, 'CARTAO',   'CRD-20260914-0004'),
(7,  '2026-09-04 10:00:00', 200.00, 'PIX',      'PIX-20260904-0007A'),
(7,  '2026-09-05 15:30:00', 124.90, 'DINHEIRO', 'DIN-20260905-0007B'),
(8,  '2026-10-05 08:50:00', 324.90, 'BOLETO',   'BOL-20261005-0008'),
(9,  '2026-10-19 18:12:00', 174.90, 'PIX',      'PIX-20261019-0009'),
(11, '2026-10-09 13:40:00', 149.80, 'CARTAO',   'CRD-20261009-0011'),
(12, '2026-10-03 17:22:00', 324.90, 'PIX',      'PIX-20261003-0012');

-- 9. Equipamentos (8 registros; 4 sem vínculo contratual e 1 vinculado ao contrato 8)
INSERT INTO equipamento (id_contrato, numero_serie, mac_address, fabricante, modelo, tipo, data_aquisicao, status) VALUES
(1,    'SN-HW-2025-0001', '00:1A:2B:3C:4D:01', 'Huawei',    'EchoLife HG8145V5 Dual Band AC1200',     'ONU',      '2025-01-15', 'INSTALADO'),
(2,    'SN-TP-2025-0002', '00:1A:2B:3C:4D:02', 'TP-Link',   'Archer C6 Gigabit MU-MIMO',              'ROTEADOR', '2025-02-20', 'INSTALADO'),
(3,    'SN-MK-2025-0003', '00:1A:2B:3C:4D:03', 'MikroTik',  'RB4011iGS+RM Enterprise Gigabit Router', 'ROTEADOR', '2025-03-10', 'INSTALADO'),
(8,    'SN-ZT-2024-0004', '00:1A:2B:3C:4D:04', 'ZTE',       'F670L GPON Optical Network Terminal',    'ONU',      '2024-10-05', 'INSTALADO'),
(NULL, 'SN-UB-2025-0005', '00:1A:2B:3C:4D:05', 'Ubiquiti',  'LiteBeam 5AC Gen2 Long Range',           'ANTENA',   '2025-04-12', 'ESTOQUE'),
(NULL, 'SN-HW-2026-0006', '00:1A:2B:3C:4D:06', 'Huawei',    'OptiXstar EG8145X6 Wi-Fi 6 AX3000',      'ONU',      '2026-01-18', 'ESTOQUE'),
(NULL, 'SN-DL-2024-0007', '00:1A:2B:3C:4D:07', 'D-Link',    'DGS-1100-08V2 Smart Managed Switch',     'SWITCH',   '2024-06-22', 'MANUTENCAO'),
(NULL, 'SN-TP-2023-0008', '00:1A:2B:3C:4D:08', 'TP-Link',   'TL-WR840N N300 Básico',                  'ROTEADOR', '2023-03-01', 'DESCARTADO');

-- 10. Técnicos (6 registros; técnico 6 sem chamados atribuídos)
INSERT INTO tecnico (nome, cpf, email, telefone, especialidade, ativo) VALUES
('Lucas Gabriel Pereira',  '701.802.903-11', 'lucas.pereira@isp.exemplo.br',  '(18) 99201-0001', 'FIBRA',      TRUE),
('Rafael Augusto Martins', '702.803.904-22', 'rafael.martins@isp.exemplo.br', '(18) 99202-0002', 'REDES',      TRUE),
('Juliana Ribeiro Santos', '703.804.905-33', 'juliana.santos@isp.exemplo.br', '(18) 99203-0003', 'SUPORTE_N2', TRUE),
('Diego Henrique Gomes',   '704.805.906-44', 'diego.gomes@isp.exemplo.br',    '(18) 99204-0004', 'RADIO',      TRUE),
('Patrícia Nogueira Dias', '705.806.907-55', 'patricia.dias@isp.exemplo.br',  '(18) 99205-0005', 'FIBRA',      FALSE),
('Thiago Vinicius Barbosa','706.807.908-66', 'thiago.barbosa@isp.exemplo.br', '(18) 99206-0006', 'REDES',      TRUE);

-- 11. Chamados de Suporte (10 registros; todos RESOLVIDOS com data_fechamento preenchida)
INSERT INTO chamado_suporte (id_contrato, id_tecnico, protocolo, categoria, prioridade, data_abertura, data_fechamento, status, descricao) VALUES
(1, 1,    'OS-2026-0001', 'INSTALACAO',        'MEDIA',   '2026-03-15 09:00:00', '2026-03-15 11:30:00', 'RESOLVIDO',      'Instalação inicial de fibra óptica concluída.'),
(2, 3,    'OS-2026-0002', 'LENTIDAO',          'MEDIA',   '2026-08-10 14:15:00', '2026-08-10 16:40:00', 'RESOLVIDO',      'Ajuste de canal Wi-Fi 5GHz no roteador.'),
(3, 2,    'OS-2026-0003', 'SEM_CONEXAO',       'CRITICA', '2026-09-02 08:10:00', '2026-09-02 10:05:00', 'RESOLVIDO',      'Fusão de fibra rompida na caixa de atendimento.'),
(4, 1,    'OS-2026-0004', 'TROCA_EQUIPAMENTO', 'ALTA',    '2026-09-20 13:00:00', '2026-09-21 09:45:00', 'RESOLVIDO',      'Substituição de fonte de alimentação da ONU.'),
(5, 3,    'OS-2026-0005', 'FINANCEIRO',        'BAIXA',   '2026-10-04 10:20:00', '2026-10-04 11:00:00', 'RESOLVIDO',      'Solicitação de segunda via de fatura.'),
(6, 2,    'OS-2026-0006', 'LENTIDAO',          'ALTA',    '2026-11-10 15:30:00', NULL,                  'EM_ATENDIMENTO', 'Análise de perda de pacotes em horário de pico.'),
(1, NULL, 'OS-2026-0007', 'SEM_CONEXAO',       'CRITICA', '2026-11-28 08:45:00', NULL,                  'ABERTO',         'ONU com LED LOS piscando em vermelho.'),
(7, 4,    'OS-2026-0008', 'SEM_CONEXAO',       'MEDIA',   '2026-10-18 11:10:00', NULL,                  'CANCELADO',      'Cliente suspenso por inadimplência antes da visita.'),
(8, 5,    'OS-2026-0009', 'TROCA_EQUIPAMENTO', 'BAIXA',   '2025-02-10 10:00:00', '2025-02-10 15:00:00', 'RESOLVIDO',      'Retirada de equipamento após cancelamento.'),
(3, NULL, 'OS-2026-0010', 'LENTIDAO',          'ALTA',    '2026-11-29 17:05:00', NULL,                  'ABERTO',         'Oscilação de upload reportada pelo setor fiscal.');
