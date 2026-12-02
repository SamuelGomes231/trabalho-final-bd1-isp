# Etapa 1 — Definição do Tema e Requisitos Textuais

**Instituição:** Instituto Federal de Educação, Ciência e Tecnologia de São Paulo (IFSP) — Campus Birigui  
**Curso:** Bacharelado em Engenharia de Computação  
**Disciplina:** Banco de Dados I  
**Professor:** Murilo Varges da Silva  
**Tema:** Sistema de Gerenciamento de Provedor de Internet (ISP)

---

## 1. Apresentação do Tema, Problema, Usuários e Limites

- **Tema:** Sistema de Gerenciamento de Provedor de Internet (ISP).
- **Problema atendido:** Provedores regionais de internet lidam diariamente com cadastros de assinantes, múltiplos pontos de instalação, contratos com planos e serviços opcionais, emissão de faturas, conciliação de pagamentos, controle patrimonial de equipamentos em comodato e abertura de chamados técnicos. Sem uma base relacional bem estruturada, ocorrem inconsistências como cobranças duplicadas para a mesma competência, perda de histórico de equipamentos e dificuldade para acompanhar a inadimplência e a fila de suporte. O banco proposto centraliza essas operações garantindo integridade referencial e rastreabilidade.
- **Usuários envolvidos:**
  - **Atendentes comerciais:** realizam o cadastro de clientes, endereços, contratos e adesão a serviços adicionais.
  - **Setor financeiro:** acompanha a emissão e o vencimento de faturas e registra os pagamentos recebidos.
  - **Equipe de infraestrutura/estoque:** controla os equipamentos (ONUs, roteadores, antenas, switches) em estoque, instalados ou em manutenção.
  - **Equipe de suporte e técnicos de campo:** registra, atribui e resolve chamados de suporte técnico vinculados aos contratos.
- **Limites do banco:** O escopo cobre a gestão cadastral, contratual, financeira, patrimonial e de suporte técnico. Não fazem parte do escopo a autenticação PPPoE/RADIUS em tempo real, o monitoramento ativo de tráfego de rede, a emissão fiscal (NFCom) ou a integração direta com APIs bancárias. Todos os registros utilizados são exclusivamente fictícios.

---

## 2. Visão Geral das 11 Entidades do Domínio

| Nº | Tabela | Finalidade |
| :-: | :--- | :--- |
| 1 | `cliente` | Armazena os assinantes (Pessoa Física ou Jurídica) do provedor. |
| 2 | `endereco` | Armazena os endereços de instalação pertencentes aos clientes. |
| 3 | `plano` | Catálogo de planos de internet ofertados pelo provedor. |
| 4 | `servico_adicional` | Catálogo de serviços extras contratáveis (ex.: IP Fixo, Wi-Fi Mesh, VoIP). |
| 5 | `contrato` | Formaliza a contratação de um plano por um cliente em um endereço específico. |
| 6 | `contrato_servico` | Tabela associativa (`N:N`) entre contratos e serviços adicionais contratados. |
| 7 | `fatura` | Registra as cobranças mensais (competências) geradas para cada contrato. |
| 8 | `pagamento` | Registra as transações de pagamento recebidas para uma fatura. |
| 9 | `equipamento` | Controla os equipamentos de rede em estoque ou instalados em comodato. |
| 10 | `tecnico` | Cadastro dos técnicos responsáveis pelo atendimento de ordens de serviço. |
| 11 | `chamado_suporte` | Registra os chamados técnicos abertos para os contratos dos clientes. |

---

## 3. Requisitos Textuais do Domínio

O provedor cadastra cada **cliente** informando nome ou razão social, tipo de pessoa (`PF` ou `PJ`), CPF ou CNPJ único, e-mail único, telefone, data de cadastro e status de atividade (`ATIVO` ou `INATIVO`). Um cliente pode possuir um ou mais **endereços** de instalação (logradouro, número, complemento opcional, bairro, cidade, UF e CEP), enquanto cada endereço pertence a exatamente um cliente (`1:N`).

