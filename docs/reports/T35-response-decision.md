# T35: Avaliar o Active Response do Wazuh e decidir a divisão de papéis

## Metadados

- Semana: 6
- Atividade: T35
- Prioridade: P0
- Pré-requisitos: T26, T34
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T35: Avaliar o Active Response do Wazuh e decidir a divisão de papéis

Avaliação do AR nativo do Wazuh para o cenário de brute force:

| Opção | Comportamento | Problema |
|---|---|---|
| `firewall-drop` | bloqueia todo o tráfego do IP no endpoint | derruba a conexão do agente com o manager e o próprio comando de remoção |
| `host-deny` | grava o IP em `/etc/hosts.deny` | bloqueia o SSH sem prazo e afeta também a administração da máquina SOC |
| `block-ssh` (custom) | bloqueia só `tcp/22` por 180 s e se remove | precisa de script no agente e da verificação de CA desligada |

Decisão registrada em `docs/decisions.md` (D11): o **Active Response** é a camada de execução no endpoint, com o comando `block-ssh`; o **Shuffle** é a camada de orquestração, que recebe o alerta, decide, chama a API do Wazuh para disparar o AR e registra a ação. O mesmo AR também é disparado nativamente pela regra 100300, como resposta imediata e fallback se o Shuffle estiver fora (R7).

A decisão evita colocar a chave SSH no workflow, mantém a conexão do agente viva e deixa o bloqueio com prazo. O custo é a resposta em duas camadas, com duas entradas no log do AR quando as duas vias estão ativas; o `iptables -C` evita regra duplicada.

Também ficou decidido (D12) filtrar a integração do Wazuh por `rule_id` (100200, 100201 e 100300), em vez de enviar todo alerta de nível 12, para não acionar resposta em cada varredura ou login de teste.

## Dificuldades

- O AR nativo roda no agente e não tem acesso à chave SSH; a avaliação mostrou que o caminho mais simples para o Shuffle era a API do manager, não uma sessão SSH.
- As três opções de comando foram testadas na prática: `!host-deny` bloqueou o SSH da máquina SOC e precisou de remoção manual pelo console/macvlan; `firewall-drop` foi descartado antes do teste pelo risco de derrubar o agente.
- O script `block-ssh` só passou a executar depois de declarado no `agent.conf` e com `ca_verification` desligado; o comando de API com `!` é o que aceita o nome do script.

## Aprendizados e avisos (handoff)

- `docs/decisions.md` é o dono da decisão; não repetir a justificativa nos guias, só apontar.
- O bloqueio é `tcp/22`, não o IP inteiro. Se o cenário mudar para outro serviço, ajustar a porta no `block-ssh`.
- O timeout de 180 s é curto para a demo e suficiente para o hydra parar; para um ataque mais longo, aumentar no `wazuh_manager.conf` e no script.
- A resposta nativa e a do Shuffle são independentes; testar as duas separadamente antes da demo.

## Entregáveis

- `docs/decisions.md` com D11, D12, D13 e D14.

## Acompanhamento

- A divisão de papéis está decidida e registrada, com o fallback nativo preservado.
- A dificuldade mais interessante foi perceber que `firewall-drop` e `host-deny` quebram o próprio canal de administração.
- Próximo passo: configurar formalmente o AR escolhido e validar no agente.
