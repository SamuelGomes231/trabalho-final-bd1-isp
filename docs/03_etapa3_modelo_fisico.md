# Etapa 3 — Elaboração do Modelo Físico e Dicionário de Dados

**Disciplina:** Banco de Dados I — IFSP Campus Birigui  
**Tema:** Sistema de Gerenciamento de Provedor de Internet (ISP)  
**SGBD Alvo:** PostgreSQL  

---

## 1. Transformação do DER Conceitual para o Modelo Físico (11 Tabelas)

Na conversão do Modelo Conceitual (Etapa 2) para o Modelo Físico em PostgreSQL:
- Cada uma das **10 entidades fortes** foi mapeada para uma tabela com chave primária substituta (`SERIAL`), preservando chaves naturais (`cpf_cnpj`, `email`, `nome`, `numero_serie`, `mac_address`, `codigo_transacao`, `protocolo`) com restrições `UNIQUE`.
- Todos os relacionamentos `1:N` foram resolvidos pela propagação da chave estrangeira (`FOREIGN KEY`) para o lado `N` (`endereco`, `contrato`, `fatura`, `pagamento`, `equipamento`, `chamado_suporte`).
- O relacionamento `N:N` **`CONTRATA`** entre `CONTRATO` e `SERVICO_ADICIONAL` foi resolvido pela criação da **11ª tabela**, a associativa **`contrato_servico`**, com chave primária composta `(id_contrato, id_servico)` e os atributos próprios do vínculo (`data_adesao`, `valor_cobrado`, `ativo`). Essa escolha impede a duplicação do mesmo serviço adicional em um mesmo contrato e mantém o histórico de adesão e valor negociado.

> **Nota sobre evolução estrutural (`02_alteracoes.sql`):** Este documento descreve o **estado final consolidado** do modelo físico após a execução do código SQL `02_alteracoes.sql` (que será implementado na Etapa 4), incluindo:
> 1. Adição da coluna `observacao VARCHAR(255)` em `cliente`.
> 2. Ampliação da coluna `modelo` em `equipamento` de `VARCHAR(60)` para `VARCHAR(100)`.
> 3. Adição da restrição `chk_chamado_resolucao_fechamento` em `chamado_suporte`.

---

## 2. Esquema de Tabelas (PostgreSQL)

### 2.1 `cliente`
- **PK:** `id_cliente`
- **UNIQUE:** `cpf_cnpj`, `email`
- **CHECK:** `tipo_pessoa IN ('PF', 'PJ')`

### 2.2 `endereco`
- **PK:** `id_endereco`
- **FK:** `id_cliente` → `cliente(id_cliente)` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- **CHECK:** `CHAR_LENGTH(TRIM(uf)) = 2`

### 2.3 `plano`
- **PK:** `id_plano`
- **UNIQUE:** `nome`
- **CHECK:** `velocidade_download_mbps > 0`, `velocidade_upload_mbps > 0`, `tecnologia IN ('FIBRA', 'RADIO')`, `valor_mensal > 0`, `fidelidade_meses >= 0`

### 2.4 `servico_adicional`
- **PK:** `id_servico`
- **UNIQUE:** `nome`
- **CHECK:** `valor_mensal > 0`

### 2.5 `contrato`
- **PK:** `id_contrato`
- **FKs:**
  - `id_cliente` → `cliente(id_cliente)` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
  - `id_endereco` → `endereco(id_endereco)` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
  - `id_plano` → `plano(id_plano)` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- **CHECK:** `dia_vencimento BETWEEN 1 AND 28`, `valor_contratado > 0`, `status IN ('ATIVO', 'SUSPENSO', 'CANCELADO')`, `data_fim IS NULL OR data_fim >= data_inicio`

