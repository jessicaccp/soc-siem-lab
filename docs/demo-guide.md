# Guia da demonstração

## Objetivo

Reunir o que o ambiente faz, com os números verificados, e as evidências visuais geradas, para o acompanhamento semanal e para o vídeo de 3 a 5 minutos (T51). O relatório abaixo é a base da apresentação do acompanhamento 1; o roteiro final da apresentação da disciplina é a T42.

## Relatório técnico: acompanhamento 1 (28/09/2026)

### Identificação

| Item | Valor |
|---|---|
| Disciplina | Tópicos Especiais em Segurança, PPGCC/UECE, prof. Rafael L. Gomes |
| Projeto | Ambiente SOC/SIEM open-source com detecção de ataques e resposta automática |
| Escopo | Individual, duas máquinas (máquina SOC e máquina vítima virtualizada) |
| Período coberto | 28/08/2026 a 28/09/2026 |
| Atividades | 23 de 56 concluídas, semanas 0 a 3 fechadas, nenhuma P0 em atraso |
| Camadas operacionais | HIDS, NIDS, SIEM, SOAR e dashboards |

### 1. Objetivo do ambiente

Cobrir as cinco camadas exigidas pela disciplina com software open-source: coleta de logs do sistema operacional (HIDS), inspeção de tráfego de rede (NIDS), gestão centralizada de eventos de host e de rede (SIEM), execução de resposta a incidentes (SOAR) e exibição dos eventos em painel. O ambiente detecta ataques contra a máquina vítima e encaminha os alertas críticos para um workflow de resposta, que hoje classifica a severidade e registra a ação executada.

### 2. Arquitetura

#### 2.1 Máquinas

| Item | Máquina SOC | Máquina vítima |
|---|---|---|
| Base | Host Linux em WSL2, com o navegador no Windows | VM KVM/libvirt, Ubuntu 22.04 LTS |
| Recursos | 7,6 GB de RAM no host | 2 vCPU, 2 GB de RAM, disco de 20 GB em overlay sobre cloud image |
| Rede | `192.168.122.1` na ponte `virbr0` | `192.168.122.50` fixo por reserva de DHCP, rede NAT isolada `192.168.122.0/24` |
| Software | Docker CE 29.5.1 com Compose 5.1.3 | Agente Wazuh, sshd com autenticação por senha, Apache |
| Firewall | Inativo (`firewalld`, `ufw`, `nftables` e `iptables` parados) | `ufw` não instalado |

A VM tem três pontos de retorno por snapshot: `clean-install` (imagem limpa), `agent-enrolled` (com o agente registrado) e `weak-services-configured` (com o Apache ativo). O retorno ao snapshot foi exercitado: a VM desligada, o revert, a subida e o agente de volta a `Active` sem intervenção.

Consumo de memória medido: o índice e o manager do Wazuh somam cerca de 2,4 GB, o dashboard 250 MB e o Shuffle mantém o heap do OpenSearch interno limitado a 1 GB.

#### 2.2 Camadas e serviços

| Camada | Solução | Versão | Função | Estado |
|---|---|---|---|---|
| HIDS | Agente Wazuh na vítima | 4.14.7 | Coleta do journald e integridade de arquivos | Agente `victim` (ID 001) `Active` |
| NIDS | Suricata em container | 7.0.17 | Inspeção da ponte do libvirt em modo live e replay de pcaps | 52.769 assinaturas habilitadas |
| SIEM | Wazuh manager | 4.14.7 | Recebe eventos de host e de rede, aplica regras e classifica a severidade | 41 shards ativos no índice |
| SOAR | Shuffle | 2.2.1 | Recebe o alerta por webhook, faz o parse e registra a resposta | Workflow ativo e testado |
| Dashboards | Wazuh dashboard | 4.14.7 | Exibição dos eventos, da integridade de arquivos e do resumo por severidade | Responde em HTTPS |

O Suricata roda com `network_mode: host` e as capacidades `NET_ADMIN`, `NET_RAW` e `SYS_NICE`, sem as quais não enxerga a interface e a detecção fica cega. O Shuffle roda no modo sem Docker Swarm, com os workers como containers comuns.

