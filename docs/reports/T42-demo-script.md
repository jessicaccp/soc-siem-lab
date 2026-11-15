# T42: Roteiro da demo

## Metadados

- Semana: 7
- Atividade: T42
- Prioridade: P0
- Pré-requisitos: T39
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T42: Roteiro da demo

- `docs/demo-script.md`: roteiro cronometrado de 8 a 10 minutos, com a ordem da fala (problema e arquitetura, decisões, estado atual, demo, resultado, métricas e evolução), o que mostrar em cada bloco e os tempos.
- O roteiro usa o `scripts/demo/demo.sh` e o dashboard `SOC: Projeto`; aponta para `demo-guide.md` para as evidências e prints.
- Tabela de falhas e planos B: Shuffle fora (AR nativo ainda bloqueia), dashboard fora (execução do Shuffle e prints), bloqueio anterior ativo, hydra rápido demais e falta de rede na sala.
- A demo foi executada de ponta a ponta pelo script (T39) em 90 s de ataque, com bloqueio confirmado e hydra interrompido.

## Dificuldades

- O arquivo `docs/demo-guide.md` já é o guia de evidências do ambiente, com prints e números de cada semana. Para não misturar o registro histórico com a ordem da fala, o roteiro ficou em `docs/demo-script.md` e o guia aponta para ele.
- O tempo da demo depende do `ignore` de 120 s da regra 100300. O roteiro prevê a espera antes de começar; uma segunda execução imediata não gera alerta.
- O bloqueio derruba o SSH da máquina SOC, então o roteiro não prevê inspeção da vítima durante os 180 s; a prova é o resumo do script e a execução do Shuffle.

## Aprendizados e avisos (handoff)

- Ensaia com o dashboard e o Shuffle já abertos; a demo não deve gastar tempo abrindo abas.
- O vídeo da T51 é o plano B principal; deixá-lo acessível offline.
- O roteiro não substitui o ensaio (T50): duas execuções seguidas sem falhas são o critério.

## Entregáveis

- `docs/demo-script.md`

## Acompanhamento

- O roteiro está escrito e cronometrado, com planos B para as falhas previsíveis.
- A dificuldade mais interessante foi manter o guia de evidências separado do roteiro de fala.
- Próximo passo: hardening e resiliência (semana 8).
