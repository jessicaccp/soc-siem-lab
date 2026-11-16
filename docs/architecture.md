# Arquitetura final

Documento dono do diagrama, das portas publicadas e do fluxo de dados (T44). As decisões de projeto ficam no `ROADMAP.md` (D1 a D10) e no `docs/decisions.md` (D11 a D14); os procedimentos ficam em `docs/guides/`.

## Máquinas

| Item | Máquina SOC | Vítima |
|---|---|---|
| Base | Host Linux em WSL2, Ubuntu 22.04.5, com o navegador no Windows | VM KVM/libvirt, Ubuntu 22.04.5 |
| Recursos | 7,6 GB de RAM, 8 vCPU | 2 vCPU, 2 GB de RAM (1,5 GB via balloon quando o host aperta), disco de 20 GB |
| Rede | `192.168.122.1` na ponte `virbr0` | `192.168.122.50` fixo por DHCP, rede isolada `192.168.122.0/24` |
| Papel | Containers de HIDS/SIEM, NIDS, SOAR e dashboards | Alvo dos ataques; agente Wazuh, sshd com senha e Apache |
| Docker | Docker CE 29.9.2, Compose v5.6.1 | não usa Docker |

## Componentes

| Camada | Solução | Versão | Container |
|---|---|---|---|
| HIDS | Agente Wazuh na vítima | 4.14.7 | serviço `wazuh-agent` na VM |
| NIDS | Suricata | 7.0.17 | `suricata`, `network_mode: host` na `virbr0` |
| SIEM | Wazuh manager | 4.14.7 | `wazuh-wazuh.manager-1` |
| SIEM (índice) | Wazuh indexer (OpenSearch) | 4.14.7 | `wazuh-wazuh.indexer-1` |
| Dashboards | Wazuh dashboard (OpenSearch Dashboards 2.19.5) | 4.14.7 | `wazuh-wazuh.dashboard-1` |
| SOAR | Shuffle | 2.2.1 | `shuffle-frontend`, `shuffle-backend`, `shuffle-orborus`, `shuffle-opensearch`, `tenzir-node` |

## Diagrama

```
  Host WSL2 (máquina SOC)                          VM KVM (vítima)
  +-------------------------------------+          +---------------------------+
  | Docker Compose                      |          | wazuh-agent               |
  |  Wazuh manager + indexer            |<--1514---+ sshd (senha) + Apache     |
  |  Wazuh dashboard (443)              |          | responder (chave, AR)     |
  |  Suricata (host, virbr0)            |          +---------------------------+
  |  Shuffle (3001/5001/9201)           |                    ^
  +------------------+------------------+                    |
                     | ataques (nmap, hydra) pela virbr0      |
                     +---------------------------------------+
```

## Fluxo de dados

1. O agente Wazuh dentro da VM envia eventos de SO ao manager pela porta 1514, na rede do libvirt.
2. O Suricata, com `network_mode: host`, inspeciona a `virbr0` e o tráfego do host, incluindo os ataques que saem da máquina SOC; grava os alertas em `eve-alerts.json`.
3. O manager lê o `eve-alerts.json` e aplica o decoder JSON e as regras de rede.
4. As regras do Wazuh classificam os eventos de host e de rede; as custom estão em `local_rules.xml` e `suricata_rules.xml`.
5. Alertas de nível 12 das regras 100200, 100201, 100300 e 100301 são enviados ao webhook do Shuffle pela integração.
6. O workflow do Shuffle faz o parse, chama a API do Wazuh e registra o resultado; o comando `!block-ssh` dispara o Active Response no agente.
7. O `block-ssh` bloqueia `tcp/22` do IP de origem por 180 s, agenda a própria remoção e mantém a conexão do agente (porta 1514) viva. A regra também é disparada nativamente pelo Wazuh para 100300 e 100301, como fallback.
8. Todo o histórico fica no índice `wazuh-alerts-*`, visível no dashboard `SOC: Projeto` e nas visões nativas.

## Portas publicadas

Estado após o hardening da T48.

