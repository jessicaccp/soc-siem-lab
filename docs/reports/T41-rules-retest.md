# T41: Re-testar as regras e manter o changelog

## Metadados

- Semana: 7
- Atividade: T41
- Prioridade: P0
- Pré-requisitos: T40
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T41: Re-testar as regras e manter o changelog

`configs/wazuh/CHANGELOG.md` criado com os ajustes da T40 e a evidência de cada um.

Re-testes:

| Teste | Resultado |
|---|---|
| `wazuh-logtest` com 5 logins de usuário inexistente (5710) | 100301, nível 12 |
| `wazuh-logtest` com linha genérica `SURICATA TCPv4 invalid checksum` | 100290, nível 0 (sem alerta) |
| `wazuh-logtest` com linha `ET MALWARE Win32/Virut.BN Checkin` | 100200, nível 12 |
| Replay do pcap do neris, depois dos ajustes | 1.058 alertas no índice contra 4.146 antes (74,5% de redução), com 119 de malware nível 12 e 2 de varredura |
| Hydra `-l ghost`, evento real | 100301 às 23:20:46, nível 12, bloqueio confirmado no Shuffle (execução `52d553bd-6491-4920-9e86-4aaf3a745b96`) |

O replay também confirmou que a 100210 continua disparando para varredura e que a 100200 não foi afetada pela supressão.

## Dificuldades

- O primeiro teste da 100290 mostrou que um nível 0 sem filtro de assinatura vencia o malware. O ajuste para `^SURICATA ` foi re-testado com as duas linhas antes do replay.
- O replay grava no mesmo arquivo `eve-alerts.json` e o manager relê o feed; os contadores foram tirados da janela de tempo depois do replay, não do total histórico.
- O hydra ghost rápido termina cedo, mas o bloqueio interrompeu a rodada em 40 s (9 tentativas) e o teste ficou válido.

## Aprendizados e avisos (handoff)

- Para medir ruído, comparar a mesma janela de tempo e o mesmo pcap; o total histórico mistura replays.
- O changelog é o lugar da justificativa; os relatórios guardam a execução.
- A 100301 e a 100300 compartilham o `ignore` de 120 s. Em uma demo com os dois tipos de ataque, espaçar as rodadas.

## Entregáveis

- `configs/wazuh/CHANGELOG.md`
- Regras 100290 e 100301 versionadas e revalidadas
- Evidência no índice e no Shuffle

## Acompanhamento

- As regras ajustadas foram revalidadas com logtest, replay e ataque real, sem perder detecção.
- A dificuldade mais interessante foi medir a redução sem confundir o histórico com a janela do replay.
- Próximo passo: escrever o roteiro da demo.