#### 2.3 Portas e acessos

| Porta | Serviço | Publicação | Uso |
|---|---|---|---|
| 443/tcp | Dashboard do Wazuh | `0.0.0.0` | Acesso pelo navegador |
| 3001/tcp | Interface do Shuffle | `0.0.0.0` | Acesso pelo navegador |
| 3443/tcp | Interface do Shuffle em HTTPS | `0.0.0.0` | Alternativa ao acesso anterior |
| 5001/tcp | API do Shuffle | `0.0.0.0` | Registro do workflow e chamada do webhook |
| 9201/tcp | OpenSearch interno do Shuffle | `0.0.0.0` | Uso interno do SOAR |
| 9200/tcp | Indexer do Wazuh | `127.0.0.1` | Uso interno, consultas de conferência |
| 55000/tcp | API do Wazuh manager | `0.0.0.0` | Consultas e integrações |
| 1514/tcp | Eventos dos agentes | `0.0.0.0` | Conexão do agente da vítima |
| 1515/tcp | Registro de agentes | `0.0.0.0` | Registro do agente |
| 514/udp | Syslog | `0.0.0.0` | Coleta por syslog |
| 22 e 80/tcp | sshd e Apache na vítima | `192.168.122.50` | Alvos dos cenários de ataque |
| Nenhuma | Suricata | Sem porta publicada | Não tem painel; grava os alertas em arquivo |

Credenciais em uso: no dashboard do Wazuh, `admin` com a senha padrão da imagem oficial, com troca prevista na etapa de hardening; no Shuffle, o usuário e a senha definidos por variáveis de ambiente do compose; na vítima, o usuário `victim` com senha fraca criada pelo cloud-init, em rede isolada.

#### 2.4 Fluxo de dados

1. O agente dentro da VM envia os eventos do sistema operacional ao manager do Wazuh na porta 1514, pela ponte do libvirt.
2. O Suricata inspeciona o tráfego que passa pela ponte, incluindo os ataques originados no próprio host SOC, e grava os alertas.
3. O Wazuh lê os alertas de rede e os trata como eventos de host, no mesmo índice.
4. As regras do Wazuh classificam cada evento em um nível de severidade.
5. O alerta de nível 12 ou mais é encaminhado ao webhook do Shuffle pela integração do manager.
6. O workflow do Shuffle faz o parse dos campos, decide pelo nível e registra a resposta; o histórico fica no dashboard.

### 3. Execução por etapa

| Semana | Datas | Atividades | Entregue |
|---|---|---|---|
| 0 | 28/08 a 13/09 | T01, T02 | Plano com 56 atividades, prioridades P0/P1, pré-requisitos e critério de aceite por semana, 10 decisões de arquitetura justificadas e a matriz que liga cada requisito da disciplina às atividades |
| 1 | 13 e 14/09 | T03, T04, T06, T11 | Docker CE validado, estrutura do repositório, Wazuh single-node no ar com o dashboard respondendo e 186 alertas indexados |
| 2 | 15 a 21/09 | T05, T07, T08, T09, T10, T12, T13, T14, T15, T16, T17 | VM vítima criada com o agente `Active`, Suricata em modo live e por replay, alertas de rede no mesmo painel dos de host |
| 3 | 26/09 | T18, T19, T20, T21, T22, T23 | Shuffle no ar, superfície de ataque da vítima configurada, workflow de resposta criado e integração do Wazuh por webhook validada |

### 4. Detecção

#### 4.1 Eventos de host

O agente coleta o journald e o syscheck (integridade de arquivos). Um arquivo de teste criado e removido em `/etc` apareceu no painel como `added` e `deleted`. Os eventos de autenticação geram as regras de fábrica da família sshd: a regra 5760 registra a falha de autenticação no nível 5 e a 5763 consolida o brute force no nível 10. Nenhum decoder ou regra própria foi necessária para os eventos de host.

#### 4.2 Alertas de rede

