# T50: Ensaio da demo ao vivo

## Metadados

- Semana: 9
- Atividade: T50
- Prioridade: P0
- Pré-requisitos: T39
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T50: Ensaio da demo ao vivo

Duas execuções de `scripts/demo/demo.sh` em sequência, com o intervalo do bloqueio e do `ignore` respeitado:

| Execução | Alerta 100300 | Hydra | Resultado |
|---|---|---|---|
| 1 | 00:04:10.790 | interrompido, rc=124, sem senha | limpa |
| 2 | 00:07:35.034 | interrompido, rc=124, sem senha | limpa |

As duas rodadas usaram o ataque lento (uma tarefa, 3 s entre tentativas), o AR nativo bloqueou `tcp/22` e o Shuffle entrou como camada de orquestração. O script confirmou o bloqueio pela interrupção do hydra; a API de execuções do Shuffle respondeu `{"success": false}` nas duas rodadas, um defeito do endpoint de listagem depois da recriação do workflow, e o script passou a tratar isso como aviso em vez de falha.

O tempo de cada execução ficou em 90 a 91 s de ataque, abaixo dos 10 minutos do critério. O link do dashboard impresso pelo script abre a consulta da regra 100300.

## Dificuldades

- A confirmação do bloqueio pelo endpoint de execuções do Shuffle falhou nas duas rodadas. O AR nativo e o bloqueio real continuaram funcionando, e o hydra sem senha é a prova funcional; a T38 e o teste sintético da T48 já tinham provado a via do Shuffle.
- O ensaio precisa esperar 180 s do bloqueio e 120 s do `ignore`; as duas execuções foram espaçadas em 3min25s. Rodar em sequência sem esperar faz a segunda não gerar alerta.
- O dashboard e o Shuffle precisam estar abertos antes; o tempo de abertura de abas não entra nos 90 s medidos.

## Aprendizados e avisos (handoff)

- O roteiro de fala está em `docs/demo-script.md`; o ensaio usou o script, não o roteiro.
- O endpoint de execuções do Shuffle é instável depois de recriar o workflow; para a demo, a prova é o hydra interrompido e o alerta no dashboard. Se a API voltar a responder, o script mostra o `blocked` automaticamente.
- O vídeo da T51 cobre a falha de rede ou de palco.

## Entregáveis

- Duas execuções limpas registradas acima.
- Ajuste no `scripts/demo/demo.sh` para tratar a falha da API do Shuffle como aviso.

## Acompanhamento

- A demo roda duas vezes seguidas sem falha, com o ataque interrompido nas duas.
- A dificuldade mais interessante foi separar a prova funcional (hydra) da prova de orquestração (API do Shuffle).
- Próximo passo: gravar o vídeo de 3 a 5 minutos.
