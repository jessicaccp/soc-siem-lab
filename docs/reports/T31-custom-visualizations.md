# T31: Criar as visualizações do dashboard custom

## Metadados

- Semana: 5
- Atividade: T31
- Prioridade: P0
- Pré-requisitos: T30, T26, T27, T28
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T31: Criar as visualizações do dashboard custom

Quatro objetos do tipo `visualization` criados pela API de saved objects, todos sobre o index pattern `wazuh-alerts-*`:

| ID | Título | Tipo | Agregação |
|---|---|---|---|
| `soc-alertas-severidade` | SOC: alertas por severidade | barras | termos em `rule.level` |
| `soc-top-ips-origem` | SOC: top 10 IPs de origem | tabela | termos em `data.srcip` |
| `soc-eventos-por-agente` | SOC: eventos por agente | pizza | termos em `agent.name` |
| `soc-linha-do-tempo` | SOC: linha do tempo de alertas | área | data histogram em `@timestamp` |

Validação com os alertas reais de 15/11/2026, janela de 7 dias: 4.395 alertas no total, distribuídos em nível 3 (4.107), 12 (149), 5 (96), 7 (17), 10 (15), 6 (6), 8 (4) e 9 (1). Por agente: `wazuh.manager` 4.156 e `victim` 239. O topo de IPs de host é `192.168.122.1`, com 146 eventos.

Prints das quatro visualizações abertas no editor, com os gráficos renderizados: `assets/prints/week-05/05-vis-alertas-severidade.png` a `08-vis-linha-do-tempo.png`.

## Dificuldades

- As visualizações novas não são montadas pela UI, e sim por `POST /api/saved_objects/visualization/<id>`, com o `visState` em string JSON e a referência ao index pattern. Um erro de esquema faria o objeto aparecer quebrado no editor; por isso cada uma foi aberta e conferida por print.
- A tabela de IPs usa `data.srcip`, campo dos eventos de host. Os alertas do Suricata usam `data.src_ip`, então não entram nessa contagem; está registrado no guia e fica como ajuste possível na T40.
- O `config` global de 7 dias foi exportado junto, mas as visões nativas do plugin não herdam esse período.

## Aprendizados e avisos (handoff)

- O `visState` usa o esquema do OpenSearch Dashboards 2.19.5; a exportação versionada é a fonte para reinstalar em outra stack.
- O dashboard único da T37 deve referenciar esses quatro IDs, sem recriar as visualizações.
- Para atualizar uma visualização, repetir o `POST` com `overwrite=true` e exportar de novo o NDJSON.

## Entregáveis

- `configs/wazuh/dashboards/soc-visualizations.ndjson` com as quatro visualizações e o objeto `config`
- `assets/prints/week-05/05-vis-alertas-severidade.png` a `08-vis-linha-do-tempo.png`
- `docs/guides/dashboards.md`

## Acompanhamento

- As quatro visualizações refletem os alertas das semanas 1 a 4 e estão prontas para o dashboard único.
- A dificuldade mais interessante foi montar o `visState` sem a UI e validar cada gráfico com print.
- Próximo passo: T33, preparar o acesso SSH por chave à VM para o bloqueio real.
