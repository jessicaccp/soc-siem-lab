# Perguntas prováveis e respostas

Respostas curtas para a arguição (T56). Os detalhes estão nos relatórios e na arquitetura.

## Por que Wazuh?

Ele cobre três camadas do slide em um serviço: agente HIDS, manager SIEM com regras e API, e dashboard. Tem regras prontas para sshd e syscheck, agente para Linux, integração por webhook e Active Response nativo. Isso evita manter OSSEC/Auditd, um SIEM e um Kibana separados.

## Por que Suricata?

É um NIDS com alertas nativos e regras ET Open, e o modo de replay de pcap é o padrão para testar IDS de forma determinística. Roda em container com `network_mode: host` e enxerga a `virbr0`, o que permite detectar também os ataques que saem da máquina SOC.

## Como o SOAR executa ações?

O Wazuh envia o alerta de nível 12 para o webhook do Shuffle. O workflow extrai a regra, o nível e o IP, e o nó `run_active_response` chama a API do Wazuh com o comando `!block-ssh`. O Active Response roda no agente e bloqueia `tcp/22` do IP por 180 s. A regra 100300 também dispara o mesmo AR sem o Shuffle, como fallback.

## O que é replay de pcap?

É rodar o Suricata sobre um arquivo de tráfego capturado, em vez da interface ao vivo. O resultado é reproduzível e não depende da rede da sala. O pcap do neris, da CTU, tem 323 mil pacotes e gera cerca de 1.058 alertas no índice depois dos ajustes de ruído.

## O que acontece num reboot?

A stack usa `restart: unless-stopped` e os dados ficam em volumes. O indexer volta em cerca de 45 s, o dashboard em 48 s, o agente em 76 s e o backend do Shuffle em cerca de 2,5 min. A VM reinicia e o agente reconecta em 104 s, com o syscheck re-armado. O reboot do host não foi executado na sessão, mas o procedimento está documentado.

## Por que duas máquinas?

O slide pede duas máquinas e a vítima precisa ser descartável. A VM KVM isola o alvo do uso diário e o tráfego passa pela ponte do libvirt, visível ao Suricata. As duas máquinas são o host e a VM no mesmo equipamento, o que atende ao laboratório e mantém a demo em um host só.

## Por que bloquear só o SSH?

O ataque da demo é brute force de SSH. Bloquear todo o tráfego derrubaria a conexão do agente com o manager (porta 1514) e o próprio comando que remove o bloqueio. O `block-ssh` bloqueia só `tcp/22`, por 180 s, e se remove sozinho; o agente continua conectado.

## Como o ruído é controlado?

A regra 100290 descarta as assinaturas internas do Suricata (`SURICATA ...`), que eram 75% do replay. A integração do Shuffle filtra por `rule_id` (100200, 100201, 100300 e 100301), então varredura e login de teste não acionam resposta. A regra 100310, de IP em lista, fica fora da integração.

## O que é o nível 12?

É o limiar escolhido para a resposta automática. As regras built-in de brute force são nível 10; a regra custom 100300 sobe para 12 com 5 falhas em 5 minutos, e a 100301 faz o mesmo para usuário inexistente. Assim o SOAR só é acionado quando o ataque passa do limiar.

## Quais são os limites conhecidos?

O host tem 7,6 GB e o ambiente completo é apertado; dashboard, Suricata e Tenzir podem ficar parados quando não estão em uso. O ID do webhook do Shuffle muda ao recriar o banco, e a importação precisa ajustar o branch. O vídeo está sem narração. O acesso pelo navegador do Windows via `localhost` deve funcionar pelo WSL2, mas não foi testado nesta sessão.

## Como reproduzir?

Clonar o repositório, copiar o `.env.example` de cada peça, gerar os certificados, subir o Wazuh, a VM, o Suricata e o Shuffle, nessa ordem, e importar o workflow. O `docs/guides/first-run.md` tem a ordem e a verificação; o `docs/reports/T49-versioning.md` mostra o clone limpo.
