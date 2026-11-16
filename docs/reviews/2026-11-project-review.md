# Revisão de conformidade do projeto SOC/SIEM (2026-11)

Revisão feita antes da apresentação de 05/12/2026, com o projeto já implementado. O objetivo é conferir se o ambiente, a documentação e o código atendem ao `trabalho.pdf` e ao que o próprio `ROADMAP.md` prometeu, sem acrescentar funcionalidade opcional. As correções propostas estão na fase C01 a C09, na seção 8, e no `ROADMAP.md`.

Status desta revisão: concluída. Nenhuma correção de código ou de documentação foi aplicada nesta etapa, além do registro do plano e do ajuste do roadmap.

## 1. Escopo e método

Fontes verificadas, na ordem pedida:

1. `trabalho.pdf` (10 páginas) e a transcrição da figura da página 6 registrada na `docs/reports/T02-validate-roadmap.md`.
2. Documentação inicial e viva: `ROADMAP.md`, `README.md`, `AGENTS.md`, `docs/README.md`, `docs/architecture.md`, `docs/decisions.md`, `docs/status.md`, `docs/open-questions.md`, `docs/demo-guide.md`, `docs/demo-script.md`, `docs/slides.md`, `docs/faq.md` e os guias.
3. Código e configuração: composes, `wazuh_manager.conf`, regras e decoders, `agent.conf`, workflow do Shuffle, scripts de VM, ataque, resposta, demo, importação e mídia.

Método:

- Conformidade: cada requisito do PDF e cada compromisso do ROADMAP foi comparado com uma evidência no repositório ou no ambiente.
- Consistência: os donos de informação do `AGENTS.md` foram confrontados com o conteúdo real dos arquivos.
- Reprodutibilidade: um clone limpo deve subir e executar o fluxo sem ajuste manual não documentado.
- Funcionalidade: comandos de verificação e um teste sintético do fluxo SOAR foram executados no ambiente atual.
- Tratamento de erros: leitura dos scripts, `shellcheck`, `bash -n`, `docker compose config` e testes de entrada inválida.

Fora do escopo desta etapa: implementar as correções, gerar vídeo ou slides, executar a T43 (P1) e validar a sala da apresentação (T55).

## 2. Baseline de requisitos

### 2.1 O que o `trabalho.pdf` exige

| Requisito | Conteúdo |
|---|---|
| Camadas | HIDS (Wazuh, Auditd, OSSEC ou Velociraptor), NIDS (Suricata, Zeek ou Snort), SIEM (Wazuh ou Graylog), SOAR (Shuffle), dashboards (Grafana ou Kibana) |
| Avaliação | Seminário 0,3; acompanhamento semanal 0,3; projeto 0,4 |
| Acompanhamento | Report do status da implementação, com organização, evolução e papel individual; 10 encontros |
| Apresentação | 05/12/2026 |
| Equipe | Até 4 alunos; o projeto individual é um time de 1 |
| Figura da página 6 | Lab com 6 VMs e Kali; bloco de visualização com Wazuh Dashboard e Grafana (opcional); SIEM Wazuh; SOAR Shuffle; ações de resposta (bloqueio de IP, scripts, notificações, registro e evidências) |

A figura da página 6 foi transcrita na T02. Ela sustenta o dashboard do Wazuh como camada de visualização e o Grafana como opcional. A divergência de 6 VMs para 2 máquinas está justificada na D1 e na D6 e foi aceita na T02; a revisão não a trata como falha, mas ela deve estar clara na arguição.

### 2.2 O que o ROADMAP prometeu e precisa ser conferido

- D1 a D10 e a matriz 2.1.
- T34: bloqueio real e notificação.
- T46: reboot a frio da máquina SOC sem intervenção.
- T48: apenas as portas necessárias expostas.
- T49: clone limpo reproduzindo o ambiente.
- T51: vídeo com áudio.
- T54: checklist final 100% verificado.
- T55: ambiente da apresentação validado.
- Relatório por atividade, um arquivo por atividade.
- Segredos fora do repositório, estado de máquina fora do repositório.

## 3. Matriz de conformidade