O provedor disponibiliza **planos** de internet identificados por nome único, contendo velocidade de download e upload em Mbps, tecnologia (`FIBRA` ou `RADIO`), valor mensal, prazo de fidelidade em meses e indicador de plano ativo. Além dos planos, podem ser ofertados **serviços adicionais** opcionais (como IP Fixo, Wi-Fi Mesh ou Suporte Prioritário) com nome único, descrição, valor mensal e indicador de atividade.

Um cliente pode firmar zero ou vários **contratos**, e cada contrato vincula obrigatoriamente um único cliente, um único endereço de instalação e um único plano, registrando data de início, data de término opcional, dia de vencimento (entre 1 e 28), valor mensal contratado e status (`ATIVO`, `SUSPENSO` ou `CANCELADO`). Um contrato pode incluir zero ou vários serviços adicionais, e cada serviço adicional pode compor vários contratos (`N:N`), sendo registrados na associação a data de adesão, o valor cobrado no contrato e a situação de atividade do serviço naquele contrato.

Para cada contrato são emitidas **faturas** mensais contendo competência (mês/ano), data de emissão, data de vencimento, valor cobrado e status (`ABERTA`, `PAGA`, `ATRASADA` ou `CANCELADA`). Uma fatura pode receber zero ou vários registros de **pagamento** (permitindo quitação integral ou pagamentos parciais/tentativas conciliadas), cada qual registrando data e hora do pagamento, valor pago, forma de pagamento (`PIX`, `BOLETO`, `CARTAO` ou `DINHEIRO`) e código de transação único.

O controle patrimonial mantém **equipamentos** (tipo `ONU`, `ROTEADOR`, `ANTENA` ou `SWITCH`), marca, modelo, número de série único, endereço MAC único, data de aquisição e status (`ESTOQUE`, `INSTALADO`, `MANUTENCAO` ou `DESCARTADO`). Um contrato pode ter zero ou vários equipamentos vinculados em comodato, e um equipamento pode estar sem vínculo contratual quando permanecer em estoque, manutenção ou descartado.

Por fim, o provedor cadastra seus **técnicos** com nome, CPF único, e-mail único, telefone, especialidade (`FIBRA`, `RADIO`, `REDES` ou `SUPORTE_N2`) e indicador de atividade. Os clientes podem originar **chamados de suporte** vinculados a exatamente um contrato, contendo protocolo único, categoria (`SEM_CONEXAO`, `LENTIDAO`, `INSTALACAO`, `TROCA_EQUIPAMENTO` ou `FINANCEIRO`), prioridade (`BAIXA`, `MEDIA`, `ALTA` ou `CRITICA`), data/hora de abertura, data/hora de fechamento opcional, descrição do problema e status (`ABERTO`, `EM_ATENDIMENTO`, `RESOLVIDO` ou `CANCELADO`). Um técnico pode atender zero ou vários chamados, e um chamado pode permanecer temporariamente sem técnico atribuído enquanto aguarda distribuição na fila.

---

## 4. Regras de Negócio (`RN01` a `RN10`)

