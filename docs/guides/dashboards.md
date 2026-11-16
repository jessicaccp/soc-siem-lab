# Dashboards do Wazuh

## Objetivo

Usar as visões nativas do Wazuh, manter as visualizações custom do projeto no repositório e reinstalá-las em uma stack limpa. O dashboard único é o `soc-projeto`, exportado em `configs/wazuh/dashboards/soc-dashboard.ndjson`.

## Visões nativas

Login em `https://localhost` com o usuário `admin` e a senha do indexer (`configs/wazuh/.env`).

| Visão | Rota | Conteúdo usado no projeto |
|---|---|---|
| Home | `/app/wz-home#/overview` | Resumo de agentes e alertas por severidade |
| Threat Hunting | `/app/threat-hunting` | Security events, top agentes, top MITRE ATT&CK |
| File Integrity Monitoring | `/app/file-integrity-monitoring` | Eventos de syscheck (arquivos adicionados, alterados e removidos) |
| MITRE ATT&CK | `/app/mitre-attack` | Técnicas acionadas pelas regras (T1110, T1078) |
| Configuration Assessment | `/app/configuration-assessment` | Resultado do SCA da VM |

O período padrão global foi ajustado para 7 dias em Advanced Settings (`timepicker:timeDefaults`), e o objeto `config` foi exportado junto com as visualizações. As visões do plugin Wazuh mantêm o próprio padrão de 24 h; o período é trocado no seletor de cada tela.

## Visualizações custom

| ID | Título | Tipo | Agregação |
|---|---|---|---|
| `soc-alertas-severidade` | SOC: alertas por severidade | barras | `rule.level` |
| `soc-top-ips-origem` | SOC: top 10 IPs de origem | tabela | `data.srcip` |
| `soc-eventos-por-agente` | SOC: eventos por agente | pizza | `agent.name` |
| `soc-linha-do-tempo` | SOC: linha do tempo de alertas | área | `@timestamp` por dia |

`data.srcip` é o campo dos eventos de host (sshd, PAM). Os alertas do Suricata usam `data.src_ip`; para eles a visão de IPs de origem não contribui.

## Exportar e importar

A exportação principal é `configs/wazuh/dashboards/soc-dashboard.ndjson`, com o index pattern, as quatro visualizações e o dashboard `soc-projeto` (exportação profunda). O `soc-visualizations.ndjson` é o recorte da T31. Ambos são gerados pela API de saved objects:

```bash
curl -sk -u admin:SecretPassword -X POST 'https://localhost/api/saved_objects/_export' \
  -H 'Content-Type: application/json' -H 'osd-xsrf: true' \
  --data-binary '{"objects":[{"type":"visualization","id":"soc-alertas-severidade"}, ...],"excludeExportDetails":true}' \
  -o configs/wazuh/dashboards/soc-visualizations.ndjson
```

Importação em uma stack limpa, com sobrescrita dos objetos existentes:

```bash
scripts/wazuh/import-dashboards.sh
```

O script lê `configs/wazuh/.env`, importa todos os `.ndjson` de `configs/wazuh/dashboards/` e falha se o `success` do `_import` não for verdadeiro. O `soc-dashboard.ndjson` é autossuficiente; importe-o primeiro.

## Verificação

```bash
curl -sk -u admin:SecretPassword 'https://localhost/api/saved_objects/_find?type=visualization' | \
  jq -r '.saved_objects[] | select(.id|startswith("soc-")) | "\(.id) \(.attributes.title)"'
```

Prints em `assets/prints/week-05/`: visões nativas, as quatro visualizações e o dashboard `09-dashboard-soc.png`, com dados reais de 15/11/2026.

## Notas

- O ID do objeto de configuração é a versão do OpenSearch Dashboards (`2.19.5` neste ambiente). Em uma stack de versão diferente, ajustar o ID no NDJSON antes de importar.
- A exportação inclui referências ao index pattern `wazuh-alerts-*`, que já existe na stack do Wazuh.
