# Resposta automática (SOAR + Active Response)

## Objetivo

Preparar o acesso de resposta à vítima, instalar o Active Response `block-ssh`, ligar o workflow do Shuffle ao bloqueio e validar o cenário completo (T33, T34, T36, T38). A decisão de divisão de papéis está em `docs/decisions.md` (D11).

## Pré-requisitos

- Stack do Wazuh no ar com o agente `victim` em `Active`.
- Shuffle no ar (`start-shuffle.md`), com o workflow importado.
- VM vítima com `openssh-server`, `iptables` e `python3` (a cloud image já traz).
- Chave SSH fora do repositório, em `~/.ssh/victim_demo`.

## 1. Conta de resposta e scripts na vítima

```bash
scripts/vm/setup-response-access.sh
```

O script:

- gera a chave `~/.ssh/victim_demo` (ed25519, sem passphrase) se ela não existir;
- cria o usuário `responder` com senha bloqueada e `authorized_keys` com a chave;
- instala `/usr/local/sbin/block-ip` (bloqueio manual de `tcp/22`) e libera só esse comando no `sudo` sem senha, via `/etc/sudoers.d/soc-response`;
- instala `/var/ossec/active-response/bin/block-ssh`, o script que o Wazuh executa;
- desliga a verificação de CA do agente (`<ca_verification>no</ca_verification>`), necessária para um script de AR próprio, e reinicia o agente para aplicar a configuração.

A chave privada nunca vai ao git. O teste do acesso:

```bash
ssh -i ~/.ssh/victim_demo responder@192.168.122.50 'id -un'
```

## 2. Configuração do Wazuh

Já versionada em `configs/wazuh/`:

| Item | Arquivo | O que faz |
|---|---|---|
| Regras 100300 e 100301 | `config/wazuh_cluster/local_rules.xml` | 5 falhas de SSH em 5 min, nível 12, acionam a resposta |
| Comando `block-ssh` | `config/wazuh_cluster/wazuh_manager.conf` | declara o executável do AR |
| Active Response | `config/wazuh_cluster/wazuh_manager.conf` | regras 100300 e 100301, `location local`, timeout 180 |
| Comando no agente | `config/wazuh_cluster/agent.conf` | declara o comando no grupo `default` |
| Integração Shuffle | `config/wazuh_cluster/wazuh_manager.conf` | envia 100300 e 100301 ao webhook; malware fica no dashboard |

O `block-ssh` bloqueia `tcp/22` e agenda a remoção em 180 s. O bloqueio total derrubaria a conexão do agente e impediria a própria remoção.

## 3. Workflow do Shuffle

```bash
scripts/shuffle/import-workflow.sh
```

O workflow `brute-force-response` tem três nós, na ordem `parse_alert`, `run_active_response` e `log_response`. O nó de resposta chama a API do Wazuh (`PUT /active-response?agents_list=001`) com o comando `!block-ssh` e o `srcip` do alerta. A senha usada é o valor padrão de laboratório de `configs/wazuh/.env.example`; em outra instalação, ajustar no nó.

A importação alinha o workflow ao usuário e à organização atuais, corrige o branch do webhook, registra o hook, atualiza o `<hook_url>` em `configs/wazuh/config/wazuh_cluster/wazuh_manager.conf`, recria o manager quando a URL muda e valida uma execução sintética. O ID do trigger muda quando o banco do Shuffle é recriado; o script absorve isso (D14).

## 4. Testes

Bloqueio manual pela chave:

```bash
ssh -i ~/.ssh/victim_demo responder@192.168.122.50 \
  'sudo /usr/local/sbin/block-ip block 198.51.100.10; sudo /usr/local/sbin/block-ip unblock 198.51.100.10'
```

Alerta sintético no webhook (sem passar pelo Wazuh), para validar só o workflow:

```bash
curl -s -X POST "http://localhost:3001/api/v1/hooks/webhook_<id>" \
  -H 'Content-Type: application/json' \
  -d '{"all_fields":{"rule":{"id":"100300","level":12,"description":"teste"},"data":{"srcip":"198.51.100.10"},"agent":{"name":"victim"}}}'
```

Ataque real, mais lento para caber na janela da resposta:

```bash
HYDRA_TASKS=1 HYDRA_WAIT_BETWEEN=3 scripts/attacks/hydra-ssh.sh
```

O ataque deve parar de autenticar depois do bloqueio e terminar sem achar a senha.

## Verificação

Na vítima, com a sessão de resposta aberta antes do bloqueio ou depois dos 180 s:

```bash
sudo iptables -S INPUT | grep 192.168.122.1
sudo tail -5 /var/ossec/logs/active-responses.log
```

No manager e no Shuffle:

```bash
docker exec wazuh-wazuh.manager-1 /var/ossec/bin/agent_control -l          # victim Active
curl -s -H "Authorization: Bearer $SHUFFLE_DEFAULT_APIKEY" \
  "http://localhost:5001/api/v1/workflows/$(jq -r .id configs/shuffle/workflows/brute-force-response.json)/executions" |
  jq '.[0] | {status, results: [.results[] | {label: .action.label, status}]}'
```

A execução do alerta real mostra `parse_alert`, `run_active_response` e `log_response` em `SUCCESS`, com `status: blocked` e `affected: 001`. A UI e o índice `workflowexecution-*` guardam a mesma execução; a API só responde depois do alinhamento de org/owner da importação.

## Limpeza

- O `block-ssh` se remove sozinho depois de 180 s. Para antecipar, `sudo iptables -D INPUT -s <ip> -p tcp --dport 22 -j DROP`.
- `block-ip` manual: `sudo /usr/local/sbin/block-ip unblock <ip>`.
- O `host-deny`, usado em testes antigos, grava em `/etc/hosts.deny`; remover a linha `ALL:<ip>`.
- O snapshot `clean-install` da VM desfaz usuário, scripts e regras de uma vez.

## Notas

- Durante os 180 s de bloqueio, a máquina SOC não consegue abrir SSH na vítima, por desenho. O agente continua conectado porque só a porta 22 é filtrada.
- O `block-ssh` também é disparado pelas regras 100300 e 100301 sem o Shuffle, como fallback (R7).
- O Shuffle usa heap de 512 MB no OpenSearch para caber junto com o Wazuh e a VM (D13).
- A notificação da resposta é o registro da execução no Shuffle, sem e-mail ou chat externo no laboratório (D16). A regra 100310 é nível 6 e só casa o usuário `victim`.
