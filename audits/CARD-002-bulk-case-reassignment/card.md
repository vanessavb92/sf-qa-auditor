# CARD-002 — Reatribuição Automática em Massa de Casos (Exemplo Fictício)

## Objetivo
Sempre que um agente de suporte entrar de férias ou for desativado, o sistema deve reatribuir automaticamente todos os casos em aberto dele para a fila de atendimento geral.

## Critérios de Aceite
- Identificar os casos abertos do usuário e trocar o proprietário para a fila geral.
- Enviar um e-mail avisando o cliente que o atendimento foi transferido.
- A atualização deve acontecer de forma rápida e sem travar a tela.

## Observações
- Aplicar para o objeto `Case`.