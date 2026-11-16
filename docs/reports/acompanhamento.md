# Acompanhamento semanal

Resumo dos 10 encontros de acompanhamento, com organização, evolução e papel individual. O detalhe de cada atividade fica nos relatórios linkados e no `docs/status.md`; este arquivo é o roteiro do report semanal, como pede o `trabalho.pdf`.

## Semana 0 (28/08/2026): definições iniciais

- Organização: repositório, roadmap, decisões e matriz de cobertura.
- Evolução: T01 e T02 concluídas; o roadmap validado contra o PDF.
- Papel individual: definição do escopo e do cronograma; sem implementação de ambiente.

## Semana 1 (14/09/2026): fundação mínima

- Organização: Docker CE, estrutura de pastas, README e primeira stack.
- Evolução: Wazuh no ar e dashboard acessível; T03, T04, T06 e T11.
- Papel individual: instalação e validação da stack; preparação da narrativa do acompanhamento.

## Semana 2 (21/09/2026): vítima e NIDS

- Organização: VM vítima, agente, Suricata, decoders, regras e pcaps.
- Evolução: agente Active, replay de pcap e alertas no dashboard; T05, T07 a T10, T12 a T17.
- Papel individual: criação da VM/agente, integração do Suricata e validação das regras.

## Semana 3 (28/09/2026): SOAR conectado

- Organização: Shuffle, serviços frágeis e workflow de resposta.
- Evolução: alerta crítico chegando ao Shuffle e workflow executando; T18 a T23.
- Papel individual: subida do Shuffle, configuração do workflow e teste do webhook.

## Semana 4 (05/10/2026): ataques e regras custom

- Organização: nmap/hydra, regras 100300/100301/100310/100290 e simulação HIDS.
- Evolução: ataques reais detectados e regras custom validadas; T24 a T29.
- Papel individual: execução dos ataques, criação das regras e documentação do ruído.

## Semana 5 (14/10/2026): dashboards

- Organização: visões nativas, quatro visualizações e importação de saved objects.
- Evolução: dashboards custom com dados reais; T30 e T31.
- Papel individual: criação das visualizações e validação com prints.

## Semana 6 (26/10/2026): SOAR completo

- Organização: chave de resposta, AR `block-ssh`, workflow com bloqueio e dashboard único.
- Evolução: ataque real interrompido em 18 s e bloqueio expirando; T33 a T38.
- Papel individual: conta de resposta, AR, nó do Shuffle e teste de ponta a ponta.

## Semana 7 (09/11/2026): cenário end-to-end

- Organização: demo única, análise de ruído, changelog e roteiro.
- Evolução: `demo.sh`, redução de 4.146 para 1.058 alertas; T39 a T42.
- Papel individual: consolidação da demo e dos números de ruído.

## Semana 8 (16/11/2026): hardening e resiliência

- Organização: arquitetura final, portas restritas, reboots e clone.
- Evolução: stack reduzida a três portas, VM reiniciando com agente Active; T44 a T49.
- Papel individual: documentação, scan, teste de reboot e versionamento.

## Semana 9 (23/11/2026): ensaio e vídeo

- Organização: duas execuções da demo, vídeo e slides.
- Evolução: demo estável e material de apresentação; T50 a T52.
- Papel individual: ensaio, composição do vídeo e deck.

## Semana 10 (30/11/2026): polimento

- Organização: checagem de documentação, testes finais, FAQ e plano da apresentação.
- Evolução: 51 atividades concluídas, T54 revalidado, T49 partial e pendências parciais registradas; T53 a T56.
- Papel individual: revisão final, FAQ e checklist da sala.

## Observações

- O projeto é individual; o papel individual é a execução integral de cada frente, sem divisão por pessoa.
- A T43 (Metasploit, P1) não faz parte das 10 semanas entregues; é follow-up opcional.
- O detalhe semanal fica no `docs/status.md` e nos relatórios por atividade.
