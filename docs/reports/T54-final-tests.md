# T54: Testes finais de workflows e regras

## Metadados

- Semana: 10
- Atividade: T54
- Prioridade: P0
- Pré-requisitos: T38, T41
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T54: Testes finais de workflows e regras

Checklist de fechamento, executado depois do hardening da semana 8:

| Item | Comando/evidência | Resultado |
|---|---|---|
| Stack no ar | `docker ps` | Wazuh (3), Shuffle (5) e VM; Suricata sob demanda |
| Indexer | `GET /_cluster/health` | green |
| Dashboard | `curl https://localhost/` | 302 |
| Agente | `agent_control -l` | `victim` Active |
| Shuffle | login na API 5001 | `success: true` |
| Workflow | três nós, branch do webhook para o trigger vigente | ok |
| AR | `block-ssh` no log da vítima, IP de teste | bloqueado e expirado |
| Demo | T50, duas execuções | hydra interrompido, sem senha |
| Replay de pcap | neris, após os ajustes | 100200 nível 12 e 100210 nível 6 presentes |
| Clone limpo | T49 | `compose config` ok, 12 certificados |

O replay final gerou 182 alertas na janela indexada, com 45 de malware (100200), 1 de varredura (100210) e 135 ET de nível 3; a supressão do ruído interno do Suricata (100290) continua valendo. O total ficou menor que os 119 de malware da T41 porque o indexer reiniciou durante o replay por pressão de memória e parte do feed não chegou ao índice; as regras dispararam e o caminho NIDS está funcional.

A resposta automática foi validada depois do hardening: o teste sintético da T48 bloqueou `198.51.100.45` e as duas rodadas da T50 interromperam o hydra com o AR nativo e o Shuffle no caminho.

## Dificuldades

- O indexer reiniciou quando o Suricata subiu junto com o Shuffle, o dashboard e a VM; o replay seguinte perdeu parte dos eventos. O ambiente completo é apertado em 7,6 GB; para o replay, a pilha reduzida é mais estável.
- A API de listagem de execuções do Shuffle responde `success: false` depois de recriar o workflow; a demo trata como aviso e usa o hydra como prova.
- O `wazuh-logtest` continua sendo o teste mais rápido das regras, mas não cobre a integração; por isso o checklist combina logtest, replay e ataque real.

## Aprendizados e avisos (handoff)

- Para repetir o fechamento: subir Wazuh, Shuffle e a VM, rodar `scripts/demo/demo.sh`, depois o replay com o Suricata sozinho e conferir os IDs 100200, 100210, 100300 e 100301.
- O total de alertas do replay varia com a memória; o critério é a presença das regras, não o número exato.
- O vídeo e os prints cobrem a apresentação se a demo ao vivo falhar.

## Entregáveis

- Checklist acima, com as evidências dos relatórios T38, T41, T48, T49 e T50.

## Acompanhamento

- Os workflows e as regras seguem funcionando depois do hardening.
- A dificuldade mais interessante foi o limite de memória do host durante o replay completo.
- Próximo passo: preparar o ambiente da apresentação.
