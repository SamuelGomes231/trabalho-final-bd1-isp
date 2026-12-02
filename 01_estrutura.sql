-- ============================================================================
-- PROJETO FINAL BD1 - SISTEMA DE GERENCIAMENTO DE PROVEDOR DE INTERNET (ISP)
-- Arquivo: 01_estrutura.sql
-- Objetivo: Criação das 11 tabelas, chaves primárias, estrangeiras, UNIQUE e CHECK
-- SGBD: PostgreSQL
-- ============================================================================

-- 1. Tabela de Clientes (Assinantes PF ou PJ)
CREATE TABLE cliente (
    id_cliente    SERIAL       PRIMARY KEY,
    nome          VARCHAR(120) NOT NULL,
    tipo_pessoa   CHAR(2)      NOT NULL,
    cpf_cnpj      VARCHAR(18)  NOT NULL,
    email         VARCHAR(120) NOT NULL,
    telefone      VARCHAR(20)  NOT NULL,
    data_cadastro DATE         NOT NULL DEFAULT CURRENT_DATE,
    ativo         BOOLEAN      NOT NULL DEFAULT TRUE,

    CONSTRAINT uq_cliente_cpf_cnpj   UNIQUE (cpf_cnpj),
    CONSTRAINT uq_cliente_email      UNIQUE (email),
    CONSTRAINT chk_cliente_tipo_pess CHECK (tipo_pessoa IN ('PF', 'PJ'))
);

-- 2. Tabela de Endereços de Instalação (1:N com cliente)
CREATE TABLE endereco (
    id_endereco SERIAL       PRIMARY KEY,
    id_cliente  INTEGER      NOT NULL,
    logradouro  VARCHAR(150) NOT NULL,
    numero      VARCHAR(15)  NOT NULL,
    complemento VARCHAR(80),
    bairro      VARCHAR(80)  NOT NULL,
    cidade      VARCHAR(80)  NOT NULL,
    uf          CHAR(2)      NOT NULL,
    cep         CHAR(9)      NOT NULL,

    CONSTRAINT fk_endereco_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_endereco_uf CHECK (CHAR_LENGTH(TRIM(uf)) = 2)
);

-- 3. Tabela de Planos de Internet
CREATE TABLE plano (
    id_plano                 SERIAL        PRIMARY KEY,
    nome                     VARCHAR(80)   NOT NULL,
    velocidade_download_mbps INTEGER       NOT NULL,
    velocidade_upload_mbps   INTEGER       NOT NULL,
    tecnologia               VARCHAR(10)   NOT NULL,
    valor_mensal             NUMERIC(10,2) NOT NULL,
    fidelidade_meses         SMALLINT      NOT NULL DEFAULT 12,
    ativo                    BOOLEAN       NOT NULL DEFAULT TRUE,

    CONSTRAINT uq_plano_nome        UNIQUE (nome),
    CONSTRAINT chk_plano_download   CHECK (velocidade_download_mbps > 0),
    CONSTRAINT chk_plano_upload     CHECK (velocidade_upload_mbps > 0),
    CONSTRAINT chk_plano_tecnologia CHECK (tecnologia IN ('FIBRA', 'RADIO')),
    CONSTRAINT chk_plano_valor      CHECK (valor_mensal > 0),
    CONSTRAINT chk_plano_fidelidade CHECK (fidelidade_meses >= 0)
);

-- 4. Tabela de Serviços Adicionais
CREATE TABLE servico_adicional (
    id_servico   SERIAL        PRIMARY KEY,
    nome         VARCHAR(80)   NOT NULL,
    descricao    VARCHAR(255)  NOT NULL,
    valor_mensal NUMERIC(10,2) NOT NULL,
    ativo        BOOLEAN       NOT NULL DEFAULT TRUE,

    CONSTRAINT uq_servico_nome  UNIQUE (nome),
    CONSTRAINT chk_servico_valor CHECK (valor_mensal > 0)
);

