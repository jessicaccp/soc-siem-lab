# T38: Testar o cenário completo de resposta

## Metadados

- Semana: 6
- Atividade: T38
- Prioridade: P0
- Pré-requisitos: T34, T36
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T38: Testar o cenário completo de resposta

Cenário validado em 15/11/2026 com ataque real de hydra contra a vítima, mais lento de propósito (`-t 1 -W 3`) para o ataque durar o suficiente para a resposta:

| Evento | Horário (UTC) |
|---|---|
| Início do hydra | 23:02:32 |
| Alerta 100300 no Wazuh (5 falhas) | 23:02:43.423 |
| Bloqueio `block-ssh` no agente (log do AR) | 23:02:50 |
| Fim do hydra (timeout de 100 s) | 23:04:12 |

O hydra parou no nono palpite, não encontrou a senha e o comando terminou com código 124 (timeout). Tempo do início do ataque até o bloqueio: 18 s. Do alerta até o bloqueio: 6,6 s. A execução `21b3e90f-8bd7-4c3f-b56e-17d0babb84c3` no Shuffle fechou em `FINISHED`, com `parse_alert`, `run_active_response` e `log_response` em `SUCCESS` e `status: blocked`.

Uma segunda rodada, às 23:05:20, confirmou as duas vias: o AR nativo da regra 100300 e o Shuffle registraram `block-ssh: added for 192.168.122.1` (23:05:20 e 23:05:26), e a execução `bdec0d45-1684-4341-933b-70ce25be692b` fechou em `FINISHED`.

A regra de iptables ficou restrita a `tcp/22` e foi removida 180 s depois, pelo agendamento do próprio script.

## Dificuldades

- O primeiro teste usou o hydra rápido (`-t 4`) e terminou em 11 s, antes da resposta; ele achou a senha e não provou a interrupção. O ataque de demonstração passou a usar `HYDRA_TASKS=1` e `HYDRA_WAIT_BETWEEN=3`, que dura cerca de 60 s.
- A regra 100300 tem `ignore` de 120 s. Uma segunda rodada dentro dessa janela não gera novo alerta; o teste seguinte precisou esperar o intervalo (ou remover o bloqueio e esperar).
- Durante os 180 s de bloqueio a máquina SOC não abre SSH na vítima, por desenho. A conferência foi feita pelo log do AR e pelo dashboard; para inspecionar a vítima nesse intervalo seria preciso outra origem de rede.
- O `block-ssh` no AR custom só executou depois das correções da T36 (comando no `agent.conf` e verificação de CA desligada).

## Aprendizados e avisos (handoff)

- Para a demo (T39), usar o hydra lento e esperar pelo menos 120 s entre execuções, ou limpar o estado antes.
- O tempo de resposta de 18 s é dominado pela detecção (5 falhas) e pela fila do Shuffle; com a fila limpa, o alerta ao bloqueio ficou em 6,6 s.
- O bloqueio é temporário. Se a demo precisar repetir logo, remover a regra e o alerta antigo, ou usar um IP de origem diferente.
- O AR nativo e o Shuffle bloqueiam o mesmo IP; a regra de iptables é uma só, e o segundo temporizador de remoção é inofensivo.

## Entregáveis

- Evidência nos logs: `active-responses.log` da vítima, alerta 100300 no índice, execuções `21b3e90f` e `bdec0d45` no Shuffle.
- `docs/guides/response.md` com o procedimento e a verificação.
- `scripts/attacks/hydra-ssh.sh` com `HYDRA_TASKS` e `HYDRA_WAIT_BETWEEN`.

## Acompanhamento

- O ataque real é interrompido automaticamente, com tempo medido e evidência nas duas camadas.
- A dificuldade mais interessante foi o ataque rápido demais: a resposta funcionava, mas o hydra terminava antes do bloqueio.
- Próximo passo: o script único de demo e o roteiro (semana 7).