O Wazuh usa o decoder JSON nativo para os alertas do Suricata: os campos do arquivo entram no evento decodificado sem configuração adicional e ficam disponíveis para as regras, entre eles assinatura, categoria, severidade do Suricata, IPs de origem e destino, porta e protocolo.

O Suricata grava dois arquivos: `eve.json`, com alertas e logs de transação, e `eve-alerts.json`, só com alertas. O Wazuh lê o segundo.

| Regra | Nível | Corresponde a |
|---|---|---|
| 86601 (base do ruleset) | 3 | Todo alerta do Suricata, sem distinção |
| 100200 | 12 | Assinatura iniciada por `ET MALWARE` ou `ET TROJAN` |
| 100201 | 12 | Categoria "A Network Trojan was detected" |
| 100210 | 6 | Assinatura iniciada por `ET SCAN` |
| 100211 | 6 | Categoria "Detection of a Network Scan" |
| 100212 | 6 | Categoria "Attempted Information Leak" |

As regras próprias usam `type="pcre2"`, porque a sintaxe padrão dos campos não aceita alternância.

### 5. Resposta automática

O manager encaminha ao webhook do Shuffle os alertas de nível 12 ou mais, em formato JSON, pelo bloco de integração do arquivo de configuração. O destino é a porta 3001 publicada na máquina SOC. A integração carregou sem erro, o que ficou registrado no log do manager.

O workflow `brute-force-response` tem três nós:

| Nó | Tipo | Papel |
|---|---|---|
| `Webhook` | Trigger do tipo WEBHOOK | Recebe o alerta do Wazuh |
| `parse_alert` | Shuffle Tools, `execute_python` | Lê o objeto inteiro do alerta e extrai id da regra, nível, descrição, IP de origem e agente |
| `log_response` | Shuffle Tools, `repeat_back_to_me` | Registra a resposta no histórico da execução |

O IP de origem é lido do campo de alertas de agente ou do campo de alertas do Suricata, o que cobre as duas origens sem alterar o workflow. O ramo entre o parse e o registro tem a condição de nível maior que 11, então a resposta só é registrada a partir do nível 12.

Há duas camadas de filtro de severidade: a integração do Wazuh não envia nada abaixo do nível 12, e a condição do ramo barra o que chegar por outro caminho. Os dois comportamentos foram verificados: com um alerta de nível 12 os dois nós fecham em `SUCCESS`; com um alerta de nível 5, o nó de registro fecha em `SKIPPED`.

A integração não encaminha o brute force: a regra 5763 fica no nível 10, abaixo do limiar de 12. Melhorar essa cobertura é uma decisão em aberto.

### 6. Resultados verificados

| Métrica | Valor |
|---|---|
| Alertas de rede indexados na rodada de validação (21/09) | 46.161, sendo 31.749 de varredura no nível 6, 14.292 na regra base no nível 3 e 120 de código malicioso no nível 12 |
| Replay do pcap do neris | 323.154 pacotes, 4.146 alertas, 22 assinaturas distintas |
| Replay do pcap do rbot | 495.056 pacotes, 42.021 alertas, 19 assinaturas distintas |
| Detecção ao vivo validada | Regra 100210, nível 6, a partir de tráfego real da vítima |
| Alertas do primeiro boot do Wazuh | 186 documentos no índice |
| Estado do cluster do índice | `green`, 1 nó, 41 shards ativos, nenhum shard sem alocação |
| Execuções do workflow | 100 no histórico na data dos testes; no teste com alerta real de nível 12, 16 execuções com os dois nós em `SUCCESS` |

### 7. Problemas encontrados e solução