-- 5. Tabela de Contratos
CREATE TABLE contrato (
    id_contrato      SERIAL        PRIMARY KEY,
    id_cliente       INTEGER       NOT NULL,
    id_endereco      INTEGER       NOT NULL,
    id_plano         INTEGER       NOT NULL,
    data_inicio      DATE          NOT NULL DEFAULT CURRENT_DATE,
    data_fim         DATE,
    dia_vencimento   SMALLINT      NOT NULL,
    valor_contratado NUMERIC(10,2) NOT NULL,
    status           VARCHAR(15)   NOT NULL DEFAULT 'ATIVO',

    CONSTRAINT fk_contrato_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_contrato_endereco FOREIGN KEY (id_endereco)
        REFERENCES endereco (id_endereco)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_contrato_plano FOREIGN KEY (id_plano)
        REFERENCES plano (id_plano)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_contrato_datas CHECK (data_fim IS NULL OR data_fim >= data_inicio),
    CONSTRAINT chk_contrato_dia_venc CHECK (dia_vencimento BETWEEN 1 AND 28),
    CONSTRAINT chk_contrato_valor CHECK (valor_contratado > 0),
    CONSTRAINT chk_contrato_status CHECK (status IN ('ATIVO', 'SUSPENSO', 'CANCELADO'))
);

-- 6. Tabela Associativa Contrato x Serviço Adicional (N:N)
CREATE TABLE contrato_servico (
    id_contrato   INTEGER       NOT NULL,
    id_servico    INTEGER       NOT NULL,
    data_adesao   DATE          NOT NULL DEFAULT CURRENT_DATE,
    valor_cobrado NUMERIC(10,2) NOT NULL,
    ativo         BOOLEAN       NOT NULL DEFAULT TRUE,

    CONSTRAINT pk_contrato_servico PRIMARY KEY (id_contrato, id_servico),
    CONSTRAINT fk_cs_contrato FOREIGN KEY (id_contrato)
        REFERENCES contrato (id_contrato)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_cs_servico FOREIGN KEY (id_servico)
        REFERENCES servico_adicional (id_servico)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_cs_valor CHECK (valor_cobrado > 0)
);

-- 7. Tabela de Faturas Mensais (1:N com contrato)
CREATE TABLE fatura (
    id_fatura       SERIAL        PRIMARY KEY,
    id_contrato     INTEGER       NOT NULL,
    competencia     CHAR(7)       NOT NULL,
    data_emissao    DATE          NOT NULL DEFAULT CURRENT_DATE,
    data_vencimento DATE          NOT NULL,
    valor_total     NUMERIC(10,2) NOT NULL,
    status          VARCHAR(15)   NOT NULL DEFAULT 'ABERTA',

    CONSTRAINT fk_fatura_contrato FOREIGN KEY (id_contrato)
        REFERENCES contrato (id_contrato)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT uq_fatura_contrato_comp UNIQUE (id_contrato, competencia),
    CONSTRAINT chk_fatura_competencia CHECK (competencia ~ '^[0-9]{4}-(0[1-9]|1[0-2])$'),
    CONSTRAINT chk_fatura_datas CHECK (data_vencimento >= data_emissao),
    CONSTRAINT chk_fatura_valor CHECK (valor_total > 0),
    CONSTRAINT chk_fatura_status CHECK (status IN ('ABERTA', 'PAGA', 'ATRASADA', 'CANCELADA'))
);

-- 8. Tabela de Pagamentos (1:N com fatura)
CREATE TABLE pagamento (
    id_pagamento     SERIAL        PRIMARY KEY,
    id_fatura        INTEGER       NOT NULL,
    data_pagamento   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor_pago       NUMERIC(10,2) NOT NULL,
    forma_pagamento  VARCHAR(15)   NOT NULL,
    codigo_transacao VARCHAR(60)   NOT NULL,

    CONSTRAINT fk_pagamento_fatura FOREIGN KEY (id_fatura)
        REFERENCES fatura (id_fatura)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT uq_pagamento_transacao UNIQUE (codigo_transacao),
    CONSTRAINT chk_pagamento_valor CHECK (valor_pago > 0),
    CONSTRAINT chk_pagamento_forma CHECK (forma_pagamento IN ('PIX', 'BOLETO', 'CARTAO', 'DINHEIRO'))
);