### 2.6 `contrato_servico` *(Tabela Associativa N:N)*
- **PK composta:** `(id_contrato, id_servico)`
- **FKs:**
  - `id_contrato` → `contrato(id_contrato)` (`ON UPDATE CASCADE`, `ON DELETE CASCADE`)
  - `id_servico` → `servico_adicional(id_servico)` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- **CHECK:** `valor_cobrado > 0`

### 2.7 `fatura`
- **PK:** `id_fatura`
- **FK:** `id_contrato` → `contrato(id_contrato)` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- **UNIQUE composta:** `(id_contrato, competencia)`
- **CHECK:** `competencia ~ '^[0-9]{4}-(0[1-9]|1[0-2])$'`, `valor_total > 0`, `status IN ('ABERTA', 'PAGA', 'ATRASADA', 'CANCELADA')`, `data_vencimento >= data_emissao`

### 2.8 `pagamento`
- **PK:** `id_pagamento`
- **FK:** `id_fatura` → `fatura(id_fatura)` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- **UNIQUE:** `codigo_transacao`
- **CHECK:** `valor_pago > 0`, `forma_pagamento IN ('PIX', 'BOLETO', 'CARTAO', 'DINHEIRO')`

### 2.9 `equipamento`
- **PK:** `id_equipamento`
- **FK (opcional):** `id_contrato` → `contrato(id_contrato)` (`ON UPDATE CASCADE`, `ON DELETE SET NULL`)
- **UNIQUE:** `numero_serie`, `mac_address`
- **CHECK:** `tipo IN ('ONU', 'ROTEADOR', 'ANTENA', 'SWITCH')`, `status IN ('ESTOQUE', 'INSTALADO', 'MANUTENCAO', 'DESCARTADO')`

### 2.10 `tecnico`
- **PK:** `id_tecnico`
- **UNIQUE:** `cpf`, `email`
- **CHECK:** `especialidade IN ('FIBRA', 'RADIO', 'REDES', 'SUPORTE_N2')`

### 2.11 `chamado_suporte`
- **PK:** `id_chamado`
- **FKs:**
  - `id_contrato` → `contrato(id_contrato)` (`ON UPDATE CASCADE`, `ON DELETE CASCADE`)
  - `id_tecnico` (opcional) → `tecnico(id_tecnico)` (`ON UPDATE CASCADE`, `ON DELETE SET NULL`)
- **UNIQUE:** `protocolo`
- **CHECK:**
  - `categoria IN ('SEM_CONEXAO', 'LENTIDAO', 'INSTALACAO', 'TROCA_EQUIPAMENTO', 'FINANCEIRO')`
  - `prioridade IN ('BAIXA', 'MEDIA', 'ALTA', 'CRITICA')`
  - `status IN ('ABERTO', 'EM_ATENDIMENTO', 'RESOLVIDO', 'CANCELADO')`
  - `data_fechamento IS NULL OR data_fechamento >= data_abertura`
  - `status <> 'RESOLVIDO' OR data_fechamento IS NOT NULL` *(adicionada via `ALTER TABLE`)*

---

## 3. Mapa de Chaves Estrangeiras e Regras Referenciais (`ON UPDATE` / `ON DELETE`)

