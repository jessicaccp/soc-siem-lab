# T37: Montar e exportar o dashboard único do projeto

## Metadados

- Semana: 6
- Atividade: T37
- Prioridade: P0
- Pré-requisitos: T31, T30
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T37: Montar e exportar o dashboard único do projeto

- Dashboard `soc-projeto`, título "SOC: Projeto", criado pela API de saved objects com os quatro painéis da T31 em grade 2x2: alertas por severidade, top 10 IPs de origem, eventos por agente e linha do tempo.
- Período padrão do dashboard: 7 dias (`timeFrom: now-7d`, `timeTo: now`), com `timeRestore` ligado.
- Exportação em `configs/wazuh/dashboards/soc-dashboard.ndjson` com `includeReferencesDeep`, que traz o index pattern, as quatro visualizações e o dashboard no mesmo arquivo (149,7 KB).
- `scripts/wazuh/import-dashboards.sh` importa o arquivo em uma stack limpa; o `soc-visualizations.ndjson` da T31 continua versionado.
- Print em `assets/prints/week-05/09-dashboard-soc.png`, com os quatro painéis renderizados e dados reais: 4.395 alertas na janela, topo de origem `192.168.122.1` com 274 eventos e os agentes `wazuh.manager` e `victim`.

## Dificuldades

- A API do dashboard responde em `https://localhost/api`, que estava fora porque o container do dashboard foi parado para aliviar a memória. O primeiro `POST` retornou vazio; a solução foi subir o dashboard antes de montar o objeto.
- A exportação sem `includeReferencesDeep` gera só o dashboard, sem as visualizações e o index pattern. Para um clone limpo, o arquivo precisa das referências; a exportação profunda é a que reproduz.
- O painel de top IPs usa `data.srcip` (eventos de host) e mostra também os IPs de teste do laboratório; os alertas do Suricata usam `data.src_ip` e não entram nesse painel, como já registrado na T31.

## Aprendizados e avisos (handoff)

- Importar primeiro `soc-dashboard.ndjson`: ele é autossuficiente (index pattern + visualizações + dashboard). O `soc-visualizations.ndjson` é histórico da T31 e pode ser importado depois, com sobrescrita.
- O dashboard referencia as visualizações por ID; renomear um ID quebra o painel.
- O export inclui o objeto `config` com o período global de 7 dias no arquivo da T31, mas o dashboard tem o próprio `timeFrom`/`timeTo`.

## Entregáveis

- `configs/wazuh/dashboards/soc-dashboard.ndjson`
- `scripts/wazuh/import-dashboards.sh`
- `assets/prints/week-05/09-dashboard-soc.png`
- `docs/guides/dashboards.md`

## Acompanhamento

- O dashboard único do projeto está montado, navegável e versionado com as dependências.
- A dificuldade mais interessante foi a exportação sem referências, que parecia funcionar e não reproduzia em clone limpo.
- Próximo passo: testar o cenário completo de resposta com o ataque real.
