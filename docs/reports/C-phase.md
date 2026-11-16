# Fase C01 a C09: execução das correções de conformidade

## Metadados

- Semana: conformidade (16/11 a 04/12/2026)
- Atividades: C01 a C09
- Prioridade: P0 e P1
- Pré-requisitos: a revisão `docs/reviews/2026-11-project-review.md`
- Status: done
- Data de conclusão: 15/11/2026

## Resumo por atividade

### C01: semântica da resposta e 100310

- A integração do Wazuh passou a enviar só 100300 e 100301; 100200/100201 ficam no índice e no dashboard, sem `block-ssh`.
- A 100310 passou a nível 6 e só casa o usuário `victim`; o usuário `responder` deixou de gerar alerta.
- `wazuh-logtest`: 100300 e 100301 em nível 12 na quinta falha; 100310 em nível 6 para `victim` e ausente para `responder`.
- A notificação/registro do T34 foi decidida em D16: a execução do Shuffle é a notificação no laboratório, sem e-mail ou chat externo.

### C02: relatórios semanais e convenção por atividade

- `docs/reports/T07-install-os-ssh.md` criado; a T07 não depende mais do relatório da T05.
- `docs/reports/acompanhamento.md` com os 10 encontros e os 3 bullets (organização, evolução, papel individual).
- `docs/status.md`, `docs/README.md` e o índice da documentação atualizados.

### C03: documentação e donos da informação

- `AGENTS.md`: fontes de verdade ampliadas, conflito de dono das portas removido, `architecture.md`, `decisions.md`, `reviews/`, `demo-script.md`, `slides.md` e `faq.md` registrados.
- `README.md`: tabela do repositório e dependências de host.
- `first-run.md`: VM/rede antes do Wazuh, dependências, três nós do workflow, heap de 512 MB e envelope de memória.
- `response.md`, `attacks.md`, `suricata-wazuh.md`, `dashboards.md`, `start-shuffle.md` e `install-docker.md` atualizados para o estado atual.
- `docs/demo-guide.md` versionado com o relatório de evidências do acompanhamento; o roteiro da fala continua em `docs/demo-script.md`.
- Link check: 0 links relativos quebrados.

### C04: ordem do clone limpo e idempotência da VM

- `scripts/vm/create-victim-vm.sh`: se o domínio existe, sai sem alterar a rede; a rede só é definida se faltar, sem `net-destroy`; dependências verificadas.
- `first-run.md`: VM/rede antes do Wazuh, porque as portas do manager ficam em `192.168.122.1`.
- O clone limpo foi validado em configuração e certificados; a subida completa com uma VM nova não foi executada, e a T49 fica partial.

### C05: importação do workflow do Shuffle

- `scripts/shuffle/import-workflow.sh` alinha `owner`, `org_id`, `execution_org` e branches ao banco atual, corrige o trigger, atualiza o JSON, registra o hook, reinicia o backend, atualiza o `<hook_url>` do manager e valida uma execução.
- O backend escondia o workflow e a API respondia 401 quando o JSON trazia owner/org de outro banco; o restart do backend depois do alinhamento resolveu.
- Teste em banco novo: workflow `389ce749-1ddd-47ce-9dd5-240895c29715`, trigger `32f793e6-1a33-5382-8e0f-dd790dca3bce`, execução `f683706a-0b38-4314-ad18-833a5c2d50a9`, `FINISHED` e `blocked`; a API de execuções passou a responder 200 com 26 execuções.

### C06: cold start do Shuffle e orborus

- `scripts/shuffle/start-stack.sh`: OpenSearch, backend, login, frontend, Tenzir, orborus; remove um `tenzir-node` órfão e reinicia backend/orborus se o líder não assumir.
- Teste no banco novo: a stack subiu, o orborus assumiu a fila e a execução sintética do C05 fechou em `blocked`.

### C07: estabilidade do ambiente completo

- Compose do Wazuh, Suricata e Shuffle com `mem_limit`, logging `json-file` de 10 MB e 3 arquivos; `extra_hosts` morto removido; Tenzir fixado pelo digest.
- `docs/architecture.md` ganhou o envelope de execução: demo, replay e checagem completa.
- Replay do neris na pilha reduzida (Wazuh manager/indexer e Suricata; Shuffle, dashboard e Tenzir parados): 1.054 alertas, 119 de malware (100200), 2 de varredura (100210), nenhum 100290 e indexer `green`, sem restart.

### C08: tratamento de erros, idempotência e dependências

- `setup-response-access.sh`: reinicia o agente e verifica o serviço; a atribuição `VICTIM_SSH_KEY=""` resolve o SC1007.
- `block-ip.sh`: valida cada octeto entre 0 e 255; `999.999.999.999` retorna erro claro, `127.0.0.1` continua recusado.
- `lib.sh`: diretiva `shellcheck shell=bash`.
- `import-dashboards.sh`: falha se o `_import` não retornar `success:true`.
- `wazuh-simulation.sh`: checa `.env`, `jq` e `curl`.
- `start-stack.sh` e `import-workflow.sh`: silenciam os resets esperados do backend; `shellcheck -S warning` limpo em `scripts/`.

### C09: teste de fumaça e fechamento

- `scripts/checks/smoke.sh`: composes, containers, VM, endpoints, agente, regras 100300/100301/100310, portas e uma execução SOAR sintética. Resultado da execução: todos os checks `ok`, `blocked`, 0 workers antes e depois.
- Demo final após as correções: 94 s, alerta 100300 às 01:36:34, bloqueio `blocked`, hydra interrompido sem a senha.
- T54 revalidado com o replay limpo; T49 fica partial até a subida completa do clone; T46, T51 e T55 continuam parciais.

## Dificuldades

- O Shuffle guarda o workflow com `owner` e `org_id` do banco exportado; a API esconde o workflow e a execução responde 401 até o alinhamento e o restart do backend.
- O `tenzir-node` criado pelo orborus conflita com o serviço do compose; o `start-stack.sh` remove o órfão antes de subir.
- O replay completo com dashboard, Shuffle, Tenzir, Suricata e VM reiniciava o indexer; a pilha reduzida do C07 resolveu.
- O `PUT` do workflow do Shuffle perde o trigger; a importação usa POST e ajuste do documento no `workflow-000001`.

## Aprendizados e avisos (handoff)

- O `scripts/shuffle/start-stack.sh` é a ordem de subida do Shuffle; o `import-workflow.sh` é o registro do workflow e do hook.
- O replay do Suricata usa a pilha reduzida; não rodar o replay com o Shuffle e o dashboard no ar no host de 7,6 GB.
- A API de execuções do Shuffle só responde depois do alinhamento de org/owner; a UI e o índice `workflowexecution-*` são a mesma fonte.
- A T49 depende de uma VM nova com agente enrollado para a subida completa do clone; o restante da configuração e dos certificados já foi validado.

## Entregáveis

- Regras e integração ajustadas; scripts `start-stack.sh`, `import-workflow.sh`, `smoke.sh`, `block-ip.sh`, `setup-response-access.sh`; composes com limites/logging; guias, relatórios e status.
- Evidências: logtest, execução `f683706a...`, replay de 1.054 alertas, demo de 94 s e smoke completo.

## Acompanhamento

- As nove correções da revisão foram executadas e verificadas; T54 foi revalidado e T49 ficou partial pela subida completa do clone.
- A dificuldade mais interessante foi a organização do Shuffle, que escondia o workflow e a API de execuções.
- Próximo passo: subida completa do clone limpo e fechamento das pendências de apresentação.