| Porta | Serviço | Publicação no host | Origem que precisa | Uso |
|---|---|---|---|---|
| 1514/tcp | Wazuh manager, eventos de agentes | `192.168.122.1` | VM vítima | agente envia eventos |
| 1515/tcp | Wazuh manager, enrollment | `192.168.122.1` | VM vítima | registro do agente |
| 55000/tcp | Wazuh API | `192.168.122.1` | Shuffle e administração | disparo do AR, consultas |
| 443/tcp | Wazuh dashboard | `127.0.0.1` | navegador (Windows/WSL2) | painel |
| 9200/tcp | Wazuh indexer | `127.0.0.1` | interno | consultas e integrações |
| 3001/tcp | Shuffle frontend (HTTP) | `127.0.0.1` | navegador | UI |
| 3443/tcp | Shuffle frontend (HTTPS) | `127.0.0.1` | navegador | UI (opcional) |
| 5001/tcp | Shuffle backend | `127.0.0.1` | navegador | API |
| 9201/tcp | Shuffle OpenSearch | `127.0.0.1` | interno | banco do Shuffle |
| 22/tcp | sshd da vítima | na VM | máquina SOC | administração e ataques |
| 80/tcp | Apache da vítima | na VM | máquina SOC | superfície frágil da demo |
| 22/tcp (bloqueio) | AR `block-ssh` | na VM | nenhuma | bloqueia o atacante por 180 s |

O Suricata não publica portas: usa a rede do host e captura na `virbr0`. A porta 514/udp do syslog foi removida, porque o projeto não a usa.

O webhook do Wazuh para o Shuffle não passa por porta publicada: o frontend do Shuffle entra na rede `wazuh_default` e o manager chama `http://shuffle-frontend/api/v1/hooks/webhook_<id>`. A publicação 3001/5001 existe só para o navegador, no loopback.

## Credenciais de teste

Sem segredos reais; trocar antes de expor o ambiente fora do laboratório.

| Uso | Usuário | Senha/chave |
|---|---|---|
| Dashboard e indexer do Wazuh | `admin` | `SecretPassword` (padrão de `configs/wazuh/.env`) |
| API do Wazuh | `wazuh-wui` | `MyS3cr37P450r.*-` (padrão de `configs/wazuh/.env.example`) |
| VM vítima | `victim` | `victim123` (definida no cloud-init da T05) |
| Conta de resposta | `responder` | chave `~/.ssh/victim_demo`, sem senha |
| Shuffle | `admin` | `SHUFFLE_DEFAULT_PASSWORD` do `configs/shuffle/.env` |

## Resiliência

- Todos os serviços usam `restart: unless-stopped` no compose; a VM e o agente sobem no boot.
- O Wazuh manager, o indexer e o dashboard guardam dados em volumes Docker; o Shuffle usa `configs/shuffle/shuffle-database/` (fora do git).
- O volume do Wazuh e o banco do Shuffle não vão ao repositório; a receita e as versões vão.
- O T46 mede a volta da stack e o T47 o reboot da VM; o resultado fica nos relatórios.

## Envelope de execução

O host tem 7,6 GB e o ambiente completo não cabe com folga para todos os cenários ao mesmo tempo. O envelope validado:

| Cenário | Serviços | Memória aproximada | Observação |
|---|---|---|---|
| Demo de resposta | Wazuh (manager, indexer, dashboard), Shuffle (5), VM | 5 a 6 GB | Suricata e Tenzir parados; a demo usa o AR e o dashboard |
| Replay do Suricata | Wazuh manager e indexer, Suricata | 3 a 4 GB | Shuffle, dashboard e Tenzir parados; o replay de 4 mil alertas não deve competir com o Shuffle |
| Checagem completa | Todos | 6,5 a 7 GB | Curta; o indexer pode reiniciar se o replay rodar junto; usar só para smoke |

A subida do Shuffle usa `scripts/shuffle/start-stack.sh`: OpenSearch, backend, login, frontend, Tenzir e orborus, nessa ordem. O `scripts/shuffle/import-workflow.sh` alinha usuário, organização, trigger e branch, atualiza o hook do Wazuh e valida uma execução. O compose tem limites de memória, logging com rotação de 10 MB por arquivo e o Tenzir fixado por digest.

## Decisões e guias

- Arquitetura e escolhas iniciais: `ROADMAP.md`, seção 2 (D1 a D10).
- Decisões novas: `docs/decisions.md` (D11 a D14).
- Subida: `docs/guides/first-run.md` e os guias por peça.
- Resposta automática: `docs/guides/response.md`.
- Dashboards: `docs/guides/dashboards.md`.
