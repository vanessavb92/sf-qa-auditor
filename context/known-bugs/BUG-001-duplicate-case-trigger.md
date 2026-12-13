# BUG-001 — Duplicidade de Case por retentativa simultânea de integração
- **Objeto / Componente afetado:** `Case` / REST Endpoint `/services/apexrest/v1/refunds`
- **Ambiente onde ocorreu:** Preprod (Exemplo Fictício)
- **Causa raiz:** Ausência de chave de idempotência (`ExternalId__c`) permitiu criação de dois casos para o mesmo pedido quando o gateway reenviou o payload em menos de 2s.
- **Regressão obrigatória:** Em qualquer endpoint que crie `Case`, validar envio duplicado com o mesmo identificador externo e confirmar criação única no banco.