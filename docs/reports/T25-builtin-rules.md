# T25: Verificar as regras built-in do Wazuh disparando

## Metadados

- Semana: 4
- Atividade: T25
- Prioridade: P0
- Pré-requisitos: T24
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T25: Verificar as regras built-in do Wazuh disparando

Consultadas as regras padrão em `/var/ossec/ruleset/rules` e os alertas gerados pelos ataques da T24 no índice `wazuh-alerts-*`, entre 22:00 e 22:14 de 15/11/2026.

| ID | Nível | Descrição | Origem observada |
|---|---|---|---|
| 5760 | 5 | sshd: authentication failed | hydra com usuário válido e inválido |
| 5763 | 10 | sshd: brute force trying to get access (8 falhas em 120 s) | primeira rodada do hydra |
| 5710 | 5 | sshd: tentativa de login com usuário inexistente | hydra com o usuário `ghost` |
| 5712 | 10 | sshd: brute force com usuário inexistente | hydra com o usuário `ghost` |
| 40112 | 12 | múltiplas falhas seguidas de sucesso | hydra, no login que acertou a senha |
| 2502 | 10 | usuário errou a senha mais de uma vez (PAM) | força bruta |
| 5503 | 5 | PAM: falha de login | força bruta |
| 5402 | 3 | sudo para root executado | simulação de T29 |
| 5901 | 8 | novo grupo criado | simulação de T29 |
| 5902 | 8 | novo usuário criado | simulação de T29 |
| 5903 | 8 | usuário removido | simulação de T29 |
| 550 | 7 | checksum de arquivo alterado | simulação de T29 |
| 553 | 7 | arquivo removido | simulação de T29 |
| 554 | 5 | arquivo adicionado | simulação de T29 |
| 86601 | 3 | alerta genérico do Suricata | replay de pcap e tráfego live |
| 100210 | 6 | varredura detectada (regra custom) | nmap |

O alerta de varredura não vem do agente: o nmap não deixa log no SO da vítima, então a detecção é do Suricata (100210 sobre o evento 86601). A severidade observada está adequada: falha isolada de senha em nível 5, brute force built-in em 10 e comprometimento (falhas seguidas de sucesso) em 12.

## Dificuldades

- O hydra com usuário válido gera um login bem-sucedido no fim e isso dispara a regra 40112 (nível 12), o que mistura o teste de brute force com o de sucesso. A separação ficou explícita no relatório da T26.
- A regra 5720 (múltiplas falhas) não disparou nos testes: o sshd registra `Failed password`, que cai na 5760, e não o evento de PAM que alimenta a 5720. A cobertura de brute force ficou com 5712, 5763 e as regras custom.

## Aprendizados e avisos (handoff)

- As regras built-in 5763 e 5712 são nível 10, abaixo do limiar 12 da integração com o Shuffle. Sem uma regra custom, a resposta automática não enxerga o brute force (ver T26).
- O mesmo evento de sshd pode gerar mais de uma regra (por exemplo 5710 e 5760) porque o sshd escreve duas linhas, uma de usuário inválido e outra de senha falha.
- A consulta de conferência está no `docs/guides/attacks.md`, seção Verificação.

## Entregáveis

- Tabela de IDs, níveis e condições acima.
- `docs/guides/attacks.md` com a consulta de alertas por regra.

## Acompanhamento

- Todas as regras built-in previstas para os ataques apareceram, com a severidade esperada, e o mapa de IDs ficou documentado.
- A dificuldade mais interessante foi separar o que é detecção de rede (100210) do que é detecção de host (5760 e família).
- Próximo passo: criar a regra custom de brute force com nível 12.
