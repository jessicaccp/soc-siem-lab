# Status das atividades

Painel de acompanhamento das 56 atividades do projeto (T01 a T56). Descrição, pré-requisitos e entregável de cada uma ficam no `ROADMAP.md`, seção 6.

Atualizar este arquivo no mesmo commit do relatório, a cada pull request que conclui atividade.

Status: `done` (concluída e aceita), `partial` (em andamento), `pendente` (não iniciada). Prioridade P1 é cortável (ver `ROADMAP.md`, seção 4).

## Resumo

- Última atualização: 15/11/2026
- Concluídas: 51 de 56
- Conformidade: 9 de 9 (C01 a C09 concluídas)
- Semana atual: 10 (concluída em 15/11/2026); fase de conformidade concluída
- Pendente: T43 (P1, spike planejado); parciais T46 (reboot), T49 (clone), T51 (narração) e T55 (sala)
- Scripts de automação criados; T46/T49 aguardam execução; T51/T55 dependem de voz e sala

## Semana 0 (28/08/2026): Definições iniciais (2/2)

| ID | Atividade | Prioridade | Status | Relatório |
|---|---|---|---|---|
| T01 | Criar o roadmap e as definições iniciais do projeto | P0 | done | [T01](reports/T01-roadmap.md) |
| T02 | Validar o roadmap contra os requisitos oficiais | P0 | done | [T02](reports/T02-validate-roadmap.md) |

## Semana 1 (14/09/2026): Fundação mínima (4/4)

| ID | Atividade | Prioridade | Status | Relatório |
|---|---|---|---|---|
| T03 | Instalar Docker CE na máquina SOC | P0 | done | [T03](reports/T03-install-docker.md) |
| T04 | Criar a estrutura de pastas e refinar o README | P0 | done | [T04](reports/T04-repo-structure.md) |
| T06 | Subir o Wazuh single-node | P0 | done | [T06](reports/T06-start-wazuh.md) |
| T11 | Gate do acompanhamento 1 | P0 | done | [T11](reports/T11-gate-week-1.md) |

## Semana 2 (21/09/2026): Vítima e NIDS no ar (11/11)

| ID | Atividade | Prioridade | Status | Relatório |
|---|---|---|---|---|
| T05 | Preparar a virtualização e criar a VM vítima | P0 | done | [T05](reports/T05-create-vm.md) |
| T07 | Instalar o SO na VM e liberar o acesso ssh | P0 | done | [T07](reports/T07-install-os-ssh.md) |
| T08 | Liberar as portas do Wazuh no firewalld da máquina SOC | P0 | done | [T08](reports/T08-open-wazuh-ports.md) |
| T09 | Instalar e registrar o Wazuh agent na VM | P0 | done | [T09](reports/T09-wazuh-agent.md) |
| T10 | Validar a coleta de logs e o status Active do agente | P0 | done | [T10](reports/T10-validate-agent.md) |
| T12 | Subir o Suricata em container com network_mode host | P0 | done | [T12](reports/T12-suricata.md) |
| T13 | Baixar pcaps maliciosos e testar em modo pcap | P0 | done | [T13](reports/T13-malicious-pcaps.md) |
| T14 | Integrar Suricata ao Wazuh (infraestrutura) | P0 | done | [T14](reports/T14-suricata-wazuh.md) |
| T15 | Criar o decoder para os eventos do Suricata no Wazuh | P0 | done | [T15](reports/T15-suricata-decoder.md) |
| T16 | Criar as regras de correspondência para os alertas do Suricata | P0 | done | [T16](reports/T16-suricata-rules.md) |
| T17 | Validar alertas do Suricata no dashboard | P0 | done | [T17](reports/T17-suricata-dashboard.md) |

## Semana 3 (28/09/2026): SOAR conectado (6/6)

| ID | Atividade | Prioridade | Status | Relatório |
|---|---|---|---|---|
| T18 | Subir o Shuffle standalone com limite de RAM | P0 | done | [T18](reports/T18-shuffle.md) |
| T19 | Configurar serviços frágeis na VM vítima | P0 | done | [T19](reports/T19-weak-services.md) |
| T20 | Criar o workflow 1 no Shuffle | P0 | done | [T20](reports/T20-workflow.md) |
| T21 | Configurar a integração do Wazuh com o Shuffle | P0 | done | [T21](reports/T21-wazuh-shuffle.md) |
| T22 | Confirmar a chegada de alerta de teste no Shuffle | P0 | done | [T22](reports/T22-shuffle-alert.md) |
| T23 | Testar o workflow com alertas de teste | P0 | done | [T23](reports/T23-workflow-tests.md) |

## Semana 4 (05/10/2026): Ataques reais e regras custom (6/6)

| ID | Atividade | Prioridade | Status | Relatório |
|---|---|---|---|---|
| T24 | Gerar ataques reais (nmap, hydra) | P0 | done | [T24](reports/T24-attacks.md) |
| T25 | Verificar as regras built-in do Wazuh disparando | P0 | done | [T25](reports/T25-builtin-rules.md) |
| T26 | Criar regra custom de brute force | P0 | done | [T26](reports/T26-brute-force-rule.md) |
| T27 | Criar regra custom de check_ip | P0 | done | [T27](reports/T27-check-ip-rule.md) |
| T28 | Criar regra custom de elevação de malware do Suricata | P0 | done | [T28](reports/T28-malware-elevation-rule.md) |
| T29 | Rodar a simulação de ataques do Wazuh | P0 | done | [T29](reports/T29-wazuh-simulation.md) |

## Semana 5 (14/10/2026): Dashboards (2/3)

