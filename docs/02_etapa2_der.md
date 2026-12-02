# Etapa 2 — Elaboração do DER Conceitual (brModelo)

**Disciplina:** Banco de Dados I — IFSP Campus Birigui  
**Tema:** Sistema de Gerenciamento de Provedor de Internet (ISP)  
**Notação adotada:** Peter Chen / Carlos Heuser (padrão **brModelo**)

---

## 1. Metodologia e Relação com o Modelo Físico

No Diagrama Entidade-Relacionamento (DER) conceitual:
- **Não se representam chaves estrangeiras (FKs)** como atributos dentro das entidades; os vínculos são expressos exclusivamente pelos **relacionamentos (losangos)** e suas **cardinalidades mínima e máxima `(min, max)`**.
- O modelo conceitual possui **10 entidades** e **10 relacionamentos**.
- O relacionamento `N:N` entre `CONTRATO` e `SERVICO_ADICIONAL` (`CONTRATA`) possui atributos próprios (`data_adesao`, `valor_cobrado`, `ativo`) e, na **Etapa 3 (Modelo Físico)**, será resolvido pela criação da **11ª tabela** (`contrato_servico`), mantendo total consistência com a Etapa 1.

---

## 2. Entidades e Atributos

### 2.1 `CLIENTE`
Representa os assinantes (Pessoa Física ou Jurídica) do provedor.
- `● id_cliente` *(Identificador)*
- `nome`
- `tipo_pessoa`
- `cpf_cnpj` *(único)*
- `email` *(único)*
- `telefone`
- `data_cadastro`
- `ativo`

### 2.2 `ENDERECO`
Representa os endereços de instalação vinculados aos clientes.
- `● id_endereco` *(Identificador)*
- `logradouro`
- `numero`
- `complemento` *(opcional)*
- `bairro`
- `cidade`
- `uf`
- `cep`

### 2.3 `PLANO`
Representa os planos de internet ofertados pelo provedor.
- `● id_plano` *(Identificador)*
- `nome` *(único)*
- `velocidade_download_mbps`
- `velocidade_upload_mbps`
- `tecnologia`
- `valor_mensal`
- `fidelidade_meses`
- `ativo`

### 2.4 `SERVICO_ADICIONAL`
Representa os serviços extras opcionais (IP Fixo, Wi-Fi Mesh, VoIP, etc.).
- `● id_servico` *(Identificador)*
- `nome` *(único)*
- `descricao`
- `valor_mensal`
- `ativo`

### 2.5 `CONTRATO`
Representa o vínculo formal de prestação de serviço entre cliente, endereço e plano.
- `● id_contrato` *(Identificador)*
- `data_inicio`
- `data_fim` *(opcional)*
- `dia_vencimento`
- `valor_contratado`
- `status`

### 2.6 `FATURA`
Representa as cobranças mensais emitidas para cada contrato.
- `● id_fatura` *(Identificador)*
- `competencia`
- `data_emissao`
- `data_vencimento`
- `valor_total`
- `status`

### 2.7 `PAGAMENTO`
Representa as transações financeiras recebidas referentes às faturas.
- `● id_pagamento` *(Identificador)*
- `data_pagamento`
- `valor_pago`
- `forma_pagamento`
- `codigo_transacao` *(único)*

### 2.8 `EQUIPAMENTO`
Representa os equipamentos de rede em estoque ou instalados em comodato.
- `● id_equipamento` *(Identificador)*
- `numero_serie` *(único)*
- `mac_address` *(único)*
- `fabricante`
- `modelo`
- `tipo`
- `data_aquisicao`
- `status`

### 2.9 `TECNICO`
Representa os profissionais da equipe técnica e de suporte.
- `● id_tecnico` *(Identificador)*
- `nome`
- `cpf` *(único)*
- `email` *(único)*
- `telefone`
- `especialidade`
- `ativo`

### 2.10 `CHAMADO_SUPORTE`
Representa as ordens de serviço e atendimentos técnicos vinculados aos contratos.
- `● id_chamado` *(Identificador)*
- `protocolo` *(único)*
- `categoria`
- `prioridade`
- `data_abertura`
- `data_fechamento` *(opcional)*
- `status`
- `descricao`

---

## 3. Relacionamentos e Cardinalidades (Notação brModelo / Carlos Heuser)

