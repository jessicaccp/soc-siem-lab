# T36: Configurar o Active Response escolhido

## Metadados

- Semana: 6
- Atividade: T36
- Prioridade: P0
- Pré-requisitos: T35
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T36: Configurar o Active Response escolhido

- `configs/wazuh/config/wazuh_cluster/wazuh_manager.conf`:
  - `<command><name>block-ssh</name><executable>block-ssh</executable><timeout_allowed>yes</timeout_allowed></command>`;
  - `<active-response><command>block-ssh</command><location>local</location><rules_id>100300</rules_id><timeout>180</timeout></active-response>`.
- `configs/wazuh/config/wazuh_cluster/agent.conf`: o mesmo comando no grupo `default`, para o agente receber a configuração centralizada.
- `configs/wazuh/docker-compose.yml`: monta o `agent.conf` em `/var/ossec/etc/shared/default/agent.conf`.
- O agente ficou com `<ca_verification>no</ca_verification>`, aplicado pelo `scripts/vm/setup-response-access.sh`; sem isso o script de AR próprio não executa.
- `scripts/vm/block-ssh-ar.sh`: lê o JSON do AR, bloqueia `tcp/22` do `srcip` por 180 s, agenda a remoção e registra em `/var/ossec/logs/active-responses.log`.

Validação com ataque real lento (T38, 23:05): a regra 100300 disparou às 23:05:20 e o log do AR registrou dois `block-ssh: added for 192.168.122.1`, um às 23:05:20 (AR nativo da regra) e outro às 23:05:26 (Shuffle). O hydra parou no nono palpite e terminou por timeout, sem achar a senha. O timeout do manager e o agendamento do script removem a regra depois de 180 s.

## Dificuldades

- O comando `block-ssh` era aceito pela API (`!block-ssh`) e o manager respondia `affected_items: ["001"]`, mas o script não executava. A causa foi a verificação de CA do agente e a ausência do comando no `agent.conf` centralizado; as duas correções estão no setup.
- O `agent.conf` é lido do volume compartilhado do manager; sem o mount no compose, a configuração ficava só no container e não chegava ao agente.
- O `setsid` do BusyBox não tem `-w`, e o script do AR não pode depender do `setsid` do host. A remoção usa `setsid sh -c` no próprio agente, que é o ambiente onde o AR roda.
- A integração do Shuffle foi restringida a `rule_id` (D12) para o AR nativo não ser acionado por varredura ou login.

## Aprendizados e avisos (handoff)

- `timeout_allowed` no comando e `timeout` no `<active-response>` permitem o manager remover o bloqueio; o script ainda agenda a própria remoção como segunda garantia.
- O AR nativo e o do Shuffle geram duas entradas de log; a regra de iptables é única.
- Se a verificação de CA for reativada, o AR custom deixa de rodar. Manter `no` enquanto o `block-ssh` não for assinado.
- O bloqueio é local (`location local`) porque a regra que o dispara é do agente; para o manager, `location server` mudaria o alvo.

## Entregáveis

- `configs/wazuh/config/wazuh_cluster/wazuh_manager.conf` com o comando e o `<active-response>`
- `configs/wazuh/config/wazuh_cluster/agent.conf`
- `configs/wazuh/docker-compose.yml` com o mount do `agent.conf`
- `scripts/vm/block-ssh-ar.sh` e `scripts/vm/setup-response-access.sh`

## Acompanhamento

- O AR escolhido está configurado, executa no agente e foi validado com ataque real.
- A dificuldade mais interessante foi o silêncio da API: ela dizia que enviou o comando, mas o agente recusava o script.
- Próximo passo: montar o dashboard único do projeto.
