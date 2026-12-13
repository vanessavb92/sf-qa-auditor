# Relatório de Auditoria — CARD-002 (Exemplo de Portfólio — Gatekeeper Bloqueado)

## 1. Veredito do Gatekeeper
- **Status:** BLOQUEADO
- **Riscos de Arquitetura Detectados:**
  - `User` + `Case` / **Mixed DML Operation:** desativar um `User` (*Setup Object*) e atualizar registros de `Case` (*Non-Setup Object*) na mesma transação síncrona dispara erro fatal `MIXED_DML_OPERATION`. Exige processamento assíncrono (`Queueable` ou `Batch Apex`).
  - `Case` / **Governor Limits (Bulk):** reatribuir "todos os casos em aberto" sem estratégia em lote pode estourar limites de DML, CPU Time ou acionar Triggers/Flows em cascata na troca de `OwnerId`.
  - `Case` / **Limite de E-mails e Privacidade:** disparo irrestrito de e-mail para cada caso transferido pode atingir o limite diário de `SingleEmailMessage` da org ou notificar contatos sem e-mail/com *opt-out*.
  - `Case` / **Segurança e Isolamento:** mover todos os casos sem filtrar `RecordType` ou regras de compartilhamento pode expor casos sigilosos (ex.: jurídico/fraude) para a fila geral.
  - **Schema (`[DADO AUSENTE]`):** não foram informados o `DeveloperName` da fila de destino, os valores exatos de `Status` considerados "em aberto", o campo técnico que indica "férias" no `User` nem o perfil/permissão que executará o processo.
- **Perguntas Bloqueantes:**
  1. Quais são os API Names exatos de `Status` considerados "em aberto" e qual o `DeveloperName` da fila geral de destino?
  2. Qual campo ou evento no objeto `User` representa "entrar de férias" (`[DADO AUSENTE]`)?
  3. A reatribuição será executada de forma assíncrona (`Batch`/`Queueable`) para evitar `MIXED_DML_OPERATION`? Onde falhas parciais serão registradas (`AsyncApexJob` ou objeto de log)?
  4. Quais `RecordTypes` ou filas devem ser **excluídos** da transferência por restrição de sigilo/acesso?
  5. Qual o tratamento esperado quando o cliente não possuir e-mail cadastrado, possuir múltiplos casos abertos ou exceder o limite de envios?

## 2. Estratégia por Camada
- **API / SOQL / Logs:** execução suspensa até resolução das pendências. Quando destravado, validar carga em lote (*bulk*), status de `AsyncApexJob`, integridade de `OwnerId` via SOQL e ausência de `MIXED_DML_OPERATION`.
- **UI:** validar apenas que a ação de desativação/férias do agente conclui sem travamento de tela (confirmando desacoplamento assíncrono).

## 3. Plano de Testes (somente se não estiver BLOQUEADO)
> **Plano não gerado (Regra de Bloqueio — Shift-Left).** O card omite critérios mensuráveis, nomes técnicos de metadados, perfil de execução e tratamento de erro/assincronismo. Reenviar para auditoria após resposta das perguntas bloqueantes.
