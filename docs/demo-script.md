# Roteiro da demo

Roteiro da apresentação final (T42). O guia de evidências e prints do ambiente fica em `demo-guide.md`; este arquivo é a ordem da fala e o que mostrar em cada momento.

## Formato

- Duração alvo: 8 a 10 minutos, com a demo técnica em torno de 4 minutos.
- A demo roda com `scripts/demo/demo.sh`, um comando. O ataque é lento de propósito (hydra com uma tarefa e 3 s entre tentativas) para o bloqueio acontecer no meio.
- O vídeo de reserva (T51) e o dashboard já aberto ficam prontos antes de começar.

## Antes de começar

1. Stack no ar: Wazuh, Shuffle, Suricata e a VM vítima com o agente `Active`.
2. Dashboard aberto em `https://localhost/app/dashboards#/view/soc-projeto`, período de 7 dias.
3. Shuffle aberto em `http://localhost:3001`, no workflow `brute-force-response`.
4. Terminal na raiz do repositório, sem bloqueio anterior ativo. Se houver, esperar 180 s.
5. Plano B: vídeo local e prints em `assets/prints/`.

## Ordem da fala

| Tempo | Bloco | O que dizer e mostrar |
|---|---|---|
| 0:00 a 1:30 | Problema e arquitetura | As cinco camadas do slide e como o Wazuh, o Suricata, o Shuffle e a VM vítima se encaixam. Diagrama do `ROADMAP.md` e o fluxo de dados. |
| 1:30 a 2:30 | Decisões | Por que Wazuh (três camadas em um serviço), Suricata (replay de pcap e alertas nativos) e Shuffle (workflow visual). Citar as decisões de `docs/decisions.md` sem detalhar todas. |
| 2:30 a 3:00 | Estado atual | Dashboard `SOC: Projeto`: alertas por severidade, top IPs, eventos por agente e linha do tempo. Mostrar o painel de integridade e o MITRE. |
| 3:00 a 7:00 | Demo | Rodar `scripts/demo/demo.sh`. Enquanto roda, narrar o que está acontecendo: hydra lento, 5 falhas, regra 100300, envio ao Shuffle, AR `block-ssh`, bloqueio de `tcp/22` por 180 s. |
| 7:00 a 8:30 | Resultado | Mostrar a execução no Shuffle com `blocked` e o resumo do script: horário do alerta, tempo até o bloqueio, hydra sem achar a senha. Mostrar o alerta no dashboard. |
| 8:30 a 10:00 | Métricas e evolução | Números: redução de ruído de 4.146 para 1.058 alertas no replay; tempo de detecção e bloqueio; o que ficaria para um próximo ciclo (Grafana, Metasploit, retenção de índices). |

## O que a demo prova

- O agente detecta a falha de autenticação e a regra custom eleva o brute force para nível 12.
- O Wazuh encaminha o alerta ao Shuffle, que executa o nó de resposta e registra a ação.
- O Active Response bloqueia o SSH do IP atacante no endpoint, e o agente continua conectado.
- O hydra para de autenticar e termina sem a senha.
- O bloqueio expira em 180 s, sem intervenção manual.

## Se algo falhar

| Falha | Plano B |
|---|---|
| Shuffle fora | O AR nativo da regra 100300 ainda bloqueia; mostrar o log do AR e o alerta no dashboard (D11). |
| Dashboard fora | Usar a execução no Shuffle e o resumo do `demo.sh`; o dashboard tem prints versionados. |
| Bloqueio anterior ativo | Esperar 180 s, remover a regra de iptables ou mostrar o vídeo. |
| Hydra termina antes do bloqueio | Rodar de novo com `ATTACK_SECONDS=120`; o script já usa o ataque lento. |
| Sem rede na sala | Vídeo local e prints; o ambiente completo não depende da internet para a demo já preparada. |

## Depois da demo

- O bloqueio de `tcp/22` dura 180 s; não é preciso limpar nada.
- Se o Shuffle ficar com execuções antigas, `docker container prune -f` remove os workers parados.
- O dashboard pode ser deixado aberto com o período de 7 dias para perguntas.

Perguntas prováveis e respostas curtas ficam em `docs/faq.md` (T56).

## Checklist do ambiente da apresentação

Validar na sala, antes de começar:

- Duas tomadas ou uma extensão para o host e o monitor; o adaptador de vídeo do projetor.
- O host liga e a stack sobe em menos de 15 minutos; o dashboard responde em `https://localhost`.
- O navegador abre o dashboard e o Shuffle; o vídeo `assets/demo.mp4` está no disco local, sem depender de rede.
- A VM vítima sobe junto com o host e o agente fica Active; o `demo.sh` roda uma vez de ensaio.
- Se a rede da sala isolar as máquinas, a demo roda no próprio host com a VM; não há dependência de internet para o cenário já preparado.
- Plano B: vídeo local e prints; plano C: o AR nativo bloqueia mesmo sem o Shuffle.
