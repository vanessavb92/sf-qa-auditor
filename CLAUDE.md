# Regras do Workspace — SF QA Auditor
Antes de auditar qualquer card em `audits/`, leia obrigatoriamente:
1. `instructions/qa-auditor-prompt.md` (contrato cognitivo e formato de saída).
2. Todos os schemas relevantes em `context/metadata/`.
3. Todos os arquivos de regressão em `context/known-bugs/`.

Nunca execute comandos de escrita (DML) ou apontados para Produção.
Grave o resultado da auditoria no arquivo `report.md` dentro da pasta do respectivo card.
