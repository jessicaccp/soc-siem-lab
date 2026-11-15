# T27: Criar regra custom de check_ip

## Metadados

- Semana: 4
- Atividade: T27
- Prioridade: P0
- Pré-requisitos: T25
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T27: Criar regra custom de check_ip

- `configs/wazuh/config/wazuh_cluster/lists/attacker-ips`: lista CDB com `192.168.122.1`, a origem dos ataques de laboratório.
- `configs/wazuh/config/wazuh_cluster/local_rules.xml`, regra 100310: nível 12 quando um login bem-sucedido de sshd (regra 5715) vem de um IP da lista.
- `configs/wazuh/docker-compose.yml` monta a lista em `/var/ossec/etc/lists/attacker-ips`; `wazuh_manager.conf` registra a lista no bloco `<ruleset>`.
- Teste real: login por ssh da máquina SOC para a vítima às 22:13:18 gerou a regra 100310, nível 12, com `srcip` `192.168.122.1`.

A semântica escolhida para a regra é o login bem-sucedido, e não a falha de senha. Cada tentativa falha já é coberta pela contagem de brute force da T26; uma regra simples de falha por lista dispararia em toda tentativa, como aconteceu na primeira versão, e encheu o índice com 23 alertas de nível 12 em uma rodada de 20 senhas.

## Dificuldades

- A primeira versão casava `if_group authentication_failed` com a lista e nível 12. Como o `ignore` não vale para regra simples, cada tentativa do hydra gerou um alerta e ainda ofuscou a 100300, que ficou sem disparar.
- A segunda tentativa usou `if_matched_group` com `frequency="2"` e `ignore="300"`. O Wazuh recusou a configuração com `frequency="1"` antes disso, e com frequência 2 a regra disparou no segundo evento e voltou a disparar no terceiro, mostrando que o `ignore` não suprimiu a repetição nesse formato.
- A solução foi trocar o evento observado para o login bem-sucedido (5715), que ocorre uma vez por ataque, e manter a regra simples. Com isso há exatamente um alerta de lista por login, sem corrida com a regra de brute force.

## Aprendizados e avisos (handoff)

- `check_ip` no Wazuh é o lookup de CDB com `lookup="address_match_key"`; a lista é construída no start do manager (`.cdb` ao lado do arquivo `.txt`), então a alteração da lista pede recriação do container.
- A lista atual tem só a máquina SOC. Para testar de outra origem, acrescentar a linha `<ip>:` e recriar o manager.
- A regra 100310 e a 100300 são independentes: a primeira marca origem em lista de indicadores, a segunda mede a contagem de falhas. As duas chegam ao SOAR, mas em momentos diferentes.

## Entregáveis

- `configs/wazuh/config/wazuh_cluster/lists/attacker-ips`
- `configs/wazuh/config/wazuh_cluster/local_rules.xml` com a regra 100310
- `configs/wazuh/docker-compose.yml` e `wazuh_manager.conf` com a lista registrada
- Evidência: regra 100310, nível 12, em 15/11/2026 22:13:18

## Acompanhamento

- A lista de indicadores funciona e alerta sem inundar o índice.
- A dificuldade mais interessante foi perceber que a regra de lista, do jeito intuitivo, era justamente a maior fonte de ruído e de conflito com a regra de brute force.
- Próximo passo: validar a elevação de malware do Suricata (T28).
