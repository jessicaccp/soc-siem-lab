# T56: Preparar respostas para perguntas prováveis

## Metadados

- Semana: 10
- Atividade: T56
- Prioridade: P0
- Pré-requisitos: T44
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T56: Preparar respostas para perguntas prováveis

- `docs/faq.md` com 11 perguntas e respostas curtas: escolha do Wazuh, do Suricata e do Shuffle, como o SOAR executa a ação, o que é replay de pcap, reboot, duas máquinas, bloqueio só de SSH, controle de ruído, nível 12, limites e reprodução.
- As respostas usam os números verificados (1.058 alertas, 18 s, 180 s, 104 s de reconexão) e apontam para os relatórios quando o detalhe importa.
- O `docs/demo-script.md` e o `docs/slides.md` apontam para o FAQ; o `docs/README.md` atualizou a nota de arquivo existente.

## Dificuldades

- A pergunta sobre o navegador do Windows não tem resposta fechada, porque o acesso via `localhost` no WSL2 não foi testado a partir do Windows. A resposta registra a expectativa e a pendência, sem afirmar que funciona.
- As perguntas de escopo (Grafana, Metasploit, retenção) precisam separar o que foi entregue do que é próximo passo; o FAQ faz isso.

## Aprendizados e avisos (handoff)

- Revisar o FAQ depois de uma demo que mude números ou tempos.
- Não prometer o que não foi testado; a seção de limites é a mais importante para a arguição.
- O detalhe técnico fica nos relatórios; o FAQ é para a resposta de 30 a 60 segundos.

## Entregáveis

- `docs/faq.md`

## Acompanhamento

- As perguntas prováveis estão cobertas, com limites explícitos.
- A dificuldade mais interessante foi responder sem esconder as pendências.
- Próximo passo: fechamento da disciplina.
