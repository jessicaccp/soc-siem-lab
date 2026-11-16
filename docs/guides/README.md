# Guias de reprodução

Guias passo a passo para reproduzir configurações e procedimentos do projeto a partir de um clone limpo. Usados quando um entregável não é um arquivo simples de copiar (VM, agente, dashboards, integrações, replay de pcaps).

Formato de cada guia: objetivo, pré-requisitos, passos, verificação.

| Guia | Cobre |
|---|---|
| `first-run.md` | Ordem de subida do ambiente completo a partir de um clone limpo (passos 1 a 11 e verificação final) |
| `install-docker.md` | Docker CE e plugin Compose na máquina SOC (T03) |
| `start-wazuh-stack.md` | Stack do Wazuh, portas publicadas e verificação (T06, T08) |
| `victim-vm.md` | VM vítima no KVM/libvirt, acesso ssh, serviços frágeis, snapshot e agente Wazuh (T05, T07, T09, T19) |
| `start-suricata.md` | Suricata em container, modo live sobre a ponte do libvirt (T12) |
| `replay-pcap.md` | Replay de pcaps públicos e alertas de assinatura (T13) |
| `suricata-wazuh.md` | Feed dos alertas do Suricata no Wazuh, regras de nível e conferência no dashboard (T14 a T17) |
| `attacks.md` | Ataques reais de nmap, hydra e simulação de root, regras custom 100300 e 100310 (T24 a T29) |
| `start-shuffle.md` | Shuffle standalone (SOAR): subida, portas, modo de execução, workflow de resposta e webhook (T18, T20) |
| `dashboards.md` | Visões nativas do Wazuh, visualizações custom e importação dos saved objects (T30, T31) |
| `response.md` | Conta de resposta, AR `block-ssh`, nó de bloqueio no Shuffle e teste do cenário (T33, T34, T36, T38) |
| `automation.md` | Scripts de clone, reboot, apresentação, narração e smoke; ajustes e limites |

Novos guias entram nesta tabela.
