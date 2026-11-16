# T48: Reduzir exposição da stack

## Metadados

- Semana: 8
- Atividade: T48
- Prioridade: P0
- Pré-requisitos: T03, T08
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T48: Reduzir exposição da stack

Alterações de publicação:

| Serviço | Antes | Depois |
|---|---|---|
| Wazuh manager, 1514/1515 | `0.0.0.0` | `192.168.122.1` (só a rede do libvirt) |
| Wazuh API, 55000 | `0.0.0.0` | `192.168.122.1` |
| Wazuh dashboard, 443 | `0.0.0.0` | `127.0.0.1` |
| Wazuh indexer, 9200 | `127.0.0.1` | `127.0.0.1` (sem mudança) |
| Shuffle frontend, 3001/3443 | `0.0.0.0` | `127.0.0.1` |
| Shuffle backend, 5001 | `0.0.0.0` | `127.0.0.1` |
| Shuffle OpenSearch, 9201 | `0.0.0.0` | `127.0.0.1` |
| Wazuh syslog, 514/udp | `0.0.0.0` | removida (não usada) |

O webhook do Wazuh para o Shuffle passou a usar a rede interna: o `shuffle-frontend` entrou na rede `wazuh_default` como external e a integração chama `http://shuffle-frontend/api/v1/hooks/webhook_<id>`. Assim a porta 3001 não precisa ficar exposta para o manager; ela fica no loopback para o navegador.

Scan externo a partir da VM (`nmap 7.80`, origem `192.168.122.50`, alvo `192.168.122.1`):

| Porta | Estado | Esperado |
|---|---|---|
| 1514 | open | sim (agente) |
| 1515 | open | sim (enrollment) |
| 55000 | open | sim (Shuffle e administração) |
| 443 | closed | sim (dashboard no loopback) |
| 3001 | closed | sim |
| 3443 | closed | sim |
| 5001 | closed | sim |
| 9200 | closed | sim |
| 9201 | closed | sim |

O dashboard em `https://localhost` continua respondendo 302 e o agente segue Active. O webhook interno foi testado do container do manager com um alerta sintético: o AR bloqueou `198.51.100.45` às 23:59:12 e o Shuffle fechou a execução com `blocked`.

## Auto-limpeza do Shuffle

O teste de carga deixou 232 containers de execução (`worker-<uuid>` e `Shuffle-Tools_...`) parados, que consumiram a memória do host e desligaram a VM por pressão. O compose passou a usar `CLEANUP=true` no orborus e o `.env.example` ganhou `SHUFFLE_CONTAINER_AUTO_CLEANUP=true`. Depois da correção, uma execução sintética completa deixou **zero** containers de worker no host.

## Dificuldades

- O Shuffle tem dois estados que não são reinício de container: o líder do orborus (UUID no backend) e o trigger do workflow. Depois de reiniciar, o orborus só assume a fila se o backend subir antes; a ordem que funciona é parar orborus e backend, subir o backend, esperar o login e subir o orborus.
- O `PUT` do workflow pode perder o trigger; o documento no OpenSearch mantém os branches. Ao recriar o banco, é preciso conferir que o branch do webhook aponta para o trigger novo (`source_id`), senão o worker fica preso em `parse_alert` esperando um pai inexistente. O caso está em `docs/open-questions.md` e em D14.
- A VM foi desligada pelo host durante o pico de 232 workers; só o log do libvirt/`virsh domstate` mostrou o estado. A limpeza e a auto-limpeza resolveram.
- A publicação do dashboard em `127.0.0.1` mantém o acesso por `localhost` no WSL2. O acesso pelo navegador do Windows via `localhost` é o comportamento esperado do encaminhamento do WSL2, mas não foi possível testar a partir do Windows nesta sessão; fica como confirmação na T55.

## Aprendizados e avisos (handoff)

- O manager precisa da rede `wazuh_default` criada antes do Shuffle; a ordem do `first-run.md` já sobe o Wazuh primeiro.
- A porta 55000 no `192.168.122.1` é usada pelo nó do Shuffle (`https://192.168.122.1:55000`) e pelos scripts de simulação; não usar `localhost:55000` depois do hardening.
- A auto-limpeza do Shuffle depende de `CLEANUP=true` e da variável no `.env`; conferir `docker ps -a | grep -c worker` após a demo.
- O scan externo deve sair da VM (a rede do libvirt), não do host, para provar o que a rede enxerga.

## Entregáveis

- `configs/wazuh/docker-compose.yml` e `configs/shuffle/docker-compose.yml` com os binds restritos
- `configs/wazuh/config/wazuh_cluster/wazuh_manager.conf` com o webhook interno
- `configs/shuffle/.env.example` e o compose com a auto-limpeza
- `docs/architecture.md` com a tabela de portas final
- `docs/guides/start-shuffle.md` atualizado

## Acompanhamento

- O scan externo mostra só 1514, 1515 e 55000; o resto fica no loopback ou na rede interna.
- A dificuldade mais interessante foi o vazamento de workers, que derrubou a VM e só apareceu no teste de carga.
- Próximo passo: versionar o repositório e validar o clone limpo.