-- 9. Tabela de Equipamentos (FK opcional para contrato)
CREATE TABLE equipamento (
    id_equipamento SERIAL      PRIMARY KEY,
    id_contrato    INTEGER,
    numero_serie   VARCHAR(50) NOT NULL,
    mac_address    CHAR(17)    NOT NULL,
    fabricante     VARCHAR(60) NOT NULL,
    modelo         VARCHAR(60) NOT NULL,
    tipo           VARCHAR(15) NOT NULL,
    data_aquisicao DATE        NOT NULL,
    status         VARCHAR(15) NOT NULL DEFAULT 'ESTOQUE',

    CONSTRAINT fk_equipamento_contrato FOREIGN KEY (id_contrato)
        REFERENCES contrato (id_contrato)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    CONSTRAINT uq_equip_numero_serie UNIQUE (numero_serie),
    CONSTRAINT uq_equip_mac_address  UNIQUE (mac_address),
    CONSTRAINT chk_equip_tipo   CHECK (tipo IN ('ONU', 'ROTEADOR', 'ANTENA', 'SWITCH')),
    CONSTRAINT chk_equip_status CHECK (status IN ('ESTOQUE', 'INSTALADO', 'MANUTENCAO', 'DESCARTADO'))
);

-- 10. Tabela de Técnicos
CREATE TABLE tecnico (
    id_tecnico    SERIAL       PRIMARY KEY,
    nome          VARCHAR(120) NOT NULL,
    cpf           CHAR(14)     NOT NULL,
    email         VARCHAR(120) NOT NULL,
    telefone      VARCHAR(20)  NOT NULL,
    especialidade VARCHAR(15)  NOT NULL,
    ativo         BOOLEAN      NOT NULL DEFAULT TRUE,

    CONSTRAINT uq_tecnico_cpf   UNIQUE (cpf),
    CONSTRAINT uq_tecnico_email UNIQUE (email),
    CONSTRAINT chk_tecnico_esp  CHECK (especialidade IN ('FIBRA', 'RADIO', 'REDES', 'SUPORTE_N2'))
);

-- 11. Tabela de Chamados de Suporte (FK obrigatória para contrato, opcional para tecnico)
CREATE TABLE chamado_suporte (
    id_chamado      SERIAL      PRIMARY KEY,
    id_contrato     INTEGER     NOT NULL,
    id_tecnico      INTEGER,
    protocolo       VARCHAR(25) NOT NULL,
    categoria       VARCHAR(25) NOT NULL,
    prioridade      VARCHAR(10) NOT NULL DEFAULT 'MEDIA',
    data_abertura   TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_fechamento TIMESTAMP,
    status          VARCHAR(20) NOT NULL DEFAULT 'ABERTO',
    descricao       TEXT        NOT NULL,

    CONSTRAINT fk_chamado_contrato FOREIGN KEY (id_contrato)
        REFERENCES contrato (id_contrato)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_chamado_tecnico FOREIGN KEY (id_tecnico)
        REFERENCES tecnico (id_tecnico)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    CONSTRAINT uq_chamado_protocolo UNIQUE (protocolo),
    CONSTRAINT chk_chamado_categoria CHECK (
        categoria IN ('SEM_CONEXAO', 'LENTIDAO', 'INSTALACAO', 'TROCA_EQUIPAMENTO', 'FINANCEIRO')
    ),
    CONSTRAINT chk_chamado_prioridade CHECK (
        prioridade IN ('BAIXA', 'MEDIA', 'ALTA', 'CRITICA')
    ),
    CONSTRAINT chk_chamado_status CHECK (
        status IN ('ABERTO', 'EM_ATENDIMENTO', 'RESOLVIDO', 'CANCELADO')
    ),
    CONSTRAINT chk_chamado_datas CHECK (
        data_fechamento IS NULL OR data_fechamento >= data_abertura
    )
);