> **Convenção `(min, max)`:** No padrão brModelo (Carlos Heuser), a cardinalidade próxima à entidade **A** indica quantas instâncias de **A** se associam a **uma** instância de **B** (ou, lendo no sentido oposto a partir da entidade, quantas vezes ela participa). A tabela abaixo lista a leitura direta de cada relacionamento:

| Nº | Entidade A | Card. A | Relacionamento | Card. B | Entidade B | Atributos do Relacionamento / Observação |
| :-: | :--- | :-: | :--- | :-: | :--- | :--- |
| 1 | `CLIENTE` | `(1,1)` | **POSSUI** | `(1,N)` | `ENDERECO` | Todo endereço pertence a 1 cliente; todo cliente possui 1 ou mais endereços. |
| 2 | `CLIENTE` | `(1,1)` | **FIRMA** | `(0,N)` | `CONTRATO` | Todo contrato é firmado por 1 cliente; um cliente pode firmar 0 ou vários contratos. |
| 3 | `ENDERECO` | `(1,1)` | **INSTALA_EM** | `(0,N)` | `CONTRATO` | Todo contrato instala em 1 endereço; um endereço pode ter 0 ou vários contratos. |
| 4 | `PLANO` | `(1,1)` | **DEFINE** | `(0,N)` | `CONTRATO` | Todo contrato define-se por 1 plano; um plano pode estar em 0 ou vários contratos. |
| 5 | `CONTRATO` | `(0,N)` | **CONTRATA** | `(0,N)` | `SERVICO_ADICIONAL` | Relacionamento `N:N` com atributos: `data_adesao`, `valor_cobrado`, `ativo`. |
| 6 | `CONTRATO` | `(1,1)` | **GERA** | `(0,N)` | `FATURA` | Toda fatura pertence a 1 contrato; um contrato gera 0 ou várias faturas. |
| 7 | `FATURA` | `(1,1)` | **RECEBE** | `(0,N)` | `PAGAMENTO` | Todo pagamento refere-se a 1 fatura; uma fatura recebe 0 ou vários pagamentos. |
| 8 | `CONTRATO` | `(0,1)` | **ALOCA** | `(0,N)` | `EQUIPAMENTO` | Um equipamento pode estar alocado a 0 ou 1 contrato (opcional quando em estoque). |
| 9 | `CONTRATO` | `(1,1)` | **ORIGINA** | `(0,N)` | `CHAMADO_SUPORTE` | Todo chamado origina-se de 1 contrato; um contrato origina 0 ou vários chamados. |
| 10 | `TECNICO` | `(0,1)` | **ATENDE** | `(0,N)` | `CHAMADO_SUPORTE` | Um chamado é atendido por 0 ou 1 técnico (opcional enquanto aguarda fila). |

---

## 4. Legenda da Notação

- **Retângulo:** Entidade forte do domínio.
- **Losango:** Relacionamento entre entidades.
- **`●` (círculo preenchido) / sublinhado:** Atributo identificador (chave primária conceitual).
- **`○` (círculo vazio):** Atributo descritivo comum.
- **`(opc)`:** Atributo opcional (pode assumir valor nulo).
- **`(único)`:** Atributo com restrição de unicidade no domínio.
- **`(min, max)`:** Cardinalidade mínima e máxima (`0` = participação opcional, `1` = obrigatória/única, `N` = múltiplos).

---

## 5. Guia Rápido para Montagem e Exportação no brModelo

Para gerar os arquivos oficiais do brModelo na pasta `diagramas/`:

1. Abra o **brModelo** (versão 3.x Desktop ou brModelo Web) e crie um novo **Modelo Conceitual**.
2. Insira as **10 entidades** listadas na Seção 2, adicionando os atributos em cada uma e marcando o atributo `id_*` como **Identificador**.
3. Crie os **10 relacionamentos** listados na Seção 3 com as respectivas cardinalidades `(min, max)`.
4. No relacionamento **`CONTRATA`** (entre `CONTRATO` e `SERVICO_ADICIONAL`), adicione os **3 atributos do relacionamento**: `data_adesao`, `valor_cobrado` e `ativo`.
5. Utilize o diagrama de referência visual em [der_conceitual_referencia.svg](../diagramas/der_conceitual_referencia.svg) para conferir layout, ligações e cardinalidades.
6. Salve o projeto editável e exporte a imagem/PDF na pasta `diagramas/` com os nomes:
   - `diagramas/der_conceitual.brM3` *(arquivo-fonte editável do brModelo)*
   - `diagramas/der_conceitual.png` *(ou `.pdf`, para inclusão no `relatorio.pdf`)*
