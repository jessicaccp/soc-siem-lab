# Ataques de teste e regras custom

## Objetivo

Gerar ataques reais contra a VM vítima, conferir as regras built-in do Wazuh e validar as regras custom de brute force (100300 e 100301) e de lista de indicadores (100310). Os comandos ficam em `scripts/attacks/` e rodam da máquina SOC.

## Pré-requisitos

- Stack do Wazuh no ar e agente `victim` em `Active` (`first-run.md`).
- VM vítima em `192.168.122.50`, com sshd aceitando senha e Apache na 80.
- Suricata no ar para o alerta de varredura (`start-suricata.md`).
- Docker na máquina SOC. A imagem `soc-siem/attacker` é construída pelo script na primeira execução (Alpine com nmap, hydra e openssh-client).

## Comandos

```bash
# Varredura de portas e detecção de serviços.
scripts/attacks/nmap-scan.sh

# Força bruta de SSH com a wordlist de 20 senhas.
scripts/attacks/hydra-ssh.sh

# Ações suspeitas de root na vítima, com varredura syscheck pedida pela API.
scripts/attacks/wazuh-simulation.sh
```

O tráfego sai da máquina SOC com origem `192.168.122.1`, a mesma interface que o Suricata observa na `virbr0`. O `hydra-ssh.sh` usa o usuário `victim` e a senha de teste fica no fim da wordlist, então o ataque gera falhas suficientes antes de acertar.

## Regras custom

| Regra | Nível | Dispara quando | Arquivo |
|---|---|---|---|
| 100300 | 12 | 5 falhas de senha do usuário válido, mesmo IP, em 300 s | `configs/wazuh/config/wazuh_cluster/local_rules.xml` |
| 100301 | 12 | 5 falhas de usuário inexistente, mesmo IP, em 300 s | `local_rules.xml` |
| 100310 | 6 | login bem-sucedido do usuário `victim` de IP em `attacker-ips` | `local_rules.xml` + `lists/attacker-ips` |
| 100290 | 0 | descarta assinaturas internas `SURICATA` do Suricata | `configs/wazuh/config/wazuh_cluster/suricata_rules.xml` |

O nível 12 é o limiar das regras que acionam o Shuffle. A 100310 fica em nível 6 e fora da integração. O built-in 5763 (brute force) é nível 10 e não acionaria a resposta automática.

## Verificação

```bash
# Alertas recentes agrupados por regra.
curl -sk -u admin:SecretPassword -H 'Content-Type: application/json' \
  'https://localhost:9200/wazuh-alerts-*/_search' \
  -d '{"size":0,"aggs":{"rules":{"terms":{"field":"rule.id","size":20}}},
       "query":{"range":{"@timestamp":{"gte":"now-30m"}}}}' | jq -r \
  '.aggregations.rules.buckets[] | "\(.key) \(.doc_count)"'
```

Resultado esperado por cenário:

| Cenário | Regras observadas |
|---|---|
| nmap | 100210 (nível 6, ET SCAN) e 86601 (nível 3) |
| hydra com usuário válido | 5760, 100300 no quinto erro, 100310 no login bem-sucedido do usuário `victim` |
| hydra com usuário inexistente | 5710, 5712, 100301 no quinto erro, 5760 |
| simulação de root | 550, 553, 554, 5901, 5902, 5903, 5402 |
| replay de pcap (T28) | 100200 (nível 12) para ET MALWARE; 100290 suprime o ruído interno |

## Limpeza

As ações da simulação ficam na VM e são revertidas pelo snapshot `clean-install` (`victim-vm.md`) ou removidas à mão:

```bash
sudo userdel -r attacker; sudo rm -f /etc/backdoor.sh /etc/cron.d/update-check /etc/sudoers.d/attacker
```
