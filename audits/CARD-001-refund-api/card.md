# CARD-001 — Abertura de Caso de Reembolso via API REST (Exemplo Fictício)

## Objetivo
Permitir que o portal de e-commerce abra automaticamente um registro de `Case` do tipo Reembolso no Salesforce via endpoint REST `/services/apexrest/v1/refunds`.

## Critérios de Aceite
- Receber `accountId`, `orderNumber`, `reason` e `amount`.
- Criar um `Case` vinculado à `Account` informada com `Status = 'New'` e `Origin = 'Web'`.
- Retornar HTTP `201` com o `CaseNumber` gerado.
- Caso `amount <= 0`, retornar HTTP `400` com mensagem de erro estruturada.

## Objetos / Integrações Envolvidos
- Objeto Salesforce: `Case`, `Account`
- Perfil da Integração: `API_Integration_User`
- RecordType: `Refund_Request`