| Tabela Origem | Coluna FK | Tabela.Coluna Referenciada | `ON UPDATE` | `ON DELETE` | Justificativa |
| :--- | :--- | :--- | :---: | :---: | :--- |
| `endereco` | `id_cliente` | `cliente.id_cliente` | `CASCADE` | `RESTRICT` | Impede excluir cliente que possua endereços cadastrados. |
| `contrato` | `id_cliente` | `cliente.id_cliente` | `CASCADE` | `RESTRICT` | Preserva o histórico contratual; cliente com contratos deve ser inativado, não excluído. |
| `contrato` | `id_endereco` | `endereco.id_endereco` | `CASCADE` | `RESTRICT` | Impede excluir um endereço vinculado a contratos. |
| `contrato` | `id_plano` | `plano.id_plano` | `CASCADE` | `RESTRICT` | Impede excluir plano utilizado por contratos; planos fora de oferta devem ser desativados (`ativo = FALSE`). |
| `contrato_servico` | `id_contrato` | `contrato.id_contrato` | `CASCADE` | `CASCADE` | Tabela associativa dependente do contrato; ao excluir um contrato sem faturas, seus vínculos de serviços adicionais perdem sentido e são removidos em cascata. |
| `contrato_servico` | `id_servico` | `servico_adicional.id_servico` | `CASCADE` | `RESTRICT` | Impede excluir serviço adicional enquanto houver contratos vinculados a ele. |
| `fatura` | `id_contrato` | `contrato.id_contrato` | `CASCADE` | `RESTRICT` | Protege o histórico financeiro: não permite excluir contratos que já possuam faturas emitidas. |
| `pagamento` | `id_fatura` | `fatura.id_fatura` | `CASCADE` | `RESTRICT` | Protege a rastreabilidade financeira: impede excluir fatura que já possua pagamentos registrados. |
| `equipamento` | `id_contrato` | `contrato.id_contrato` | `CASCADE` | `SET NULL` | Equipamento é patrimônio do provedor; se o contrato for excluído, o equipamento é apenas desvinculado (`id_contrato = NULL`) sem apagar seu registro patrimonial. |
| `chamado_suporte` | `id_contrato` | `contrato.id_contrato` | `CASCADE` | `CASCADE` | Chamados pertencem exclusivamente a um contrato; caso um contrato sem faturas seja excluído (ex.: cancelamento imediato/teste), seus chamados são removidos em cascata. |
| `chamado_suporte` | `id_tecnico` | `tecnico.id_tecnico` | `CASCADE` | `SET NULL` | Se um técnico for desligado/removido, os chamados atendidos por ele preservam o histórico ficando sem técnico atribuído (`NULL`). |

> **Uso de `ON UPDATE CASCADE`:** Adotado uniformemente para manter integridade caso uma chave primária seja atualizada em manutenção administrativa, embora chaves `SERIAL` raramente mudem.

---

## 4. Dicionário de Dados Completo