| Problema | Causa | Solução |
|---|---|---|
| O decoder do Wazuh recusava eventos do Suricata, com 1.634 mensagens de excesso de campos, e o arquivo de eventos brutos chegou a 125 MB | Os eventos de estatística e de fluxo carregam centenas de campos e não são úteis ao SIEM | O Suricata passou a gravar um segundo arquivo, só com alertas, que é o que o Wazuh lê; o arquivo de eventos brutos caiu para 8,8 MB |
| O primeiro teste de detecção ao vivo não gerou alerta | A assinatura de varredura de SSH exige cinco conexões da mesma origem em 120 segundos | O teste passou a enviar doze conexões |
| Nenhuma execução saía da fila do Shuffle | O arquivo oficial cria os workers como serviços de Docker Swarm, que não existe no host | Os workers passaram a rodar como containers comuns; depois de recriar o orquestrador, a fila fica parada cerca de 90 segundos até a troca de líder |
| O nó de parse do workflow terminava com sucesso e com o campo vazio | O campo referenciado não existia no payload e a referência devolvia vazio sem erro | O nó passou a ler o objeto inteiro do alerta e montar os campos em Python, o que torna o erro visível |
| A criação da VM falhou ao abrir o disco | O QEMU dos domínios de sistema roda como usuário próprio e não atravessa o diretório pessoal | Permissões de leitura e escrita no diretório pessoal, no diretório de imagens e no dispositivo de virtualização |
| A rede do libvirt desapareceu depois de reiniciar o WSL2 | O estado do libvirt não persiste no reinício, e a interface da ponte pode ficar órfã | Rede configurada com autostart e, no caso da ponte órfã, remoção da interface e nova subida da rede |
| A cada importação do workflow aparecia uma cópia nova | O método de criação sempre cria um workflow novo, com identificador novo | A importação passou a atualizar o workflow existente, e as cópias foram removidas |

### 8. Limitações e pendências

- O SOAR não bloqueia o IP atacante: recebe o alerta crítico, classifica e registra a resposta. A ação de bloqueio entra na semana 6, junto com a definição sobre usar ou não a resposta ativa do próprio Wazuh.
- O brute force de SSH não aciona o SOAR, porque a regra fica no nível 10 e o limiar da integração é 12. A decisão é elevar o nível da regra de brute force ou reduzir o limiar da integração.
- O host não tem as ferramentas de ataque instaladas (varredura de portas e quebra de senha por força bruta). A demonstração de ataque ao vivo usa o envio de conexões por script enquanto isso não for resolvido.
- As portas estão publicadas em todas as interfaces e não há firewall ativo. Restringir a origem à rede do laboratório e definir retenção para os índices de alerta são pendências de hardening da semana 8.
- O dashboard usa a senha padrão da imagem. A troca está prevista antes de qualquer exposição fora da rede local.
- Os painéis extras e o teste com uma ferramenta de exploração são aprofundamentos opcionais, executados apenas se as semanas de prioridade alta fecharem em dia.
- A captura de prints e de vídeo depende do ambiente no ar: containers do Wazuh, do Suricata e do Shuffle, VM vítima ligada com o agente e a ponte do libvirt ativa.

### 9. Próximos passos

| Semana | Foco |
|---|---|
| 4 | Ataques reais contra a vítima, conferência das regras de fábrica e criação das regras próprias de brute force, de lista de IPs e de elevação de malware |
| 5 | Configuração dos painéis nativos e das visualizações próprias |
| 6 | Bloqueio automático do IP atacante no workflow, resposta ativa e teste do cenário completo de resposta |
| 7 | Cenário end-to-end reproduzível, análise de ruído e ajuste das regras |
| 8 | Documentação da arquitetura final, testes de resiliência a reboot e redução da exposição da stack |
| 9 e 10 | Ensaio, vídeo de 3 a 5 minutos, preparação dos slides e da arguição |

### 10. Operação: subida e verificação

```bash
# Máquina vítima
virsh -c qemu:///system start victim
# se a rede falhar por interface já em uso:
#   sudo ip link delete virbr0
#   virsh -c qemu:///system net-start default && virsh -c qemu:///system start victim

# Stack do Wazuh (manager, indexer e dashboard)
cd configs/wazuh && docker compose up -d

# Suricata
cd configs/suricata && docker compose up -d

# Shuffle
cd configs/shuffle && docker compose up -d
```

Verificação:

```bash
virsh -c qemu:///system list                                  # victim running
nc -z 192.168.122.50 22 && nc -z 192.168.122.50 80           # sshd e Apache
docker exec wazuh-wazuh.manager-1 /var/ossec/bin/agent_control -l   # victim Active
curl -sk -o /dev/null -w "%{http_code}\n" https://localhost/        # 302, dashboard
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:3001      # 200, Shuffle
curl -sk -u admin:SecretPassword https://localhost:9200/_cluster/health   # status green
```

### 11. Sequência da demonstração

1. **Agente e stack.** Conferir o agente `victim` como `Active` no manager e o resumo do painel com os agentes conectados e a contagem por severidade. Período do painel ajustado para os últimos 15 minutos, para que apenas os eventos gerados ao vivo apareçam.
2. **Detecção de host.** Errar a senha seis vezes no acesso SSH à vítima (`ssh -o PreferredAuthentications=password victim@192.168.122.50`). Resultado esperado: falha de autenticação no nível 5 e brute force no nível 10, no mesmo painel, sem que o SOAR seja acionado.
3. **Detecção de rede.** Disparar do host, a partir da vítima, conexões para portas 22 de endereços reservados: `ssh victim@192.168.122.50 'for i in $(seq 21 32); do timeout 1 bash -c "echo > /dev/tcp/203.0.113.$i/22"; done'`. Resultado esperado: alerta de varredura com assinatura `ET SCAN` na regra 100210, nível 6, com origem, destino e porta no texto. Os endereços não respondem, mas as conexões passam pela ponte e são inspecionadas.
4. **Volume por replay.** Executar o replay do pcap público do neris e conferir a entrada dos alertas no painel:

```bash
docker exec suricata mkdir -p /var/log/suricata/replay
docker exec suricata rm -f /var/log/suricata/replay/eve-alerts.json
docker exec suricata suricata -r /pcaps/botnet-capture-20110810-neris.pcap \
  -l /var/log/suricata/replay -k none \
  --set vars.address-groups.HOME_NET=147.32.84.0/24
```

Resultado esperado: 4.146 alertas no painel, 120 deles de código malicioso no nível 12.

5. **Resposta automática.** Os alertas de nível 12 do passo anterior acionaram a integração e geraram execuções. Na interface do Shuffle, abrir o workflow `brute-force-response` e conferir uma execução com os dois nós em `SUCCESS` e o IP de origem preenchido. Alternativa determinística, sem depender do replay:

```bash
curl -s -X POST http://localhost:3001/api/v1/hooks/webhook_48805230-a71c-5b84-8668-e8b290e19ea3 \
  -H 'Content-Type: application/json' \
  -d '{"severity":3,"title":"sshd: brute force","rule_id":"5763",
       "all_fields":{"rule":{"id":"5763","level":12},"agent":{"name":"victim"},
       "data":{"srcip":"192.168.122.1"}}}'
```

Resultado esperado: execução nova com o parse e o registro em `SUCCESS`. Com um payload de nível baixo, o registro fica em `SKIPPED`.

6. **Evidências gravadas.** Se o ambiente não responder, a mesma sequência está nos prints e nos vídeos listados abaixo.

## Prints (versionados)

| Arquivo | O que mostra |
|---|---|
| `week-02/01-painel-visao-geral.png` | Resumo do painel: agentes conectados e contagem por severidade |
| `week-02/02-fim-eventos.png` | Integridade de arquivos: o arquivo de teste em `/etc` apareceu como `added` e `deleted` |
| `week-02/03-hids-agente.png` | Eventos do agente da vítima: falhas de autenticação SSH e sessões PAM |
| `week-02/04-nids-alertas.png` | Alertas do Suricata no índice, com nível, descrição, IPs de origem e destino e porta |
| `week-02/05-nids-malware.png` | Só os alertas de malware (regra 100200, nível 12), com assinatura ET e categoria |
| `week-02/06-nids-live.png` | Alertas vindos da captura live, gerados por ataque na ponte |
| `week-02/07-arquitetura.png` | Diagrama das camadas, das duas máquinas, das portas e do fluxo de dados |
| `week-03/01-shuffle-workflows.png` | Lista de workflows do Shuffle com o `brute-force-response` registrado |
| `week-03/02-shuffle-login.png` | Tela de login local do Shuffle |
| `week-03/03-shuffle-execucao.png` | Execução disparada por alerta de malware: payload recebido e os dois nós em `SUCCESS` |
| `week-03/04-shuffle-workflow.png` | Editor do workflow, com o trigger de webhook, o parse e o nó de registro |