| Requisito ou compromisso | Evidência | Situação | Lacuna |
|---|---|---|---|
| HIDS com coleta de logs | Agente Wazuh `victim` Active; regras 5760, 5901 a 5903, 550, 553, 554; T29 | Atendido | Nenhuma funcional |
| NIDS com inspeção de rede | Suricata 7.0.17, `network_mode: host` na `virbr0`; 100200, 100210, 100290; T13, T41 | Atendido | Replay completo instável no host de 7,6 GB (T54) |
| SIEM | Manager, indexer e regras; índice `wazuh-alerts-*`; dashboard | Atendido | Nenhuma funcional |
| SOAR | Workflow, API do Wazuh, AR `block-ssh`; execução sintética e T50 | Parcial | Ação de SSH é aplicada a malware (100200/100201); notificação real não existe; API de execuções retorna `success:false` |
| Dashboards | Wazuh dashboard 2.19.5; `SOC: Projeto`; T30, T31, T37 | Atendido | A figura lista Wazuh Dashboard e Grafana opcional; a leitura estrita da página 5 pede Grafana ou Kibana, o que deve ser explicado na arguição |
| Acompanhamento semanal | `docs/status.md` por semana e 54 relatórios por atividade | Parcial | Não há um resumo de acompanhamento por encontro com os 3 bullets; T05 e T07 compartilham um relatório |
| Apresentação | `docs/slides.md`, `docs/demo-script.md`, `assets/demo.mp4`, T50 | Parcial | Vídeo sem narração (T51); validação da sala pendente (T55) |
| Projeto individual | D10 e T02 | Atendido | O papel individual é trivial e precisa constar do resumo semanal |
| Reprodutibilidade | T49, clone com `compose config` e certificados | Parcial | O clone não foi subido por completo; a ordem do `first-run` falha depois do bind em `192.168.122.1` |
| Tratamento de erros | `set -euo pipefail` na maioria dos scripts; testes de entrada inválida | Parcial | Importação do workflow, criação da VM, setup do agente e demo têm lacunas |
| Padrões modernos | Versões fixadas na maior parte; compose sem `version`; portas restritas | Parcial | Sem healthchecks, sem limites de memória/log, `tenzir:main` flutuante, `extra_hosts` morto |

## 4. Plano de revisão executado

| # | Verificação | Método | Resultado |
|---|---|---|---|
| 1 | Requisitos do PDF | Leitura das 10 páginas e da transcrição da figura (T02) | Baseline definido |
| 2 | Donos e links da documentação | Leitura e checagem automática de links relativos | 0 links quebrados; 6 guias com conteúdo desatualizado |
| 3 | Convenção de relatórios | Comparação dos títulos e do `AGENTS.md` | T05 e T07 no mesmo arquivo |
| 4 | Composes | `docker compose config -q` nos três diretórios | OK |
| 5 | Sintaxe dos scripts | `bash -n` e `shellcheck -S warning` | 2 achados: `lib.sh` sem shebang e atribuição com espaço no setup |
| 6 | Serviços | `docker ps`, endpoints, agente | OK no host atual |
| 7 | Regras Wazuh | `wazuh-logtest` para 100300, 100301, 100290 e 100200 | OK |
| 8 | Fluxo SOAR | Webhook sintético, AR, execução no OpenSearch e workers | OK para brute force; API de execuções falha |
| 9 | Exposição | `ss` e scan a partir da VM | OK: 1514, 1515 e 55000 |
| 10 | Clone limpo | Clone em `/tmp`, `compose config` e gerador de certificados | OK para configuração; subida completa não executada |
| 11 | Erros de entrada | IP inválido, loopback e argumento ausente no `block-ip` | Loopback e uso tratados; octeto inválido vaza erro do iptables |
| 12 | Ordem de subida e bind | Teste de bind em IP não atribuído e `virsh net-define` repetido | Ambos falham, confirmando a lacuna do `first-run` e do `create-victim-vm.sh` |
| 13 | Teste de carga | Replay do pcap com a stack completa (T54) | Indexer reiniciou e parte do feed não foi indexada |

## 5. Achados de documentação

