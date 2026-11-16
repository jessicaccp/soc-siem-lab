# Documentação do Projeto

Índice e convenções dos documentos do projeto SOC/SIEM.

## Estrutura

| Arquivo | Conteúdo | Criado em |
|---|---|---|
| `trabalho.pdf` (raiz) | Requisitos oficiais da disciplina (fonte da verdade) | Aula 00 |
| `ROADMAP.md` (raiz) | Planejamento completo: decisões, arquitetura, atividades por semana, riscos | Aula 00 |
| `docs/architecture.md` | Arquitetura final (diagrama, portas, fluxo de dados) | Atividade T44 |
| `docs/decisions.md` | Decisões técnicas tomadas ao longo do projeto | Atividade T35 |
| `docs/demo-guide.md` | Evidências e prints do ambiente por semana | Iniciado na semana 2 |
| `docs/demo-script.md` | Roteiro cronometrado da demo final | Atividade T42 |
| `docs/faq.md` | Respostas para perguntas prováveis da arguição | Atividade T56 |
| `docs/slides.md` | Deck da apresentação em Markdown (Marp) | Atividade T52 |
| `docs/reviews/2026-11-project-review.md` | Revisão de conformidade e plano da fase C01 a C09 | Revisão de 15/11/2026 |
| `docs/reports/acompanhamento.md` | Resumo dos 10 acompanhamentos semanais (organização, evolução e papel individual) | Revisão de 15/11/2026 |
| `docs/open-questions.md` | Perguntas em aberto (tudo que ainda não está decidido) | Sempre que necessário |
| `docs/status.md` | Status das 56 atividades e índice dos relatórios | Atualizado a cada pull request |
| `docs/reports/` | Relatórios por atividade (um arquivo por atividade) | Sempre que uma atividade conclui |
| `docs/guides/` | Guias passo a passo de reprodução (VM, agente, dashboards, replay de pcaps) | Quando um procedimento precisa ser ensinado |

Nota: `architecture.md`, `decisions.md`, `demo-script.md`, `slides.md`, `faq.md` e `reviews/2026-11-project-review.md` existem.

## Convenções

As regras de escrita, idioma e status dos relatórios são as de [`AGENTS.md`](../AGENTS.md), seção "Convenções obrigatórias". O que é específico do sistema de docs:

1. **Relatório por atividade**: um arquivo por atividade em `docs/reports/` (ex.: `T06-start-wazuh.md`), nomeado pelo ID, sempre usando o `TEMPLATE.md`. Uma atividade por arquivo: atividades diferentes não compartilham relatório.
2. **Quando preencher**: após concluir a atividade (ou após a entrega de várias atividades).
3. **Aprendizados e avisos**: leitura obrigatória antes de começar uma atividade dependente e ao retomar o projeto depois de uma pausa.
4. **Guia por tópico**: procedimento passo a passo em `docs/guides/`, no formato objetivo, pré-requisitos, passos, verificação.

## Fluxo semanal

1. Atividade concluída durante a semana: preencher o relatório no repo e atualizar `docs/status.md`.
2. Antes do acompanhamento: revisar os relatórios, conferir o critério de aceite da semana e montar os 3 bullets da seção "Acompanhamento".
3. Segunda-feira: acompanhamento com demo ao vivo, usando os bullets como roteiro da fala.

## Índice dos relatórios

O status de todas as atividades (T01 a T56) e o link de cada relatório ficam em `docs/status.md`; os relatórios propriamente ditos continuam em `docs/reports/`.
