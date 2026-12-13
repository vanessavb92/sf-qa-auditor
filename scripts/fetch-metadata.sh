#!/usr/bin/env bash
set -euo pipefail

# Extrator 100% read-only via Salesforce CLI (v2) e Tooling API
# Uso: ./scripts/fetch-metadata.sh <ORG_ALIAS> <OBJECT_API_NAME>

ORG_ALIAS="${1:-}"
OBJECT_NAME="${2:-}"
OUT_DIR="context/metadata"

if [[ -z "$ORG_ALIAS" || -z "$OBJECT_NAME" ]]; then
  echo "Uso: ./scripts/fetch-metadata.sh <ORG_ALIAS> <OBJECT_API_NAME>"
  exit 1
fi

# Trava de segurança contra Produção (permite preprod/qa/dev)
if [[ "$ORG_ALIAS" =~ (^|[-_])(prod|production)($|[-_]) ]]; then
  echo "BLOQUEADO: extração direta em Produção não é permitida."
  exit 1
fi

if ! command -v sf >/dev/null 2>&1; then
  echo "ERRO: Salesforce CLI (sf) não encontrado no PATH."
  exit 1
fi

mkdir -p "$OUT_DIR"

echo "[1/4] Extraindo schema (campos, RecordTypes e relacionamentos) de ${OBJECT_NAME}..."
sf sobject describe --sobject "$OBJECT_NAME" --target-org "$ORG_ALIAS" --json > "${OUT_DIR}/${OBJECT_NAME}.describe.json"

echo "[2/4] Extraindo Validation Rules ativas..."
sf data query --use-tooling-api --target-org "$ORG_ALIAS" \
  --query "SELECT ValidationName, Active, ErrorDisplayField, ErrorMessage FROM ValidationRule WHERE EntityDefinition.QualifiedApiName = '${OBJECT_NAME}' AND Active = true" \
  --json > "${OUT_DIR}/${OBJECT_NAME}.validations.json"

echo "[3/4] Extraindo Apex Triggers ativos..."
sf data query --use-tooling-api --target-org "$ORG_ALIAS" \
  --query "SELECT Name, Status, UsageBeforeInsert, UsageAfterInsert, UsageBeforeUpdate, UsageAfterUpdate FROM ApexTrigger WHERE TableEnumOrId = '${OBJECT_NAME}' AND Status = 'Active'" \
  --json > "${OUT_DIR}/${OBJECT_NAME}.triggers.json"

echo "[4/4] Extraindo Record-Triggered Flows ativos..."
sf data query --target-org "$ORG_ALIAS" \
  --query "SELECT ApiName, Label, ProcessType, TriggerType, TriggerOrder, IsActive FROM FlowDefinitionView WHERE IsActive = true AND TriggerObjectOrEvent.QualifiedApiName = '${OBJECT_NAME}'" \
  --json > "${OUT_DIR}/${OBJECT_NAME}.flows.json"

echo "Concluído (modo read-only). Arquivos salvos em ${OUT_DIR}/"