| ID | Severidade | Achado | Evidência | Correção proposta |
|---|---|---|---|---|
| F-D01 | P0 | O `first-run.md` sobe o Wazuh antes da VM, mas o manager publica 1514/1515/55000 em `192.168.122.1`, que só existe com a rede do libvirt ativa. Em um clone limpo, o `docker compose up` do Wazuh falha com `cannot assign requested address`. | Teste de bind em IP não atribuído (erro 125) e ordem do `first-run.md` passos 3 e 4 | Fechamento C04: subir a rede/VM antes do Wazuh ou trocar o bind; testar o clone completo |
| F-D02 | P0 | O `first-run.md` ainda diz que todo alerta de nível 12 vira execução, que o heap do Shuffle é 1 GB e que o workflow tem dois nós. O estado atual é filtro por `rule_id`, heap de 512 MB e três nós. | `first-run.md`, notas e verificação final | Fechamento C03: atualizar o guia |
| F-D03 | P0 | A importação do workflow não é idempotente: o `PUT` pode perder o trigger e o branch do webhook continua apontando para o id antigo. A URL do webhook no `wazuh_manager.conf` é copiada à mão. | `scripts/shuffle/import-workflow.sh`; D14; execução `success:false`; branch corrigido manualmente | Fechamento C05: importação com trigger, branch, hook e verificação |
| F-D04 | P0 | O `create-victim-vm.sh` executa `virsh net-define` mesmo quando a rede `default` já existe; o comando falha e o script para. Ele também derruba e sobe a rede `default`, o que afeta outras VMs. | `virsh net-define` retornou `network 'default' already exists` | Fechamento C04: criação idempotente da rede/VM |
| F-D05 | P0 | O `setup-response-access.sh` desliga a verificação de CA do agente, mas não reinicia o agente. Em uma VM nova, o AR custom pode não executar até um restart manual. | Script e `response.md`; restart foi manual na T36 | Fechamento C08: reiniciar e verificar o agente no script |
| F-D06 | P1 | O `T34` prometia notificação por e-mail ou chat, mas o workflow só grava a mensagem na execução do Shuffle. Não há notificação externa. | `T34-response-workflow.md` e `docs/guides/response.md` | Fechamento C01: decidir entre notificação real e registro no Shuffle, e atualizar o escopo |
| F-D07 | P1 | A regra 100310 dispara em todo login bem-sucedido de `192.168.122.1`, inclusive do usuário `responder`; foram 84 alertas nível 12 em 24 h, todos legítimos. | Índice `wazuh-alerts-*`, `data.dstuser=responder` | Fechamento C01: separar o IP de teste, excluir o usuário de resposta ou baixar o nível |
| F-D08 | P1 | Os guias `attacks.md`, `response.md`, `suricata-wazuh.md`, `dashboards.md` e `install-docker.md` estão desatualizados: faltam 100301 e 100290, o filtro por `rule_id`, o dashboard `SOC: Projeto` e as versões atuais. | Conteúdo dos guias | Fechamento C03: revisão de conteúdo e links |
| F-D09 | P1 | O `README.md` e o `docs/README.md` não listam os diretórios `scripts/shuffle`, `scripts/wazuh`, `scripts/media`, `docs/slides.md` e `docs/reviews/`; a tabela de scripts está incompleta. | README e docs/README | C03 |
| F-D10 | P1 | O `AGENTS.md` diz que os guias são donos das portas publicadas e, na mesma seção, que a arquitetura é dona das portas. Também não lista `architecture.md`, `decisions.md`, `demo-script.md`, `faq.md` e `slides.md` como fontes. | AGENTS, seção Dono de cada informação | C03 |
| F-D11 | P1 | T05 e T07 compartilham `T05-create-vm.md`, contrariando a regra de um relatório por atividade. | Título e links do status | C02 |
| F-D12 | P1 | Não existe um resumo de acompanhamento por encontro com organização, evolução e papel individual, como o PDF pede. Os relatórios são por atividade. | `docs/reports/`, `docs/status.md` | C02 |
| F-D13 | P1 | O `docs/demo-guide.md` versionado está parado na semana 3; a versão de trabalho com o relatório do acompanhamento não está commitada. O clone limpo entrega um guia de evidências desatualizado. | `git status` e conteúdo do guia | Fechamento C03: decidir entre commitar a versão de trabalho ou reescrever o guia |
| F-D14 | P1 | Os números de malware divergem: 119 no replay da T41 e 45 no replay final da T54, por causa do restart do indexer; os slides e o FAQ usam 119 sem qualificar. | T41, T54, slides e FAQ | C07/C09: definir a medição canônica e qualificar o número |
| F-D15 | P2 | O `install-docker.md` registra Docker 29.5.1 e Compose 5.1.3; o ambiente atual está em 29.9.2 e 5.6.1. O guia é uma referência histórica, mas pode ser lido como estado atual. | Guia e `docker version` | Fechamento C03: nota de versão ou atualização |

