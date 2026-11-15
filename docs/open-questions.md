# Perguntas em aberto

Registro de tudo que ainda não está decidido ou documentado no projeto. Perguntas resolvidas são movidas para `docs/decisions.md` (criado na T35) e, quando necessário, refletidas no `ROADMAP.md` (edição mínima, só para mudanças fortes).

## Em aberto

- As portas do Wazuh estão publicadas em todas as interfaces da máquina SOC, porque não há firewall ativo no WSL2 (lista e publicação em `docs/guides/start-wazuh-stack.md`). Restringir a origem à rede do laboratório (`192.168.122.0/24`) exige decidir entre alterar os binds no compose e usar regras `DOCKER-USER`; a segunda opção mantém o acesso pelo navegador do Windows, que chega pela interface `eth0`. Decisão para a semana 8 (hardening).
- Na T48, confirmar se prender o dashboard em `127.0.0.1` mantém o acesso pelo navegador do Windows. Hoje o acesso funciona por `localhost` do WSL2 e a porta 443 está publicada em todas as interfaces.
- Cada execução do Shuffle deixa no host um container `worker-<uuid>` e um por nó do workflow (`Shuffle-Tools_1-2-0_...`). Em 15/11/2026 a base do Shuffle foi recriada e 89 containers parados foram removidos; a auto-limpeza continua desligada (`CLEANUP=false` no orborus) e a limpeza é manual, com `docker container prune -f`. O `.env` oficial do Shuffle v2.2.1 traz `SHUFFLE_CONTAINER_AUTO_CLEANUP=true`; testar na semana de hardening se ligar a variável remove os containers ao fim da execução.
- Os índices de alertas do Wazuh não têm política de retenção e crescem com os replays e com os ataques de teste (o índice de 21/09 ficou com 46,2 mil alertas e 28,7 MB). Decidir na semana de hardening (T48 ou T49) se entra uma política de retenção (ISM) ou se a limpeza segue manual, com `DELETE wazuh-alerts-4.x-<data>`.

## Resolvidas

1. Acompanhamento com demo ao vivo e repositório público (GitHub). Resolvida em 28/08/2026.
2. Vítima em VM (KVM) na máquina vítima, ambiente isolado do uso diário. Resolvida em 28/08/2026.
3. Escopo do projeto: individual, com IDs T01 a T56 em ordem de execução, prioridade P0/P1, escopo mínimo por semana e matriz de cobertura. Resolvida em 13/09/2026.
4. Máquinas: as duas ficam disponíveis durante todo o semestre e podem rodar em paralelo na apresentação. O Grafana entra como atividade opcional (T32) e o limite de RAM do Shuffle é boa prática de estabilidade (R4). Resolvida em 13/09/2026.
5. Local da VM vítima: dentro do host do projeto (WSL2, com KVM e rede isolada do libvirt), em vez de uma segunda máquina. Evita mudança de rede no Windows, mantém o tráfego visível ao Suricata pela ponte do libvirt e concentra a demo em um host só. Decisão reversível: se a virtualização aninhada der problema, a vítima volta para uma segunda máquina. Resolvida em 14/09/2026.
6. Onde registrar o comando de replay dos pcaps: o `ROADMAP.md` (T13) pedia o comando no README, e o `AGENTS.md` dá ao guia a posse dos comandos de verificação e ao README a função de porta de entrada. O comando ficou em `docs/guides/replay-pcap.md` e o README aponta para o guia. Resolvida em 20/09/2026. Passa para `docs/decisions.md` quando o arquivo for criado na T35.
7. Qual arquivo do Suricata o Wazuh lê: o `ROADMAP.md` (T14) fala em ler o `eve.json`. O `eve.json` completo tem eventos de `stats` com centenas de campos, que o decoder JSON do Wazuh recusa (`Too many fields`) e que enchem o `archives.json` (125 MB em um replay, contra 8,8 MB lendo só alertas). O Suricata passou a gravar um segundo `eve-log`, o `eve-alerts.json`, e o Wazuh lê esse; o completo fica para análise de tráfego. Resolvida em 21/09/2026, registrada em `docs/reports/T14-suricata-wazuh.md` e em `docs/guides/suricata-wazuh.md`.

8. Limiar do brute force: a regra custom 100300 eleva o brute force de sshd para nível 12 (5 falhas em 5 minutos, mesma origem) e a integração com o Shuffle continua em nível 12; as built-in 5763 e 5712 seguem em nível 10. A regra de lista de indicadores (100310) passou a alertar no login bem-sucedido de IP listado, para não repetir alerta a cada falha. Resolvida em 15/11/2026. Registrada em `docs/reports/T26-brute-force-rule.md` e `docs/reports/T27-check-ip-rule.md`; passa para `docs/decisions.md` quando o arquivo for criado na T35.

- A importação do workflow do Shuffle em um banco novo gera um ID de webhook diferente e o `PUT` de um workflow existente pode perder o trigger (D14). Hoje a URL é copiada à mão para o `wazuh_manager.conf`. Na T49, tornar a importação idempotente: criar o workflow, ler o trigger e atualizar a integração sem intervenção manual, ou fixar o ID no banco.
