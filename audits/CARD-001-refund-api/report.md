# Relatório de Auditoria — CARD-001 (Exemplo de Portfólio)

## 1. Veredito do Gatekeeper
- **Status:** APROVADO COM RESSALVAS
- **Riscos de Arquitetura Detectados:**
  - `Case` / Idempotência (`BUG-001`): o card não especifica regra de bloqueio para retentativas com o mesmo `orderNumber`, mantendo risco de duplicidade.
  - `Case` / Segurança: necessário validar isolamento para impedir abertura de reembolso de um `orderNumber` pertencente a outra `Account`.
  - `Case` / Schema: `[DADO AUSENTE]` para o *API Name* exato dos campos customizados de valor e número do pedido (aguardando extração via `fetch-metadata.sh`).
- **Perguntas Bloqueantes (para refino antes do deploy):**
  1. Duas chamadas seguidas com o mesmo `orderNumber` devem retornar HTTP `409` ou o `CaseNumber` já existente (idempotência)?
  2. Qual o comportamento esperado se `amount` exceder o valor total do pedido?

## 2. Estratégia por Camada
- **API / SOQL / Logs:** validação de contrato HTTP (201/400/403), permissões do perfil `API_Integration_User`, idempotência, carga em lote e integridade dos campos via SOQL.
- **UI:** apenas checagem pontual de visualização do `Case` criado na página de detalhe Lightning pelo perfil de Atendimento (não exige automação E2E completa).

## 3. Plano de Testes

- **CT01 - Criação de Case de reembolso com payload válido e perfil de integração**
  - **Camada:** API/SOQL
  - **Pré-condição:** Usuário autenticado com perfil `API_Integration_User` (sem perfil Admin) e `Account` sintética ativa.
  - **Ação / Entrada:** `POST /services/apexrest/v1/refunds` com `accountId` válido, `orderNumber` único, `reason` preenchido e `amount: 150.00`.
  - **Validação Técnica (SOQL/Log):** `SELECT Id, CaseNumber, AccountId, Status, Origin, RecordType.DeveloperName FROM Case WHERE CaseNumber = '<RETORNO_API>'`
  - **Resultado esperado:** HTTP `201` com `CaseNumber`; exatamente 1 registro criado com `Status = 'New'`, `Origin = 'Web'` e `RecordType.DeveloperName = 'Refund_Request'`.
  - **Resultado obtido:** [A preencher na execução]

- **CT02 - Rejeição de valor inválido com erro de negócio tratado (sem HTTP 500)**
  - **Camada:** API/SOQL
  - **Pré-condição:** Usuário autenticado com perfil `API_Integration_User`.
  - **Ação / Entrada:** Enviar `POST` com `amount: 0` e repetir com `amount: -50`.
  - **Validação Técnica (SOQL/Log):** `SELECT COUNT() FROM Case WHERE AccountId = '<ACCOUNT_ID>' AND CreatedDate = TODAY`
  - **Resultado esperado:** HTTP `400` com corpo de erro tratado; zero registros criados na tabela `Case`.
  - **Resultado obtido:** [A preencher na execução]

- **CT03 - Bloqueio de vínculo cruzado entre contas distintas (Segurança)**
  - **Camada:** API/SOQL
  - **Pré-condição:** Duas contas sintéticas distintas (`Account_A` e `Account_B`), com `orderNumber` pertencente apenas à `Account_A`.
  - **Ação / Entrada:** Enviar `POST` combinando `accountId` da `Account_B` com `orderNumber` da `Account_A`.
  - **Validação Técnica (SOQL/Log):** `SELECT Id FROM Case WHERE AccountId = '<ACCOUNT_B>' AND CreatedDate = TODAY`
  - **Resultado esperado:** Requisição rejeitada (`400`/`403`) sem exposição de dados da `Account_A` e nenhum `Case` criado na `Account_B`.
  - **Resultado obtido:** [A preencher na execução]

- **CT04 - Regressão BUG-001: retentativa simultânea não deve duplicar Case**
  - **Camada:** Integração
  - **Pré-condição:** Payload válido com mesmo `orderNumber`.
  - **Ação / Entrada:** Disparar 2 requisições paralelas com o mesmo `orderNumber` em intervalo inferior a 1 segundo.
  - **Validação Técnica (SOQL/Log):** `SELECT Id, CaseNumber, CreatedDate FROM Case WHERE AccountId = '<ACCOUNT_ID>' ORDER BY CreatedDate DESC LIMIT 5`
  - **Resultado esperado:** Apenas 1 `Case` persistido no banco; segunda chamada tratada conforme política de idempotência definida (sem erro 500 nem duplicidade).
  - **Resultado obtido:** [A preencher na execução]
  