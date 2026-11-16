# Perguntas em aberto

Registro de tudo que ainda não está decidido ou documentado no projeto. Perguntas resolvidas são movidas para `docs/decisions.md` (criado na T35) e, quando necessário, refletidas no `ROADMAP.md` (edição mínima, só para mudanças fortes).

## Em aberto

- O dashboard e o Shuffle ficaram publicados em `127.0.0.1` (T48). O acesso por `localhost` funciona no WSL2; confirmar no navegador do Windows, pelo encaminhamento de porta do WSL2, na T55.
- Os índices de alertas do Wazuh não têm política de retenção e crescem com os replays e com os ataques de teste (o índice de 21/09 ficou com 46,2 mil alertas e 28,7 MB). A semana de hardening passou sem essa decisão; decidir até a apresentação (T55) se entra uma política de retenção (ISM) ou se a limpeza segue manual, com `DELETE wazuh-alerts-4.x-<data>`.
- A importação do workflow do Shuffle em um banco novo gera um ID de webhook diferente, o `PUT` pode perder o trigger e o branch do webhook pode continuar apontando para o trigger antigo. Hoje a URL e o `source_id` são ajustados à mão. A T49 passou sem tornar a importação idempotente; fica como melhoria para um próximo ciclo, sem bloquear a apresentação. O procedimento manual está em D14.
- T43: confirmar com o professor se a sugestão é complementar o replay com um exploit ao vivo ou substituir o replay. O plano assume complementar; o replay continua como teste determinístico.
- T43: qual fallback usar se o build do vsftpd 2.3.4 no Ubuntu 22.04 falhar: Metasploitable2 em VM separada ou container com vsftpd 2.3.4 na rede do libvirt?
- T43: a regra 100220 fica nível 10 (só alerta) ou 12 (dashboard), já que a integração do Shuffle filtra por `rule_id` e não a envia?

## Resolvidas

1. Acompanhamento com demo ao vivo e repositório público (GitHub). Resolvida em 28/08/2026.
2. Vítima em VM (KVM) na máquina vítima, ambiente isolado do uso diário. Resolvida em 28/08/2026.
3. Escopo do projeto: individual, com IDs T01 a T56 em ordem de execução, prioridade P0/P1, escopo mínimo por semana e matriz de cobertura. Resolvida em 13/09/2026.
4. Máquinas: as duas ficam disponíveis durante todo o semestre e podem rodar em paralelo na apresentação. O Grafana entra como atividade opcional (T32) e o limite de RAM do Shuffle é boa prática de estabilidade (R4). Resolvida em 13/09/2026.
5. Local da VM vítima: dentro do host do projeto (WSL2, com KVM e rede isolada do libvirt), em vez de uma segunda máquina. Evita mudança de rede no Windows, mantém o tráfego visível ao Suricata pela ponte do libvirt e concentra a demo em um host só. Decisão reversível: se a virtualização aninhada der problema, a vítima volta para uma segunda máquina. Resolvida em 14/09/2026.
6. Onde registrar o comando de replay dos pcaps: o `ROADMAP.md` (T13) pedia o comando no README, e o `AGENTS.md` dá ao guia a posse dos comandos de verificação e ao README a função de porta de entrada. O comando ficou em `docs/guides/replay-pcap.md` e o README aponta para o guia. Resolvida em 20/09/2026. Passa para `docs/decisions.md` quando o arquivo for criado na T35.
7. Qual arquivo do Suricata o Wazuh lê: o `ROADMAP.md` (T14) fala em ler o `eve.json`. O `eve.json` completo tem eventos de `stats` com centenas de campos, que o decoder JSON do Wazuh recusa (`Too many fields`) e que enchem o `archives.json` (125 MB em um replay, contra 8,8 MB lendo só alertas). O Suricata passou a gravar um segundo `eve-log`, o `eve-alerts.json`, e o Wazuh lê esse; o completo fica para análise de tráfego. Resolvida em 21/09/2026, registrada em `docs/reports/T14-suricata-wazuh.md` e em `docs/guides/suricata-wazuh.md`.

8. Limiar do brute force: a regra custom 100300 eleva o brute force de sshd para nível 12 (5 falhas em 5 minutos, mesma origem) e a integração com o Shuffle continua em nível 12; as built-in 5763 e 5712 seguem em nível 10. A regra de lista de indicadores (100310) passou a alertar no login bem-sucedido de IP listado, para não repetir alerta a cada falha. Resolvida em 15/11/2026. Registrada em `docs/reports/T26-brute-force-rule.md` e `docs/reports/T27-check-ip-rule.md`; passa para `docs/decisions.md` quando o arquivo for criado na T35.

9. Exposição da stack: as portas de administração (443, 3001, 3443, 5001, 9201) ficaram no loopback, as portas do Wazuh para o agente (1514, 1515) e a API (55000) ficaram em `192.168.122.1`, e o syslog 514/udp foi removido. O scan a partir da VM mostra só 1514, 1515 e 55000. Resolvida em 15/11/2026, registrada em `docs/reports/T48-exposure.md`.

10. Auto-limpeza dos containers de execução do Shuffle: `CLEANUP=true` no orborus e `SHUFFLE_CONTAINER_AUTO_CLEANUP=true` no `.env`. Uma execução sintética completa deixou zero workers; antes da correção, 232 containers parados derrubaram a VM por memória. Resolvida em 15/11/2026, registrada em `docs/reports/T48-exposure.md`.