| Tabela | Coluna | Descrição | Tipo | Obrigatoriedade | Restrições |
| :--- | :--- | :--- | :--- | :---: | :--- |
| `cliente` | `id_cliente` | Identificador único do cliente | `SERIAL` | `NOT NULL` | `PRIMARY KEY` |
| `cliente` | `nome` | Nome completo ou razão social | `VARCHAR(120)` | `NOT NULL` | — |
| `cliente` | `tipo_pessoa` | Classificação jurídica do assinante | `CHAR(2)` | `NOT NULL` | `CHECK (tipo_pessoa IN ('PF', 'PJ'))` |
| `cliente` | `cpf_cnpj` | Documento CPF ou CNPJ formatado | `VARCHAR(18)` | `NOT NULL` | `UNIQUE` |
| `cliente` | `email` | E-mail principal de contato | `VARCHAR(120)` | `NOT NULL` | `UNIQUE` |
| `cliente` | `telefone` | Telefone de contato / WhatsApp | `VARCHAR(20)` | `NOT NULL` | — |
| `cliente` | `data_cadastro` | Data de ingresso do cliente | `DATE` | `NOT NULL` | `DEFAULT CURRENT_DATE` |
| `cliente` | `ativo` | Indica se o cadastro está ativo | `BOOLEAN` | `NOT NULL` | `DEFAULT TRUE` |
| `cliente` | `observacao` | Observações cadastrais gerais *(via `ALTER TABLE`)* | `VARCHAR(255)` | `NULL` | — |
| `endereco` | `id_endereco` | Identificador único do endereço | `SERIAL` | `NOT NULL` | `PRIMARY KEY` |
| `endereco` | `id_cliente` | Cliente proprietário do endereço | `INTEGER` | `NOT NULL` | `FK -> cliente(id_cliente)` (`RESTRICT`) |
| `endereco` | `logradouro` | Rua, avenida ou travessa | `VARCHAR(150)` | `NOT NULL` | — |
| `endereco` | `numero` | Número do imóvel (ou S/N) | `VARCHAR(15)` | `NOT NULL` | — |
| `endereco` | `complemento` | Bloco, apartamento ou referência | `VARCHAR(80)` | `NULL` | — |
| `endereco` | `bairro` | Bairro do endereço | `VARCHAR(80)` | `NOT NULL` | — |
| `endereco` | `cidade` | Município da instalação | `VARCHAR(80)` | `NOT NULL` | — |
| `endereco` | `uf` | Sigla da Unidade Federativa | `CHAR(2)` | `NOT NULL` | `CHECK (CHAR_LENGTH(TRIM(uf)) = 2)` |
| `endereco` | `cep` | Código de Endereçamento Postal | `CHAR(9)` | `NOT NULL` | — |
| `plano` | `id_plano` | Identificador único do plano | `SERIAL` | `NOT NULL` | `PRIMARY KEY` |
| `plano` | `nome` | Nome comercial do plano | `VARCHAR(80)` | `NOT NULL` | `UNIQUE` |
| `plano` | `velocidade_download_mbps` | Taxa nominal de download em Mbps | `INTEGER` | `NOT NULL` | `CHECK (velocidade_download_mbps > 0)` |
| `plano` | `velocidade_upload_mbps` | Taxa nominal de upload em Mbps | `INTEGER` | `NOT NULL` | `CHECK (velocidade_upload_mbps > 0)` |
| `plano` | `tecnologia` | Meio físico de entrega do sinal | `VARCHAR(10)` | `NOT NULL` | `CHECK (tecnologia IN ('FIBRA', 'RADIO'))` |
| `plano` | `valor_mensal` | Preço mensal de tabela do plano | `NUMERIC(10,2)` | `NOT NULL` | `CHECK (valor_mensal > 0)` |
| `plano` | `fidelidade_meses` | Prazo mínimo de permanência em meses | `SMALLINT` | `NOT NULL` | `DEFAULT 12`, `CHECK (fidelidade_meses >= 0)` |
| `plano` | `ativo` | Indica se o plano está disponível | `BOOLEAN` | `NOT NULL` | `DEFAULT TRUE` |
| `servico_adicional` | `id_servico` | Identificador único do serviço extra | `SERIAL` | `NOT NULL` | `PRIMARY KEY` |
| `servico_adicional` | `nome` | Nome do serviço adicional | `VARCHAR(80)` | `NOT NULL` | `UNIQUE` |
| `servico_adicional` | `descricao` | Detalhamento do serviço ofertado | `VARCHAR(255)` | `NOT NULL` | — |
| `servico_adicional` | `valor_mensal` | Valor mensal padrão do serviço | `NUMERIC(10,2)` | `NOT NULL` | `CHECK (valor_mensal > 0)` |
| `servico_adicional` | `ativo` | Indica se o serviço é comercializado | `BOOLEAN` | `NOT NULL` | `DEFAULT TRUE` |
| `contrato` | `id_contrato` | Identificador único do contrato | `SERIAL` | `NOT NULL` | `PRIMARY KEY` |
| `contrato` | `id_cliente` | Cliente titular do contrato | `INTEGER` | `NOT NULL` | `FK -> cliente(id_cliente)` (`RESTRICT`) |
| `contrato` | `id_endereco` | Endereço da instalação | `INTEGER` | `NOT NULL` | `FK -> endereco(id_endereco)` (`RESTRICT`) |
| `contrato` | `id_plano` | Plano contratado | `INTEGER` | `NOT NULL` | `FK -> plano(id_plano)` (`RESTRICT`) |
| `contrato` | `data_inicio` | Data de início da vigência | `DATE` | `NOT NULL` | `DEFAULT CURRENT_DATE` |
| `contrato` | `data_fim` | Data de encerramento, se houver | `DATE` | `NULL` | `CHECK (data_fim IS NULL OR data_fim >= data_inicio)` |
| `contrato` | `dia_vencimento` | Dia escolhido para vencimento mensal | `SMALLINT` | `NOT NULL` | `CHECK (dia_vencimento BETWEEN 1 AND 28)` |
| `contrato` | `valor_contratado` | Valor mensal acordado do plano | `NUMERIC(10,2)` | `NOT NULL` | `CHECK (valor_contratado > 0)` |
| `contrato` | `status` | Situação atual do contrato | `VARCHAR(15)` | `NOT NULL` | `DEFAULT 'ATIVO'`, `CHECK (status IN ('ATIVO', 'SUSPENSO', 'CANCELADO'))` |
| `contrato_servico` | `id_contrato` | Contrato que contratou o serviço | `INTEGER` | `NOT NULL` | `PK` (composta), `FK -> contrato(id_contrato)` (`CASCADE`) |
| `contrato_servico` | `id_servico` | Serviço adicional contratado | `INTEGER` | `NOT NULL` | `PK` (composta), `FK -> servico_adicional(id_servico)` (`RESTRICT`) |
| `contrato_servico` | `data_adesao` | Data de inclusão do serviço no contrato | `DATE` | `NOT NULL` | `DEFAULT CURRENT_DATE` |
| `contrato_servico` | `valor_cobrado` | Valor mensal cobrado pelo serviço | `NUMERIC(10,2)` | `NOT NULL` | `CHECK (valor_cobrado > 0)` |
| `contrato_servico` | `ativo` | Indica se o serviço segue ativo no contrato | `BOOLEAN` | `NOT NULL` | `DEFAULT TRUE` |
| `fatura` | `id_fatura` | Identificador único da fatura | `SERIAL` | `NOT NULL` | `PRIMARY KEY` |
| `fatura` | `id_contrato` | Contrato cobrado pela fatura | `INTEGER` | `NOT NULL` | `FK -> contrato(id_contrato)` (`RESTRICT`), `UNIQUE (id_contrato, competencia)` |
| `fatura` | `competencia` | Mês/ano de referência (`AAAA-MM`) | `CHAR(7)` | `NOT NULL` | `CHECK (competencia ~ '^[0-9]{4}-(0[1-9]|1[0-2])$')`, `UNIQUE (id_contrato, competencia)` |
| `fatura` | `data_emissao` | Data de emissão da cobrança | `DATE` | `NOT NULL` | `DEFAULT CURRENT_DATE` |
| `fatura` | `data_vencimento` | Data limite para pagamento sem atraso | `DATE` | `NOT NULL` | `CHECK (data_vencimento >= data_emissao)` |
| `fatura` | `valor_total` | Valor total da fatura | `NUMERIC(10,2)` | `NOT NULL` | `CHECK (valor_total > 0)` |
| `fatura` | `status` | Situação financeira da fatura | `VARCHAR(15)` | `NOT NULL` | `DEFAULT 'ABERTA'`, `CHECK (status IN ('ABERTA', 'PAGA', 'ATRASADA', 'CANCELADA'))` |
| `pagamento` | `id_pagamento` | Identificador único do pagamento | `SERIAL` | `NOT NULL` | `PRIMARY KEY` |
| `pagamento` | `id_fatura` | Fatura quitada ou amortizada | `INTEGER` | `NOT NULL` | `FK -> fatura(id_fatura)` (`RESTRICT`) |
| `pagamento` | `data_pagamento` | Data e hora da confirmação do pagamento | `TIMESTAMP` | `NOT NULL` | `DEFAULT CURRENT_TIMESTAMP` |
| `pagamento` | `valor_pago` | Valor efetivamente pago | `NUMERIC(10,2)` | `NOT NULL` | `CHECK (valor_pago > 0)` |
| `pagamento` | `forma_pagamento` | Meio de pagamento utilizado | `VARCHAR(15)` | `NOT NULL` | `CHECK (forma_pagamento IN ('PIX', 'BOLETO', 'CARTAO', 'DINHEIRO'))` |
| `pagamento` | `codigo_transacao` | Comprovante ou identificador único | `VARCHAR(60)` | `NOT NULL` | `UNIQUE` |
| `equipamento` | `id_equipamento` | Identificador único do equipamento | `SERIAL` | `NOT NULL` | `PRIMARY KEY` |
| `equipamento` | `id_contrato` | Contrato em que está instalado (se houver) | `INTEGER` | `NULL` | `FK -> contrato(id_contrato)` (`SET NULL`) |
| `equipamento` | `numero_serie` | Número de série do fabricante | `VARCHAR(50)` | `NOT NULL` | `UNIQUE` |
| `equipamento` | `mac_address` | Endereço físico MAC (`AA:BB:CC:DD:EE:FF`) | `CHAR(17)` | `NOT NULL` | `UNIQUE` |
| `equipamento` | `fabricante` | Marca fabricante do equipamento | `VARCHAR(60)` | `NOT NULL` | — |
| `equipamento` | `modelo` | Modelo comercial *(ampliado via `ALTER TABLE`)* | `VARCHAR(100)` | `NOT NULL` | — |
| `equipamento` | `tipo` | Categoria do hardware | `VARCHAR(15)` | `NOT NULL` | `CHECK (tipo IN ('ONU', 'ROTEADOR', 'ANTENA', 'SWITCH'))` |
| `equipamento` | `data_aquisicao` | Data de compra pelo provedor | `DATE` | `NOT NULL` | — |
| `equipamento` | `status` | Situação patrimonial do equipamento | `VARCHAR(15)` | `NOT NULL` | `DEFAULT 'ESTOQUE'`, `CHECK (status IN ('ESTOQUE', 'INSTALADO', 'MANUTENCAO', 'DESCARTADO'))` |
| `tecnico` | `id_tecnico` | Identificador único do técnico | `SERIAL` | `NOT NULL` | `PRIMARY KEY` |
| `tecnico` | `nome` | Nome completo do técnico | `VARCHAR(120)` | `NOT NULL` | — |
| `tecnico` | `cpf` | CPF formatado do técnico | `CHAR(14)` | `NOT NULL` | `UNIQUE` |
| `tecnico` | `email` | E-mail corporativo do técnico | `VARCHAR(120)` | `NOT NULL` | `UNIQUE` |
| `tecnico` | `telefone` | Telefone de contato em campo | `VARCHAR(20)` | `NOT NULL` | — |
| `tecnico` | `especialidade` | Área principal de atuação técnica | `VARCHAR(15)` | `NOT NULL` | `CHECK (especialidade IN ('FIBRA', 'RADIO', 'REDES', 'SUPORTE_N2'))` |
| `tecnico` | `ativo` | Indica se o técnico está ativo na escala | `BOOLEAN` | `NOT NULL` | `DEFAULT TRUE` |
| `chamado_suporte` | `id_chamado` | Identificador único do chamado | `SERIAL` | `NOT NULL` | `PRIMARY KEY` |
| `chamado_suporte` | `id_contrato` | Contrato atendido pelo chamado | `INTEGER` | `NOT NULL` | `FK -> contrato(id_contrato)` (`CASCADE`) |
| `chamado_suporte` | `id_tecnico` | Técnico designado (opcional na abertura) | `INTEGER` | `NULL` | `FK -> tecnico(id_tecnico)` (`SET NULL`) |
| `chamado_suporte` | `protocolo` | Número de protocolo de atendimento | `VARCHAR(25)` | `NOT NULL` | `UNIQUE` |
| `chamado_suporte` | `categoria` | Tipo de ocorrência reportada | `VARCHAR(25)` | `NOT NULL` | `CHECK (categoria IN ('SEM_CONEXAO', 'LENTIDAO', 'INSTALACAO', 'TROCA_EQUIPAMENTO', 'FINANCEIRO'))` |
| `chamado_suporte` | `prioridade` | Nível de urgência do atendimento | `VARCHAR(10)` | `NOT NULL` | `DEFAULT 'MEDIA'`, `CHECK (prioridade IN ('BAIXA', 'MEDIA', 'ALTA', 'CRITICA'))` |
| `chamado_suporte` | `data_abertura` | Data e hora de abertura do chamado | `TIMESTAMP` | `NOT NULL` | `DEFAULT CURRENT_TIMESTAMP` |
| `chamado_suporte` | `data_fechamento` | Data e hora de encerramento | `TIMESTAMP` | `NULL` | `CHECK (data_fechamento IS NULL OR data_fechamento >= data_abertura)` |
| `chamado_suporte` | `status` | Estado atual do atendimento | `VARCHAR(20)` | `NOT NULL` | `DEFAULT 'ABERTO'`, `CHECK (status IN ('ABERTO', 'EM_ATENDIMENTO', 'RESOLVIDO', 'CANCELADO'))`, `CHECK (status <> 'RESOLVIDO' OR data_fechamento IS NOT NULL)` *(via `ALTER TABLE`)* |
| `chamado_suporte` | `descricao` | Relato detalhado do problema | `TEXT` | `NOT NULL` | — |

