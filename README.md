# SOC/SIEM Open-Source

Projeto da disciplina Tópicos Especiais em Segurança (PPGCC/UECE, prof. Rafael L. Gomes): ambiente SOC/SIEM open-source que detecta ataques e executa resposta automática.

## Status

Painel das 56 atividades, com o status e o link de cada relatório, em [`docs/status.md`](docs/status.md).

## Visão geral

| Camada | Solução | Função |
|---|---|---|
| HIDS | Wazuh agent | Coleta de logs do SO na máquina vítima |
| NIDS | Suricata | Inspeção de tráfego e geração de alertas |
| SIEM | Wazuh manager | Gestão de eventos de host e rede |
| SOAR | Shuffle | Execução de respostas automáticas |
| Dashboards | Wazuh dashboard | Exibição de eventos |

A máquina SOC roda a stack em Docker Compose e a máquina vítima é uma VM Linux monitorada. Arquitetura final, portas e fluxo em [`docs/architecture.md`](docs/architecture.md); decisões e cronograma em [`ROADMAP.md`](ROADMAP.md).

## Como subir

Ordem de subida do ambiente completo, do host ao SOAR, em [`docs/guides/first-run.md`](docs/guides/first-run.md). O resumo de cada peça fica abaixo.

A máquina SOC precisa de `curl`, `jq`, `openssh-client`, `ssh-keygen`, `base64`, `setsid`, `cloud-localds` e `virt-install`, além do Docker CE. A rede do libvirt e a VM vêm antes da stack do Wazuh, porque o manager publica 1514, 1515 e 55000 em `192.168.122.1`.

A stack da máquina SOC fica em `configs/wazuh/`:

```bash
cd configs/wazuh
cp .env.example .env
docker compose -f generate-indexer-certs.yml run --rm generator
docker compose up -d
```

Dashboard em `https://localhost`. Procedimento completo, portas e verificação em [`docs/guides/start-wazuh-stack.md`](docs/guides/start-wazuh-stack.md).

A máquina SOC precisa de Docker CE com o plugin Compose (instalação e versões validadas em [`docs/guides/install-docker.md`](docs/guides/install-docker.md)). A VM vítima, com o agente Wazuh, é criada pelo guia [`docs/guides/victim-vm.md`](docs/guides/victim-vm.md).

A vigilância de rede (Suricata) sobe separada, a partir de `configs/suricata/`: procedimento em [`docs/guides/start-suricata.md`](docs/guides/start-suricata.md), teste das regras com pcaps públicos em [`docs/guides/replay-pcap.md`](docs/guides/replay-pcap.md) e envio dos alertas para o Wazuh em [`docs/guides/suricata-wazuh.md`](docs/guides/suricata-wazuh.md).

A orquestração de resposta (Shuffle) também sobe separada, a partir de `configs/shuffle/`, com procedimento e verificação em [`docs/guides/start-shuffle.md`](docs/guides/start-shuffle.md). O bloqueio automático do IP atacante, com o Active Response e o nó do workflow, está em [`docs/guides/response.md`](docs/guides/response.md).

## Documentação

Índice e convenções dos documentos em [`docs/README.md`](docs/README.md). O que editar, onde cada informação mora e como contribuir: [`AGENTS.md`](AGENTS.md).

## Repositório

| Pasta | Conteúdo |
|---|---|
| `ROADMAP.md` | Plano: decisões, arquitetura, atividades por semana, riscos |
| `docs/` | Painel de status, relatórios, guias, decisões, arquitetura, revisão e perguntas em aberto |
| `configs/` | Configurações por serviço: `suricata/`, `wazuh/` (inclui dashboards), `shuffle/` |
| `scripts/` | `vm/`, `attacks/`, `demo/`, `shuffle/`, `wazuh/`, `checks/` e `media/` |
| `assets/` | prints em `assets/prints/` (versionados) e artefatos grandes (pcaps, vídeo) fora do git |
