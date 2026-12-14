param(
    [Parameter(Mandatory = $true)]
    [string]$OrgAlias,

    [Parameter(Mandatory = $true)]
    [string]$ObjectName
)

$OutDir = "context/metadata"

# Trava de segurança contra Produção (permite preprod/qa/dev)
if ($OrgAlias -match "(?i)(^|[-_])(prod|production)($|[-_])") {
    Write-Error "BLOQUEADO: extração direta em Produção não é permitida."
    exit 1
}

if (-not (Get-Command sf -ErrorAction SilentlyContinue)) {
    Write-Error "ERRO: Salesforce CLI (sf) não encontrado no PATH."
    exit 1
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

Write-Host "[1/4] Extraindo schema (campos, RecordTypes e relacionamentos) de $ObjectName..."
sf sobject describe --sobject $ObjectName --target-org $OrgAlias --json | Out-File -FilePath "$OutDir/$ObjectName.describe.json" -Encoding utf8

Write-Host "[2/4] Extraindo Validation Rules ativas..."
sf data query --use-tooling-api --target-org $OrgAlias `
    --query "SELECT ValidationName, Active, ErrorDisplayField, ErrorMessage FROM ValidationRule WHERE EntityDefinition.QualifiedApiName = '$ObjectName' AND Active = true" `
    --json | Out-File -FilePath "$OutDir/$ObjectName.validations.json" -Encoding utf8

Write-Host "[3/4] Extraindo Apex Triggers ativos..."
sf data query --use-tooling-api --target-org $OrgAlias `
    --query "SELECT Name, Status, UsageBeforeInsert, UsageAfterInsert, UsageBeforeUpdate, UsageAfterUpdate FROM ApexTrigger WHERE TableEnumOrId = '$ObjectName' AND Status = 'Active'" `
    --json | Out-File -FilePath "$OutDir/$ObjectName.triggers.json" -Encoding utf8

Write-Host "[4/4] Extraindo Record-Triggered Flows ativos..."
sf data query --target-org $OrgAlias `
    --query "SELECT ApiName, Label, ProcessType, TriggerType, TriggerOrder, IsActive FROM FlowDefinitionView WHERE IsActive = true AND TriggerObjectOrEvent.QualifiedApiName = '$ObjectName'" `
    --json | Out-File -FilePath "$OutDir/$ObjectName.flows.json" -Encoding utf8

Write-Host "Concluído (modo read-only). Arquivos salvos em $OutDir/"