- **RN01 — Unicidade de identificadores naturais:** Não podem existir dois clientes com o mesmo CPF/CNPJ ou e-mail; dois planos ou serviços adicionais com o mesmo nome; dois equipamentos com o mesmo número de série ou endereço MAC; dois técnicos com o mesmo CPF ou e-mail; dois chamados com o mesmo protocolo; nem dois pagamentos com o mesmo código de transação.
- **RN02 — Valores monetários e técnicos positivos:** Velocidades de download e upload dos planos devem ser maiores que zero (`> 0`); o prazo de fidelidade deve ser maior ou igual a zero (`>= 0`); valores de planos, serviços adicionais, contratos, faturas e pagamentos devem ser estritamente positivos (`> 0`).
- **RN03 — Consistência temporal:** Quando informada, a data de término do contrato deve ser maior ou igual à data de início; a data de vencimento da fatura deve ser maior ou igual à data de emissão; e, quando preenchida, a data de fechamento de um chamado deve ser maior ou igual à data de abertura.
- **RN04 — Dia de vencimento e competência única:** O dia de vencimento de todo contrato deve estar compreendido entre `1` e `28`. Para um mesmo contrato, não pode haver mais de uma fatura emitida para a mesma competência (mês/ano).
- **RN05 — Domínios permitidos:** Os campos categóricos (`tipo_pessoa`, `tecnologia`, `status`, `tipo` de equipamento, `forma_pagamento`, `especialidade`, `categoria` e `prioridade`) devem aceitar exclusivamente os valores pré-definidos pelo domínio do provedor.
- **RN06 — Vínculos obrigatórios:** Todo endereço deve pertencer a um cliente; todo contrato deve referenciar um cliente, um endereço e um plano válidos; toda fatura deve pertencer a um contrato; todo pagamento deve pertencer a uma fatura; e todo chamado de suporte deve estar vinculado a um contrato.
- **RN07 — Proteção contra exclusão de cadastros base e histórico financeiro:** Não é permitido excluir clientes com endereços ou contratos vinculados, endereços em uso por contratos, planos ou serviços adicionais com contratos associados, contratos que possuam faturas, nem faturas que já possuam pagamentos registrados (`ON DELETE RESTRICT`).
- **RN08 — Tratamento de dependências em exclusões permitidas:** Ao excluir um contrato que ainda não possua faturas (por exemplo, em cancelamento imediato/teste), suas associações em `contrato_servico` e seus `chamado_suporte` são removidos em cascata (`ON DELETE CASCADE`), enquanto eventuais equipamentos vinculados são desassociados automaticamente (`ON DELETE SET NULL`), retornando ao controle sem vínculo contratual. De forma análoga, a remoção de um técnico desvincula seus chamados (`ON DELETE SET NULL`) sem apagar o histórico de atendimento.
- **RN09 — Relacionamentos opcionais:** Um equipamento pode existir sem vínculo com contrato (`id_contrato NULL`) quando estiver em estoque, manutenção ou descartado; um chamado pode existir sem técnico atribuído (`id_tecnico NULL`) enquanto aguarda atendimento; e uma fatura pode existir sem registros na tabela `pagamento` enquanto estiver aberta, atrasada ou cancelada.
- **RN10 — Regras fora do escopo de `CHECK` simples:** Restrições que dependem de comparação entre tabelas distintas — como garantir que o endereço associado a um contrato pertence ao mesmo cliente do contrato, validar que a soma dos pagamentos não ultrapassa o valor da fatura, ou suspender automaticamente um contrato após múltiplas faturas atrasadas — pertencem à camada de aplicação ou a triggers futuras, não sendo implementadas via `CHECK` por linha.

---

## 5. Perguntas que o Banco Deverá Responder

1. **Base ativa por região:** Quais clientes ativos de uma determinada cidade possuem contratos ativos, quais planos contrataram e quais são os respectivos valores mensais?
2. **Inadimplência e cobranças em aberto:** Quais faturas estão com status `ABERTA` ou `ATRASADA`, exibindo o nome do cliente, o número do contrato, a competência, o vencimento e o valor pendente?
3. **Itens sem vínculo ou movimentação (`LEFT JOIN`):** Quais planos cadastrados ainda não possuem nenhum contrato vinculado (ou quais faturas em aberto ainda não possuem nenhum pagamento registrado)?
4. **Desempenho financeiro por plano e forma de pagamento:** Qual é a quantidade de faturas, o valor total faturado e o valor médio recebido agrupados por plano de internet e por forma de pagamento?
5. **Concentração de atrasos (`HAVING`):** Quais clientes acumulam mais de uma fatura atrasada (ou um montante em atraso superior a um determinado valor de corte)?
6. **Análise comparativa e operacional:** Quais contratos possuem valor mensal acima da média dos contratos ativos do provedor, ou quais técnicos concentram a maior quantidade de chamados abertos/de alta prioridade?
