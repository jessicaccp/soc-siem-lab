# T45: Verificação técnica da documentação da arquitetura

## Metadados

- Semana: 8
- Atividade: T45
- Prioridade: P0
- Pré-requisitos: T44
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T45: Verificação técnica da documentação da arquitetura

Checklist do `docs/architecture.md` contra o ambiente real, em 15/11/2026.

| Item | Esperado | Observado | Resultado |
|---|---|---|---|
| Máquina SOC | Ubuntu 22.04.5, WSL2, 7,6 GB, 8 vCPU | `uname`, `/etc/os-release`, `free` | ok |
| Docker | Docker CE com Compose v2 | 29.9.2, Compose 5.6.1 | ok (versão atualizada no documento) |
| Wazuh | 4.14.7 nos três containers | imagens `wazuh/*:4.14.7` | ok |
| Suricata | 7.0.17 | imagem `jasonish/suricata:7.0.17` | ok |
| Shuffle | 2.2.1 | imagens `ghcr.io/shuffle/*:2.2.1` | ok |
| Dashboard | OpenSearch Dashboards 2.19.5 | `/api/status` | ok |
| Vítima | Ubuntu 22.04.5, 192.168.122.50 | VM no libvirt, IP fixo | ok |
| Agente | `victim` Active | `agent_control -l` | ok |
| Portas | 1514, 1515, 514/udp, 55000, 443, 9200 (127), 3001, 3443, 5001, 9201 | `ss -ltn` | ok (a 443 e a 514 estavam fora/paradas no momento da conferência e foram conferidas no compose) |
| Indexer | cluster green | `_cluster/health` | ok |
| Dashboard | HTTP 302 | `curl https://localhost/` | ok |
| Shuffle | HTTP 200 | `curl http://localhost:3001` | ok |
| Fluxo | manager lê o feed do Suricata, integração e AR | trechos do `ossec.conf` e volumes do compose | ok |
| Credenciais de teste | admin, wazuh-wui, victim, responder | login/ssh/chave testados | ok |

Correções aplicadas:

- `docs/guides/start-wazuh-stack.md`: a tabela de portas saiu do guia e ficou só o link para `docs/architecture.md`, que passa a ser o dono da informação.
- `docs/guides/first-run.md`: os números de memória foram atualizados para os medidos em 15/11/2026 (Wazuh 2,2 GB, Shuffle 1,3 GB, Tenzir 293 MB, VM 1,5 a 2 GB).
- `docs/README.md`: a nota que dizia que `architecture.md` e `decisions.md` não existiam foi corrigida; o `demo-script.md` entrou no índice.
- `README.md`: ponteiro para `docs/architecture.md` na visão geral.

A validação da subida a partir de um clone limpo foi deixada para a T49, que tem o mesmo objeto e testa o clone em diretório separado; aqui o foco foi a consistência entre documento e ambiente em execução.

## Dificuldades

- O dashboard estava parado para aliviar a memória, e a conferência da porta 443 exigiu subi-lo; o compose é a fonte da publicação, então a checagem foi feita nos dois lugares.
- O `ss` mostra as portas em `0.0.0.0` e em `[::]`; a tabela do documento descreve a publicação, não o par de sockets.
- As versões de Docker dos relatórios antigos (29.5.1 e Compose 5.1.3) não batem com o ambiente atual (29.9.2 e 5.6.1). O `architecture.md` usa a versão atual e os relatórios antigos ficam como registro da data deles.

## Aprendizados e avisos (handoff)

- O `architecture.md` é o dono das portas; ao mudar o compose (T48), atualizar a tabela dele, não os guias.
- A memória do host é o recurso mais apertado; manter o dashboard e o Suricata parados quando não estiverem em uso.
- A subida do clone da T49 deve usar outro nome de projeto e portas livres, ou parar a stack atual antes.

## Entregáveis

- `docs/architecture.md` verificado e corrigido
- `docs/guides/start-wazuh-stack.md`, `docs/guides/first-run.md`, `docs/README.md` e `README.md` ajustados

## Acompanhamento

- A documentação da arquitetura bate com o ambiente em execução, com as correções aplicadas.
- A dificuldade mais interessante foi separar o que é estado momentâneo (dashboard parado) do que é publicação definida no compose.
- Próximo passo: testar a resiliência da stack e da VM.