| ID | Atividade | Prioridade | Status | Relatório |
|---|---|---|---|---|
| T30 | Configurar os dashboards nativos do Wazuh | P0 | done | [T30](reports/T30-native-dashboards.md) |
| T31 | Criar as visualizações do dashboard custom | P0 | done | [T31](reports/T31-custom-visualizations.md) |
| T32 | Publicar o Grafana com painel de alertas | P1 | pendente | Cortada por atraso (P1) |

## Semana 6 (26/10/2026): SOAR completo (6/6)

| ID | Atividade | Prioridade | Status | Relatório |
|---|---|---|---|---|
| T33 | Preparar o acesso SSH por chave à VM vítima | P0 | done | [T33](reports/T33-response-access.md) |
| T34 | Adicionar o nó de bloqueio real e notificação no workflow | P0 | done | [T34](reports/T34-response-workflow.md) |
| T35 | Avaliar o Active Response do Wazuh e decidir a divisão de papéis | P0 | done | [T35](reports/T35-response-decision.md) |
| T36 | Configurar o Active Response escolhido | P0 | done | [T36](reports/T36-active-response.md) |
| T37 | Montar e exportar o dashboard único do projeto | P0 | done | [T37](reports/T37-project-dashboard.md) |
| T38 | Testar o cenário completo de resposta | P0 | done | [T38](reports/T38-full-response-test.md) |

## Semana 7 (09/11/2026): Cenário end-to-end (4/5)

| ID | Atividade | Prioridade | Status | Relatório |
|---|---|---|---|---|
| T39 | Script de demo único | P0 | done | [T39](reports/T39-demo-script.md) |
| T40 | Analisar ruído e falsos negativos e ajustar as regras custom | P0 | done | [T40](reports/T40-noise-analysis.md) |
| T41 | Re-testar as regras e manter o changelog | P0 | done | [T41](reports/T41-rules-retest.md) |
| T42 | Roteiro da demo | P0 | done | [T42](reports/T42-demo-script.md) |
| T43 | Metasploit contra serviço vulnerável | P1 | pendente | Spike P1 planejado (ROADMAP, T43) |

## Semana 8 (16/11/2026): Hardening e resiliência (5/6)

| ID | Atividade | Prioridade | Status | Relatório |
|---|---|---|---|---|
| T44 | Documentar a arquitetura final | P0 | done | [T44](reports/T44-architecture.md) |
| T45 | Verificação técnica da documentação da arquitetura | P0 | done | [T45](reports/T45-architecture-check.md) |
| T46 | Teste de resiliência da máquina SOC (reboot e stack) | P0 | partial | [T46](reports/T46-soc-resilience.md); `scripts/checks/reboot-test.sh` pronto, reboot manual pendente |
| T47 | Teste de resiliência da VM (reboot e reconexão do agente) | P0 | done | [T47](reports/T47-vm-resilience.md) |
| T48 | Reduzir exposição da stack | P0 | done | [T48](reports/T48-exposure.md) |
| T49 | Versionar todas as configurações | P0 | partial | [T49](reports/T49-versioning.md); `scripts/checks/clone-run.sh` pronto, execução completa pendente |

## Semana 9 (23/11/2026): Ensaio e vídeo (2/3)

| ID | Atividade | Prioridade | Status | Relatório |
|---|---|---|---|---|
| T50 | Ensaio da demo ao vivo | P0 | done | [T50](reports/T50-demo-rehearsal.md) |
| T51 | Gravar vídeo de 3 a 5 minutos | P0 | partial | [T51](reports/T51-video.md); `scripts/media/narrate.sh` e `docs/narration.txt` prontos, `edge-tts` ausente |
| T52 | Preparar os slides | P0 | done | [T52](reports/T52-slides.md) |

## Semana 10 (30/11/2026): Polimento (3/4)

| ID | Atividade | Prioridade | Status | Relatório |
|---|---|---|---|---|
| T53 | Verificação final da documentação | P0 | done | [T53](reports/T53-docs-check.md) |
| T54 | Testes finais de workflows e regras | P0 | done | [T54](reports/T54-final-tests.md) |
| T55 | Preparar o ambiente da apresentação final | P0 | partial | [T55](reports/T55-presentation-env.md); `scripts/checks/presentation.sh` cobre o host, sala manual |
| T56 | Preparar respostas para perguntas prováveis | P0 | done | [T56](reports/T56-faq.md) |

## Fase de conformidade (16/11 a 04/12/2026): 9/9

| ID | Atividade | Prioridade | Status | Plano |
|---|---|---|---|---|
| C01 | Corrigir a semântica da resposta e a regra 100310 | P0 | done | [C-phase](reports/C-phase.md) |
| C02 | Fechar os relatórios semanais e a convenção por atividade | P0 | done | [C-phase](reports/C-phase.md) |
| C03 | Corrigir a documentação e os donos da informação | P1 | done | [C-phase](reports/C-phase.md) |
| C04 | Ordem de subida no clone limpo e idempotência da VM | P0 | done | [C-phase](reports/C-phase.md) |
| C05 | Importação idempotente do workflow do Shuffle | P0 | done | [C-phase](reports/C-phase.md) |
| C06 | Cold start do Shuffle e líder do orborus | P0 | done | [C-phase](reports/C-phase.md) |
| C07 | Estabilidade do ambiente completo e limites | P0 | done | [C-phase](reports/C-phase.md) |
| C08 | Tratamento de erros, idempotência e dependências | P1 | done | [C-phase](reports/C-phase.md) |
| C09 | Teste de fumaça e fechamento das evidências | P0 | done | [C-phase](reports/C-phase.md) |