## 6. Achados de código, configuração e operação

| ID | Severidade | Achado | Evidência | Correção proposta |
|---|---|---|---|---|
| F-C01 | P0 | A integração do Shuffle envia 100200 e 100201 (malware) para o mesmo workflow que executa `block-ssh`. No replay, o AR bloqueou `147.32.84.165`, um IP de C2, na porta SSH da vítima. A ação não corresponde ao alerta. | Log do AR e T54; `wazuh_manager.conf`; workflow | Fechamento C01: filtrar a integração para 100300/100301 ou separar o ramo por `rule_id` |
| F-C02 | P0 | A API de execuções do workflow retorna `{"success":false}`; a execução existe no índice `workflowexecution-000001` com `FINISHED` e os três nós em `SUCCESS`. A demo trata como aviso e depende do hydra. | Execução sintética `91e99744`; `/workflows/<id>/executions` | Fechamento C05: recriar/ajustar o workflow e verificar a API; documentar a consulta ao OpenSearch/UI como alternativa |
| F-C03 | P0 | O `import-workflow.sh` não verifica o status HTTP, não corrige o `source_id` do branch, não atualiza o `hook_url` do manager e pode registrar um hook com id vazio. | Script e D14 | F-C05 |
| F-C04 | P0 | O orborus pode ficar em "Another Orborus is already handling jobs" após um restart, porque o líder no backend tem UUID antigo. A ordem que funciona é subir o backend, esperar o login e subir o orborus, mas isso é manual. | Log do orborus; T46/T48 | Fechamento C06: healthcheck/ordem ou script de startup; testar cold start |
| F-C05 | P0 | O ambiente completo (Wazuh, Shuffle, dashboard, VM e Suricata) passa de 6 GB; no replay da T54 o indexer reiniciou e parte do feed não chegou ao índice. O teste final não foi limpo. | T54; `free`; `docker stats` | Fechamento C07: limites de memória, heaps, logging, envelope suportado e replay limpo |
| F-C06 | P1 | O `tenzir:main` não é fixado; o `extra_hosts: host.docker.internal` do manager ficou sem uso depois do webhook interno; não há healthchecks; os logs dos containers não têm rotação. | Compose e `docker inspect` | C07/C08: pinar, remover código morto, healthchecks e logging |
| F-C07 | P1 | O `block-ip.sh` aceita octetos fora de 0 a 255 na regex e deixa o erro do iptables vazar; o `setup-response-access.sh` tem a atribuição `VICTIM_SSH_KEY= victim_sudo_script` sinalizada pelo shellcheck; o `lib.sh` não tem shebang/diretiva de shell. | Teste `999.999.999.999`; shellcheck SC1007 e SC2148 | F-C08 |
| F-C08 | P1 | O `demo.sh` usa o id do workflow do JSON e o nome fixo do container do manager; se o banco do Shuffle for recriado, a consulta à API falha e o script só avisa. O `wazuh-simulation.sh` assume agente 001 e `.env` presente; o `import-dashboards.sh` não verifica o status HTTP. | Scripts | F-C08 |
| F-C09 | P1 | Dependências de host não estão documentadas: `jq`, `curl`, `ssh`, `ssh-keygen`, `base64`, `setsid`, `cloud-localds`, `virt-install`. O clone limpo pode falhar antes do compose. | `first-run.md`, scripts | C08/C03: lista de dependências e checagem no início |
| F-C10 | P1 | O agente da VM tem `ca_verification=no` para o AR custom; é uma decisão de laboratório, mas não há nota de risco nem alternativa de assinatura do script. | `setup-response-access.sh` e T36 | Fechamento C08: documentar o risco ou assinar o script |
| F-C11 | P1 | O workflow carrega a senha padrão do `wazuh-wui` no código versionado. É a credencial de laboratório do `.env.example`, mas é um segredo em texto no workflow. | `brute-force-response.json` | Fechamento C08: variável/segredo do Shuffle ou nota explícita de credencial de teste |
| F-C12 | P2 | O `create-victim-vm.sh` não verifica o hash da cloud image e depende de `cloud-localds`/`virt-install` sem checagem. | Script e `victim-vm.md` | C04/C08 |
| F-C13 | P2 | O `wazuh-simulation.sh` cria usuários e arquivos na VM sem verificar o estado anterior; é idempotente em parte, mas a limpeza depende do snapshot. | Script | F-C08 |