---

## 5. Revisão de Consistência (Requisitos × DER × Modelo Físico)

| Regra | Onde é garantida no Modelo Físico | Observação / Limitação |
| :--- | :--- | :--- |
| **RN01** | Restrições `UNIQUE` em `cliente`, `plano`, `servico_adicional`, `equipamento`, `tecnico`, `chamado_suporte` e `pagamento`. | Totalmente implementada no banco. |
| **RN02** | Restrições `CHECK (> 0)` e `CHECK (>= 0)` em `plano`, `servico_adicional`, `contrato`, `contrato_servico`, `fatura` e `pagamento`. | Totalmente implementada no banco. |
| **RN03** | Restrições `CHECK` temporais em `contrato`, `fatura` e `chamado_suporte`. | Totalmente implementada no banco. |
| **RN04** | `CHECK (dia_vencimento BETWEEN 1 AND 28)` em `contrato` e `UNIQUE (id_contrato, competencia)` em `fatura`. | Totalmente implementada no banco. |
| **RN05** | Restrições `CHECK (... IN (...))` em todas as colunas categóricas. | Totalmente implementada no banco. |
| **RN06** | Colunas FK `NOT NULL` com `FOREIGN KEY` em `endereco`, `contrato`, `contrato_servico`, `fatura`, `pagamento` e `chamado_suporte`. | Totalmente implementada no banco. |
| **RN07** | Políticas `ON DELETE RESTRICT` nas FKs correspondentes. | Totalmente implementada no banco. |
| **RN08** | Políticas `ON DELETE SET NULL` (`equipamento`, `chamado_suporte.id_tecnico`) e `ON DELETE CASCADE` (`contrato_servico`, `chamado_suporte.id_contrato`). | Totalmente implementada no banco. |
| **RN09** | FKs anuláveis (`equipamento.id_contrato`, `chamado_suporte.id_tecnico`) e cardinalidade `0:N` em `pagamento`. | Totalmente implementada no banco. |
| **RN10** | **Não implementada em `CHECK` simples.** | Regras que comparam linhas de tabelas diferentes (ex.: verificar se `contrato.id_endereco` pertence ao `contrato.id_cliente`, validar soma de pagamentos contra `fatura.valor_total`, ou suspender contrato após múltiplas faturas atrasadas) dependem de lógica de aplicação ou triggers em PL/pgSQL, respeitando a boa prática do PostgreSQL de não usar `CHECK` inter-tabelas. |
