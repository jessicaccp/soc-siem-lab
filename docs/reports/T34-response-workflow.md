# T34: Adicionar o nó de bloqueio real e notificação no workflow

## Metadados

- Semana: 6
- Atividade: T34
- Prioridade: P0
- Pré-requisitos: T33, T20
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T34: Adicionar o nó de bloqueio real e notificação no workflow

O workflow `brute-force-response` passou de dois para três nós: `parse_alert` -> `run_active_response` -> `log_response`.

- `run_active_response` (Shuffle Tools, `execute_python`): autentica na API do Wazuh, envia `PUT /active-response?agents_list=001` com `command: "!block-ssh"` e o `srcip` extraído do alerta, e devolve `status`, `srcip` e `affected`.
- `log_response` (Shuffle Tools, `repeat_back_to_me`): registra no histórico da execução o resultado do bloqueio, a regra, o nível e a origem, no formato `Resposta acionada: blocked para <ip> - regra <id> nivel <n> - <descrição>`.
- A condição de nível maior que 11 ficou no salto `parse_alert` -> `run_active_response`.
- `configs/shuffle/workflows/brute-force-response.json` exportado e reimportado; `scripts/shuffle/import-workflow.sh` registra o webhook.

Teste sintético no webhook, sem depender do Wazuh, com o IP de teste `198.51.100.30`, execução `cd1eeea2-c285-4dc6-81be-7d9e7deaf3d6`: `parse_alert`, `run_active_response` e `log_response` em `SUCCESS`, com `status: blocked`, `affected: ["001"]`. O log do AR na vítima registrou `block-ssh: added for 198.51.100.30` às 22:58:15 e a regra de iptables estava presente.

Teste com alerta real de brute force (regra 100300, `srcip` 192.168.122.1), execução `21b3e90f-8bd7-4c3f-b56e-17d0babb84c3`: os três nós em `SUCCESS`, com `status: blocked` e `affected: ["001"]`.

## Dificuldades

- O Shuffle 2.2.1 não tem app de SSH instalado. A primeira ideia, abrir SSH na vítima a partir do nó, exigiria instalar um app ou embutir a chave no workflow. A decisão D11 trocou o SSH pela API do Wazuh, que dispara o AR `block-ssh`.
- O primeiro teste usou `!host-deny`, que funcionou, mas grava em `/etc/hosts.deny` e bloqueia o SSH da máquina SOC sem prazo. Isso derrubou o próprio acesso de administração e mostrou que o bloqueio precisava ser só de `tcp/22` e temporário.
- O `!block-ssh` era aceito pela API mas não executava até o comando ser declarado no `agent.conf` centralizado e a verificação de CA do agente ser desligada. O diagnóstico está na T36.
- O ID do trigger do webhook é gerado de novo quando o banco do Shuffle é recriado (D14). A URL no `wazuh_manager.conf` precisou ser atualizada para `webhook_1f36d135-fcbe-514f-b61c-b33dc7d3f1fc`.

## Aprendizados e avisos (handoff)

- O nó usa a senha padrão de laboratório de `wazuh-wui` (`MyS3cr37P450r.*-`, a mesma de `configs/wazuh/.env.example`). Em outra instalação, ajustar no código do nó.
- A "notificação" é o registro da execução no Shuffle, com a mensagem do nó `log_response`. Não há chat ou e-mail externo no laboratório.
- O workflow depende da API do Wazuh em `https://192.168.122.1:55000`. Se o manager estiver fora, o nó falha e o log registra o erro.
- A chave SSH da T33 não entra no workflow; ela serve para administração e testes manuais.

## Entregáveis

- `configs/shuffle/workflows/brute-force-response.json` com os três nós
- `scripts/shuffle/import-workflow.sh`
- `docs/guides/response.md`
- `docs/guides/start-shuffle.md` atualizado

## Acompanhamento

- O workflow executa o bloqueio real e registra o resultado, com evidência nas execuções sintética e real.
- A dificuldade mais interessante foi trocar o SSH por uma chamada de API sem perder a ação real no endpoint.
- Próximo passo: decidir formalmente a divisão de papéis entre AR e Shuffle.