## Vídeos (fora do git, por tamanho)

| Arquivo | Duração | O que mostra |
|---|---|---|
| `live-alert.mp4` | 38 s | Ataque ao vivo a partir da VM vítima (16 SYNs para portas 22) e o alerta `ET SCAN` aparecendo no painel pela regra 100210, nível 6 |
| `replay-pcap.mp4` | 40 s | Replay do pcap malicioso do neris e 4.146 alertas entrando no painel |
| `hids-auth.mp4` | 30 s | Quatro logins com senha errada na vítima e o Wazuh gerando a falha de autenticação (5760, nível 5) e o brute force (5763, nível 10) |

Os vídeos ficam em `assets/media/`, que não é versionado. Os cortes começam depois da autenticação no painel, então nenhum deles mostra credencial.

## Roteiro de três minutos (script do vídeo, T51)

1. **Contexto** (print 07): as cinco camadas, as duas máquinas e o fluxo de dados.
2. **HIDS** (print 01 e vídeo `hids-auth`): agente `Active`, falha de autenticação e brute force detectados na vítima.
3. **NIDS e SIEM** (vídeo `live-alert` e print 05): ataque na ponte, detecção por assinatura e alerta de malware no nível 12 no mesmo painel dos eventos de host.
4. **Volume e reprodutibilidade** (vídeo `replay-pcap` e print 04): o replay de um pcap público alimentando o painel com milhares de alertas.
5. **Fechamento**: o SOAR está no ar, com webhook, ramo por severidade e registro da resposta; o bloqueio automático do IP atinge a T33 a T38, na semana 6.

## Como regerar as evidências

```bash
# prints do painel (assets/prints/week-02)
node scripts/media/capture-stills.js

# prints do Shuffle (assets/prints/week-03)
PW_CORE=<modulo playwright-core> CHROMIUM=<chromium do playwright> \
  WORKFLOW_ID=<id> EXECUTION_ID=<id> node scripts/media/capture-shuffle.js

# vídeos (assets/media), um por cenário
node scripts/media/capture-video.js live /tmp/videos/live-alert.webm
node scripts/media/capture-video.js replay /tmp/videos/replay-pcap.webm
node scripts/media/capture-video.js hids /tmp/videos/hids-auth.webm
scripts/media/render.sh /tmp/videos assets/media
```

Dependências: Node com `playwright-core` e o Chromium do Playwright, e um ffmpeg com libx264 e libass (o build estático de `johnvansickle.com/ffmpeg` serve). Os scripts leem `PW_CORE`, `CHROMIUM`, `DASHBOARD_URL`, `DASHBOARD_USER`, `DASHBOARD_PASSWORD` e `VICTIM_ADDRESS` do ambiente; o do Shuffle lê ainda `SHUFFLE_URL`, `SHUFFLE_USER`, `SHUFFLE_PASSWORD`, `WORKFLOW_ID` e `EXECUTION_ID`, e o login usa os campos `#emailfield` e `#outlined-password-input`. Os cortes de tempo em `render.sh` são os da gravação usada aqui; uma gravação nova pode precisar de ajuste, porque o tempo de carga do painel varia.

## Notas

- Os números que aparecem nos prints são do momento da captura. A rodada de validação de 21/09/2026 fechou com 46.161 alertas do Suricata, 120 deles de nível 12.
- O diagrama da arquitetura foi desenhado em Mermaid e renderizado em PNG; o arquivo final da T44 deve substituí-lo quando a arquitetura estiver fechada.
- Cada cenário de vídeo depende do ambiente no ar: containers do Wazuh e do Suricata, VM vítima com o agente, e a ponte `virbr0` ativa.
