# SF QA Auditor

Arquitetura de **Núcleo de Auditoria Read-Only (Gatekeeper)** baseada em IA para Engenharia de Qualidade em **Salesforce**.

Em vez de gerar testes frágeis focados apenas em cliques de UI como *System Admin*, o auditor cruza requisitos de histórias técnicas com **metadados reais da org** (*Schema Grounding*) para detectar riscos arquiteturais antes da execução (*Shift-Left*) e validar a fonte da verdade no banco (**SOQL** e logs).

## Arquitetura (Privilégio Mínimo)

```text
[Card / Critérios de Aceite] --+
[Metadados Reais via sf CLI] --+--> [Núcleo Auditor (System Prompt v1.0)] --> [Veredito + Plano Cirúrgico]
[Memória de Bugs (Regressão)] -+        (Read-Only | Zero PII | Anti-Alucinação)
```

## Os 5 Eixos Obrigatórios de Auditoria
1. **Ordem de Execução e Efeito Colateral:** mapeamento de *Triggers*, *Record-Triggered Flows* e *Validation Rules* no mesmo objeto.
2. **Segurança e Isolamento:** validação obrigatória de *Profile*, *Permission Set*, FLS, *RecordType* e bloqueio de vínculo cruzado entre clientes.
3. **Limites e Assincronismo:** carga em lote (*bulk*), *Governor Limits* (SOQL 101, DML 151, CPU) e monitoramento de `AsyncApexJob`.
4. **Contratos de Erro Reais:** validação de erros de negócio tratados (ex.: HTTP 400 estruturado), barrando HTTP 500 silenciosos.
5. **Pirâmide de Testes:** separação explícita entre o que deve ser validado via API/SOQL e o que realmente exige UI (LWC).

## Estrutura do Repositório
- `instructions/qa-auditor-prompt.md` — Contrato cognitivo v1.0 com travas anti-alucinação e formato obrigatório.
- `scripts/fetch-metadata.sh` — Extrator 100% *read-only* via Salesforce CLI (`sf`) e Tooling API com bloqueio contra Produção.
- `context/metadata/` — Schemas locais extraídos da org de teste (ignorados no Git por segurança).
- `context/known-bugs/` — Memória de bugs históricos injetada como regressão automática.
- `audits/` — Histórico de cards auditados e relatórios gerados (veja `audits/CARD-001-refund-api/`).

## Como Usar
```bash
# 1. Extraia os metadados read-only de uma org não-produtiva (Developer Edition ou Sandbox)
./scripts/fetch-metadata.sh my-dev-org Case

# 2. Crie a pasta do card em audits/CARD-XXX/card.md
# 3. Execute o agente de IA no workspace apontando para CLAUDE.md
```

## Roadmap
- [x] **Fase 1:** Núcleo Auditor Read-Only + Schema Grounding via `sf` CLI + Memória de Bugs.
- [ ] **Fase 2:** Servidor MCP read-only para consultas SOQL e `AsyncApexJob` em tempo real.
- [ ] **Fase 3:** Geração automatizada de suítes API/SOQL e Playwright apenas para fluxos críticos aprovados.