## 7. Verificação funcional

### Passou

| Verificação | Evidência |
|---|---|
| Wazuh manager, indexer e dashboard | Containers Up; indexer 200; dashboard 302 |
| Agente HIDS | `victim` Active |
| Regra 100300 (usuário válido) | `wazuh-logtest` nível 12 na quinta falha |
| Regra 100301 (usuário inexistente) | `wazuh-logtest` nível 12 na quinta falha |
| Regra 100290 (ruído) | `wazuh-logtest` nível 0 para `SURICATA` e 100200 nível 12 para `ET MALWARE` |
| Fluxo SOAR de brute force | Webhook sintético `198.51.100.60`; execução `FINISHED`; `blocked`; `affected: 001`; AR no log; 0 workers após a execução |
| Auto-limpeza do Shuffle | 0 containers de execução após o teste |
| Portas | Scan da VM: 1514, 1515 e 55000 abertas; 443, 3001, 3443, 5001, 9200 e 9201 fechadas |
| Dashboard custom | `SOC: Projeto` e as quatro visualizações no OpenSearch |
| Composes | `docker compose config -q` nos três diretórios |
| Links da documentação | 0 links relativos quebrados |

### Falhou ou ficou parcial

| Verificação | Evidência |
|---|---|
| SOAR para malware | AR bloqueou `147.32.84.165` na porta 22, ação sem sentido para um alerta de C2 |
| Regra 100310 | 84 alertas nível 12 em 24 h, todos do usuário `responder` |
| API de execuções do Shuffle | `{"success":false}` apesar da execução `FINISHED` no OpenSearch |
| Clone limpo completo | Só `compose config` e certificados; a subida não foi executada |
| Ordem do `first-run` | Wazuh antes da rede do libvirt; bind em `192.168.122.1` falha sem o IP |
| `create-victim-vm.sh` | `virsh net-define` falha quando a rede já existe |
| Replay completo da T54 | Indexer reiniciou; parte dos eventos não foi indexada |
| Tratamento de erro do `block-ip` | Octeto inválido vaza erro do iptables |
| Reboot do host (T46) | Não executado; a stack a frio foi medida, o host não |
| Vídeo (T51) | 3min18s, sem narração |
| Sala (T55) | Checklist e plano B registrados; validação física pendente |

### Veredito

O caminho principal do projeto funciona: HIDS, NIDS, SIEM, dashboard, SOAR de brute force, AR e auto-limpeza foram exercitados no ambiente atual. Não é possível afirmar que o projeto está "sem problemas e sem erros" hoje. Há falhas P0 que precisam de correção antes da apresentação: ordem do `first-run`/bind, importação do workflow do Shuffle, cold start do orborus, semântica da resposta de malware e estabilidade do replay completo. A evidência do clone limpo precisa ser refeita depois dessas correções.

## 8. Plano de fechamento (C01 a C09)

As atividades abaixo são a única fase nova proposta. Não acrescentam requisito ao slide; corrigem conformidade, reprodutibilidade, estabilidade e evidência das atividades já existentes. A T43 continua P1 e fora desta fase. Grafana continua opcional, sustentado pela figura da página 6.

