# T40: Analisar ruído e falsos negativos e ajustar as regras custom

## Metadados

- Semana: 7
- Atividade: T40
- Prioridade: P0
- Pré-requisitos: T26, T27, T28, T34
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T40: Analisar ruído e falsos negativos e ajustar as regras custom

Análise dos alertas acumulados nas semanas 4 a 6 (replay do pcap do neris, ataques de hydra e simulação de root).

**Ruído:** o replay do neris gerou 4.146 alertas, dos quais 4.025 caíam na regra genérica 86601. As assinaturas internas do Suricata respondiam por 3.092: `SURICATA TCPv4 invalid checksum` (2.632), `SURICATA STREAM 3way handshake excessive different SYNs` (259) e `SURICATA Applayer Detect protocol only one direction` (201). Elas não têm valor operacional no projeto e enchem o dashboard e o índice.

**Falso negativo:** o brute force com usuário inexistente (`hydra -l ghost`) gera 5710, e não 5760. A regra 100300 só cobre 5760; a built-in 5712 é nível 10 e fica abaixo do limiar da resposta. O ataque com usuário inválido não bloqueava.

Ajustes aplicados:

- `suricata_rules.xml`, regra 100290 nível 0: descarta `^SURICATA ` sobre o 86601. As regras 100200, 100201 e 100210 a 100212 continuam com nível próprio e vencem para as assinaturas de malware e varredura.
- `local_rules.xml`, regra 100301 nível 12: 5 falhas da mesma origem em 300 s sobre a 5710, com `ignore` de 120 s.
- `wazuh_manager.conf`: integração do Shuffle passa a enviar 100200, 100201, 100300 e 100301; o Active Response passa a cobrir 100300 e 100301.
- A regra 100310 continua nível 12, mas fora da integração, para não acionar resposta em cada login de teste.

O ruído restante são 916 alertas ET de nível 3 (user-agent suspeito, DNS .su, INFO) que não entram no SOAR e servem de contexto no dashboard. Não foram suprimidos para não esconder sinal de hunting.

## Dificuldades

- A primeira versão da 100290 não tinha filtro de assinatura e derrubava também o malware: no `wazuh-logtest`, a linha `ET MALWARE` saía como nível 0. O filtro por prefixo `^SURICATA ` resolveu e manteve a 100200.
- O `ignore` de 120 s da 100300 impede dois ataques seguidos de gerarem alerta; a demo precisa esperar. A 100301 tem o mesmo comportamento.
- O tráfego de varredura do nmap gera 100210 nível 6; está correto ficar abaixo do bloqueio, porque é reconhecimento e não brute force.

## Aprendizados e avisos (handoff)

- Ruído de rede se combate na regra filha do 86601, não no `log_alert_level`, para não perder host events.
- A 100301 cobre usuário inexistente; a 100300 cobre usuário válido. As duas acionam o SOAR e o AR.
- O changelog dos ajustes fica em `configs/wazuh/CHANGELOG.md` (T41).

## Entregáveis

- `configs/wazuh/config/wazuh_cluster/suricata_rules.xml` com 100290
- `configs/wazuh/config/wazuh_cluster/local_rules.xml` com 100301
- `configs/wazuh/config/wazuh_cluster/wazuh_manager.conf` com a integração e o AR ampliados
- `configs/wazuh/CHANGELOG.md`

## Acompanhamento

- O ruído do replay caiu de 4.146 para 1.058 alertas e o brute force com usuário inválido passou a bloquear.
- A dificuldade mais interessante foi o filtro de nível 0 que apagava o malware junto com o ruído.
- Próximo passo: re-testar as regras e registrar o changelog.
