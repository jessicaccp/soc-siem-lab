# T39: Script de demo único

## Metadados

- Semana: 7
- Atividade: T39
- Prioridade: P0
- Pré-requisitos: T38, T37
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T39: Script de demo único

- `scripts/demo/demo.sh`: um comando que confere o ambiente, espera bloqueio anterior expirar, respeita o `ignore` de 120 s da regra 100300, dispara o hydra lento em segundo plano, acompanha o alerta 100300 no índice, confirma o bloqueio pela execução do Shuffle, espera o ataque terminar e imprime o resumo com o link do dashboard.
- O hydra usa `HYDRA_TASKS=1` e `HYDRA_WAIT_BETWEEN=3`, para o ataque durar cerca de 60 s e caber na janela da resposta.
- O resumo traz a duração do ataque e a duração total, o horário do alerta, o status do bloqueio, o resultado do hydra e o link da consulta no dashboard.
- Os caminhos de falha são explícitos: indexer, agente, Shuffle, chave da T33, bloqueio anterior, alerta ausente ou bloqueio não confirmado.

Execução validada em 15/11/2026:

| Item | Valor |
|---|---|
| Duração do ataque | 90 s (timeout do hydra) |
| Alerta 100300 | 23:13:44.310 |
| Bloqueio | `blocked`, agente 001, `tcp/22` por 180 s |
| Hydra | interrompido sem achar a senha, rc=124 |
| Log | `/tmp/soc-demo-hydra.log` |

## Dificuldades

- O primeiro resumo usou `printf` com uma URL que contém `%27`; o `printf` interpretou o `%` como formato e a linha saiu truncada. A URL passou a ser impressa com `printf '%s\n'`.
- O bloqueio deixa a máquina SOC sem SSH na vítima por 180 s, então o script não tenta confirmar a regra de iptables por SSH depois do ataque. A confirmação é o `status: blocked` da execução do Shuffle (o AR respondeu `affected: 001`) e o hydra sem sucesso.
- Uma execução logo após outra esbarra no `ignore` de 120 s da regra 100300. O script espera o intervalo com base no último alerta, em vez de falhar.
- Um bloqueio anterior ainda ativo faz o script aguardar até 180 s; se não expirar, ele para com mensagem clara.

## Aprendizados e avisos (handoff)

- Rodar na máquina SOC, com o repositório no caminho atual e o ambiente completo no ar, inclusive o Shuffle.
- O log do hydra fica em `/tmp/soc-demo-hydra.log`; a variável `DEMO_LOG` troca o caminho.
- O script não limpa a regra de iptables; o bloqueio expira sozinho. Para repetir antes de 180 s, remover a regra ou usar outra origem.
- A chave `~/.ssh/victim_demo` precisa existir (T33); o script falha cedo se não existir.

## Entregáveis

- `scripts/demo/demo.sh`
- `docs/demo-script.md` (roteiro da T42)

## Acompanhamento

- O cenário completo roda em um comando, com resumo e link para o dashboard.
- A dificuldade mais esperada era o tempo: o hydra rápido terminava antes da resposta, então a demo fixou o ataque lento.
- Próximo passo: analisar o ruído e ajustar as regras custom.