| ID | Prioridade | Atividade | Pré-requisitos | Entregável e aceite |
|---|---|---|---|---|
| C01 | P0 | Corrigir a semântica da resposta e a regra 100310 | T26, T27, T34 | Filtrar ou separar 100200/100201 do `block-ssh`; impedir 100310 em logins do `responder`; decidir e registrar a notificação/evidência do T34; teste com malware e brute force |
| C02 | P0 | Fechar os relatórios semanais e a convenção por atividade | T53 | Relatório T07 próprio; resumo dos 10 encontros com organização, evolução e papel individual; status e docs/README atualizados |
| C03 | P1 | Corrigir a documentação e os donos da informação | T44, T53 | `AGENTS.md`, `README.md`, `docs/README.md`, `first-run.md`, `response.md`, `attacks.md`, `suricata-wazuh.md`, `dashboards.md`, `install-docker.md` e `demo-guide.md` consistentes; link check |
| C04 | P0 | Ordem de subida no clone limpo e idempotência da VM | T03, T05, T48, T49 | Rede/VM antes do Wazuh ou bind compatível; `create-victim-vm.sh` idempotente; clone limpo sobe e o agente fica Active |
| C05 | P0 | Importação idempotente do workflow do Shuffle | T20, T34 | `import-workflow.sh` corrige trigger, branch e `hook_url`, reinicia o manager e verifica uma execução; API ou consulta ao OpenSearch documentada |
| C06 | P0 | Cold start do Shuffle e líder do orborus | T18, T46 | Ordem/healthcheck/script que deixa o orborus pronto; execução sintética após cold start sem restart manual |
| C07 | P0 | Estabilidade do ambiente completo e limites | T18, T44, T54 | Limites de memória, heaps e logging; `tenzir` fixado ou removido; envelope suportado documentado; replay completo limpo |
| C08 | P1 | Tratamento de erros, idempotência e dependências | T33, T34, T39, T48 | Scripts com checagem de status, entradas validadas, restart do agente, dependências documentadas e shellcheck limpo |
| C09 | P0 | Teste de fumaça e fechamento das evidências | C01 a C08 | `scripts/checks/smoke.sh` e checklist final; T49 e T54 revalidados ou rebaixados; T46/T51/T55 com pendência explícita |

### O que fica fora

- T43 (Metasploit, P1): já está no roadmap como follow-up; não entra na fase C.
- Grafana (T32): opcional pela figura da página 6; não é correção.
- CI, lint de documentação e automação de release: qualidade desejável, mas não requisito do PDF; pode entrar depois da fase C.
- Vídeo narrado (T51) e validação da sala (T55): dependem de gravação e do local; ficam como pendências da apresentação, não desta fase.

## 9. Decisões abertas

1. **Notificação do SOAR:** o T34 prometia e-mail ou chat; a implementação grava no Shuffle. Implementar um webhook de chat ou aceitar o registro da execução como notificação, atualizando o escopo.
2. **Resposta a malware:** filtrar a integração para 100300/100301 ou manter 100200/100201 com um ramo que só registra, sem bloquear SSH.
3. **Regra 100310:** usar um IP de ataque dedicado, excluir o usuário `responder` ou reduzir o nível para informativo.
4. **Relatório semanal:** criar 10 arquivos de acompanhamento ou um índice único com os 3 bullets por encontro.
5. **Clone limpo:** subir a VM/rede antes do Wazuh ou manter o bind em `192.168.122.1` e exigir a rede ativa antes do compose.
6. **API de execuções do Shuffle:** corrigir o workflow/trigger ou adotar a UI/OpenSearch como evidência oficial.
7. **T49 e T54:** rebaixar para partial até o clone completo e o replay limpo, ou manter done com a lacuna registrada.

## 10. Ajuste do roadmap

Este documento é a base da fase de conformidade. O `ROADMAP.md` recebeu a seção 6.1 com C01 a C09, a nota da fase na seção 5 e a matriz sem requisito novo. O `docs/status.md` recebeu a seção da fase, com C01 a C09 pendentes. Nenhuma correção de código ou de guia foi aplicada nesta etapa.
