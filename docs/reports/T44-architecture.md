# T44: Documentar a arquitetura final

## Metadados

- Semana: 8
- Atividade: T44
- Prioridade: P0
- Pré-requisitos: T37, T41
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T44: Documentar a arquitetura final

- `docs/architecture.md` criado como dono do diagrama, das portas publicadas e do fluxo de dados: máquinas, componentes e versões, diagrama, fluxo numerado, tabela de portas, credenciais de teste, resiliência e ponteiros para decisões e guias.
- A tabela de portas saiu do `docs/guides/start-wazuh-stack.md` e o guia passou a apontar para a arquitetura.
- `README.md` passou a apontar para `docs/architecture.md` na visão geral; `docs/README.md` atualizou o índice e a nota de arquivos existentes.
- As decisões novas (D11 a D14) estão em `docs/decisions.md` e são referenciadas, sem repetir a justificativa.
- As credenciais de teste ficam na tabela, sem segredos reais; a chave de resposta é referenciada pelo caminho, não pelo conteúdo.

## Dificuldades

- O `architecture.md` foi escrito antes do hardening da T48; a tabela de portas foi atualizada depois, na própria T48, para refletir os binds finais.
- A documentação existente espalhava portas e versões por vários guias; mover para um dono único exigiu cortar a tabela do guia do Wazuh e deixar só o link.
- As versões de Docker dos relatórios antigos não batiam com o ambiente; o documento usa a versão atual e os relatórios antigos ficam como registro histórico.

## Aprendizados e avisos (handoff)

- Qualquer mudança de porta vai no `docs/architecture.md`, não nos guias.
- O diagrama é textual para caber no git e no PDF; não há imagem binária para manter.
- A tabela de credenciais é de laboratório; trocar antes de expor o ambiente.

## Entregáveis

- `docs/architecture.md`
- `docs/guides/start-wazuh-stack.md`, `docs/README.md` e `README.md` com ponteiros

## Acompanhamento

- A arquitetura final tem um único dono, com portas, fluxo e decisões ligados.
- A dificuldade mais interessante foi consolidar informação que estava espalhada sem duplicar.
- Próximo passo: verificar a documentação contra o ambiente real.
