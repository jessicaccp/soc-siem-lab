---
marp: true
theme: default
paginate: true
size: 16:9
---

<style>
section { font-size: 28px; padding-top: 80px; }
h1 { font-size: 44px; border-bottom: none; margin-bottom: 0.8em; }
h2 { font-size: 34px; }
table { font-size: 24px; }
</style>

# SOC/SIEM open-source

## Detecção e resposta automática a ataques

Tópicos Especiais em Segurança, PPGCC/UECE
Jessica Patricio
Dezembro de 2026

---

# Problema

- Ambiente SOC com as cinco camadas exigidas: HIDS, NIDS, SIEM, SOAR e dashboards.
- Ferramentas abertas, duas máquinas, projeto individual.
- O que precisa funcionar: detectar um ataque real e responder sem intervenção.

---

# Arquitetura

| Máquina SOC (WSL2) | Vítima (VM KVM) |
|---|---|
| Wazuh manager, indexer e dashboard | Agente Wazuh |
| Suricata na `virbr0` | sshd com senha e Apache |
| Shuffle (SOAR) | Conta de resposta com chave |

Rede isolada do libvirt: `192.168.122.0/24`.
Ataques saem da SOC e são vistos pelo Suricata.

---

# Fluxo de dados

1. Agente envia eventos de SO ao manager na 1514.
2. Suricata inspeciona a ponte e grava o `eve-alerts.json`.
3. Wazuh aplica decoder e regras de host e de rede.
4. Regra 100300 ou 100301 encaminha o alerta ao Shuffle.
5. Workflow faz o parse e chama a API do Wazuh.
6. Active Response bloqueia `tcp/22` por 180 s.

---

# Decisões

- Wazuh cobre HIDS, SIEM e dashboards em um serviço.
- Suricata entrega alertas nativos e replay de pcap.
- Shuffle é a camada de orquestração, com workflow visual.
- Resposta em duas camadas (D11): o Active Response executa no endpoint; o Shuffle decide e registra.
- O bloqueio é só de SSH, para o agente continuar conectado.

---

# Detecção

| Regra | Nível | Quando |
|---|---|---|
| 100300 | 12 | 5 falhas de SSH do mesmo IP em 5 min |
| 100301 | 12 | 5 falhas com usuário inexistente |
| 100200 | 12 | assinatura ET MALWARE do Suricata |
| 100290 | 0 | descarta ruído interno do Suricata |
| 100310 | 12 | login de IP na lista de indicadores |

---

# Resposta

- Alerta de nível 12 chega ao webhook do Shuffle.
- Workflow: `parse_alert` -> `run_active_response` -> `log_response`.
- O nó de resposta chama a API do Wazuh e dispara o `block-ssh`.
- A regra 100300 também dispara o AR nativamente, como fallback.
- O bloqueio expira em 180 s e a vítima volta ao normal.

---

# Demonstração

- `scripts/demo/demo.sh`: hydra lento, detecção, bloqueio e resumo.
- Ataque de 90 s; hydra interrompido sem encontrar a senha.
- Do início do ataque ao bloqueio: cerca de 18 s.
- Duas execuções seguidas sem falha.
- Vídeo de reserva: `assets/demo.mp4` (3min18s).

---

# Resultados

- Replay do pcap: 4.146 alertas antes, 1.058 depois dos ajustes.
- Redução de 74,5% no ruído, mantendo 119 alertas de malware.
- Ataque real interrompido em 18 s.
- Bloqueio de `tcp/22` por 180 s, com o agente conectado.
- Painel `SOC: Projeto` com severidade, IPs, agentes e linha do tempo.

---

# Lições e evolução

- O recurso mais apertado é a memória: heap do Shuffle em 512 MB e auto-limpeza dos workers.
- O trigger do Shuffle muda ao recriar o banco; a importação precisa ser idempotente.
- Próximos passos: Grafana, Metasploit e retenção de índices.
- A configuração está versionada; o clone limpo passou em configuração e certificados, com a subida completa da VM/agente como pendência da T49.
