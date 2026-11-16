# T46: Teste de resiliência da máquina SOC (reboot e stack)

## Metadados

- Semana: 8
- Atividade: T46
- Prioridade: P0
- Pré-requisitos: T06, T10
- Status: partial
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T46: Teste de resiliência da máquina SOC (reboot e stack)

Teste de partida a frio da stack, com os volumes preservados e a VM já no ar:

| Evento | Horário (UTC) | Desde o início |
|---|---|---|
| Início (`docker compose down` nas três pilhas) | 23:24:48 | 0 s |
| Pilhas paradas | 23:25:05 | 17 s |
| Indexer do Wazuh respondendo | 23:25:31 | 43 s |
| Dashboard respondendo (302) | 23:25:36 | 48 s |
| Frontend do Shuffle respondendo | 23:25:43 | 55 s |
| Suricata no ar | 23:25:59 | 71 s |
| Agente `victim` Active | 23:26:04 | 76 s |
| Backend do Shuffle pronto para login | 23:27:24 | 156 s |

A stack volta sem intervenção, com os volumes do Wazuh e o banco do Shuffle preservados. O ponto mais lento é o backend do Shuffle, que espera o OpenSearch interno; a porta 3001 responde antes de a API estar pronta, então a verificação útil é o login na 5001, não o frontend.

Os três composes usam `restart: unless-stopped`; a VM e o agente sobem no boot. O reboot a frio da máquina SOC não foi executado nesta sessão porque o host é o próprio ambiente de execução do agente: um reboot encerraria a sessão e interromperia o trabalho. O procedimento e os critérios ficam em `docs/architecture.md` e no `docs/guides/first-run.md`.

## Dificuldades

- O Shuffle tem um problema de líder do orborus após reinícios: o backend guarda um UUID antigo e o orborus novo fica em "Another Orborus is already handling jobs". A ordem que funciona é parar orborus e backend, subir o backend, esperar o login e só então subir o orborus.
- O backend do Shuffle demora mais que o frontend para ficar pronto; medir só a porta 3001 dá uma falsa sensação de prontidão.
- O primeiro teste de stack completa foi feito com o dashboard e o Suricata no ar; a memória ficou no limite e o indexer reiniciou. Os testes seguintes usaram a pilha reduzida (Wazuh + Shuffle + VM) e foram estáveis.

## Aprendizados e avisos (handoff)

- Para medir a volta: `_cluster/health` no 9200, 302 no 443, login na 5001, `agent_control -l` e `Engine started` no Suricata.
- O reboot do host precisa ser feito por uma pessoa, com o roteiro: `docker compose down` ou deixar os `restart` subirem, medir os mesmos pontos e confirmar o agente.
- A memória do host é o recurso crítico; manter o dashboard, o Suricata e o Tenzir parados quando não estiverem em uso.

## Entregáveis

- Medições acima.
- Procedimento de subida e resiliência em `docs/architecture.md`.

## Acompanhamento

- A stack volta sozinha em cerca de 2,5 minutos no pior caso (backend do Shuffle).
- A dificuldade mais interessante foi o líder do orborus, que não é reinício de container e sim estado no backend.
- Próximo passo: reiniciar a VM e confirmar a reconexão do agente.
