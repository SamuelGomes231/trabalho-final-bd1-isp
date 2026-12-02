# Sistema de Gerenciamento de Provedor de Internet (ISP)

Projeto Final da disciplina **Banco de Dados I** — Bacharelado em Engenharia de Computação  
**Instituição:** Instituto Federal de Educação, Ciência e Tecnologia de São Paulo (IFSP) — Campus Birigui  
**Professor:** Murilo Varges da Silva

---

## Sobre o Projeto

Este repositório contém a modelagem conceitual, o projeto físico, os códigos SQL (DDL, DML, DQL e testes de integridade) e a documentação completa de um banco de dados relacional em **PostgreSQL** para o gerenciamento de um **Provedor de Internet (ISP)**, estruturado com **11 tabelas relacionadas**:

1. `cliente` — Cadastro de assinantes (Pessoa Física ou Jurídica).
2. `endereco` — Endereços de instalação vinculados aos clientes (`1:N`).
3. `plano` — Planos de internet ofertados (Fibra/Rádio, velocidades e valor mensal).
4. `servico_adicional` — Serviços opcionais contratáveis (IP Fixo, Wi-Fi Mesh, VoIP, etc.).
5. `contrato` — Vínculo formal entre cliente, endereço de instalação e plano.
6. `contrato_servico` — Tabela associativa (`N:N`) entre contratos e serviços adicionais.
7. `fatura` — Cobranças mensais emitidas para os contratos.
8. `pagamento` — Registros de pagamentos recebidos referentes às faturas (`1:N`).
9. `equipamento` — ONUs, roteadores, antenas e switches em comodato ou estoque.
10. `tecnico` — Equipe técnica de campo e suporte.
11. `chamado_suporte` — Ordens de serviço e atendimentos vinculados aos contratos e técnicos.

---

## Estrutura do Repositório

```text
.
├── docs/
│   ├── 01_etapa1_requisitos.md
│   ├── 02_etapa2_der.md
│   └── 03_etapa3_modelo_fisico.md
├── diagramas/
│   ├── README.md
│   ├── der_conceitual.brM3
│   ├── der_conceitual.png
│   ├── der_conceitual_referencia.svg
│   ├── modelo_fisico.png
│   └── modelo_fisico_referencia.svg
├── evidencias/
├── 01_estrutura.sql
├── 02_alteracoes.sql
├── 03_dados.sql
├── 04_consultas.sql
├── 05_manipulacao.sql
├── 06_testes_integridade.sql
├── 99_limpeza.sql
├── LEIA-ME.txt
└── relatorio.pdf
```

---

## Progresso das Etapas

- [x] **Etapa 1** — Definição do tema, requisitos textuais, regras de negócio (`RN01`–`RN10`) e perguntas orientadoras
- [x] **Etapa 2** — Elaboração do DER Conceitual (`diagramas/der_conceitual.brM3` e `der_conceitual.png`)
- [x] **Etapa 3** — Elaboração do Modelo Físico e Dicionário de Dados (11 tabelas documentadas + diagrama relacional de referência)
- [x] **Etapa 4** — Implementação no PostgreSQL (`01_estrutura.sql` a `06_testes_integridade.sql` e `99_limpeza.sql`)
- [x] **Etapa 5** — Relatório final (`relatorio.pdf`) e `LEIA-ME.txt`

---

## Uso de Ferramentas de Inteligência Artificial

Em conformidade com as diretrizes da disciplina, detalha-se o uso de ferramentas de Inteligência Artificial generativa neste projeto:

- **Revisão sobre decisões de projeto:** utilizada como ferramenta de revisão crítica sobre decisões de modelagem, normalização, regras de negócio (`RN01`–`RN10`), restrições `CHECK`/`UNIQUE` e políticas `ON DELETE` (`RESTRICT`, `CASCADE` e `SET NULL`).
- **Montagem dos códigos SQL:** utilizada no auxílio à montagem e estruturação dos códigos SQL (`01_estrutura.sql` a `06_testes_integridade.sql` e `99_limpeza.sql`), com execução, testes e validação realizados pelo aluno no PostgreSQL 19.0 (`psql`).
- **Diagramas (DER Conceitual e Modelo Físico):** elaborados com **autoria própria** do aluno a partir dos requisitos do domínio, utilizando a IA exclusivamente como **validador** para conferir a consistência de entidades, tabelas, chaves, cardinalidades `(mín, máx)` e conformidade com o esquema SQL.
- **Documentação e relatório:** apoio na revisão textual e formatação do relatório final (`relatorio.pdf`).
