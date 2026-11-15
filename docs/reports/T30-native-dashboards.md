# T30: Configurar os dashboards nativos do Wazuh

## Metadados

- Semana: 5
- Atividade: T30
- Prioridade: P0
- Pré-requisitos: T06
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T30: Configurar os dashboards nativos do Wazuh

- Visões nativas conferidas e registradas: Home (`/app/wz-home#/overview`), Threat Hunting (`/app/threat-hunting`), File Integrity Monitoring (`/app/file-integrity-monitoring`), MITRE ATT&CK (`/app/mitre-attack`) e Configuration Assessment (`/app/configuration-assessment`).
- Período padrão global ajustado para 7 dias em Advanced Settings, no objeto `config` versão 2.19.5.
- Objetos exportados para `configs/wazuh/dashboards/soc-visualizations.ndjson` e importáveis com `scripts/wazuh/import-dashboards.sh`.
- Prints em `assets/prints/week-05/`: `01-home.png`, `02-security-events.png`, `03-integrity-monitoring.png`, `04-mitre-attack.png`.
- Procedimento e rotas no `docs/guides/dashboards.md`.

A tela de Threat Hunting mostra 4.395 alertas totais, 149 de nível 12 ou acima, 139 falhas de autenticação e 37 sucessos de autenticação na janela de 24 h, com os agentes `wazuh.manager` e `victim` e as técnicas de MITRE acionadas (Password Guessing, SSH, Valid Accounts, Brute Force).

## Dificuldades

- O plugin do Wazuh mantém o próprio padrão de 24 h nas visões nativas; a configuração global de 7 dias vale para Discover e Visualize. O período das visões nativas é trocado no seletor de cada tela, e ficou documentado.
- O ID do objeto `config` é a versão do OpenSearch Dashboards (2.19.5). Em outra versão, o NDJSON precisaria de ajuste; a nota está no guia.
- As rotas do plugin não estavam documentadas no repositório. Foram descobertas pela navegação autenticada, com o `scripts/media/capture-dashboards.js`.

## Aprendizados e avisos (handoff)

- A API de saved objects usa a mesma credencial do dashboard e do indexer (`admin` / senha de `configs/wazuh/.env`), com o header `osd-xsrf: true`.
- A exportação com `excludeExportDetails` gera um objeto por linha, pronta para o `_import` com `overwrite=true`.
- Os prints são gerados por Playwright, com `PW_CORE` e `CHROMIUM` apontando para a instalação local; o script está versionado.

## Entregáveis

- `docs/guides/dashboards.md`
- `configs/wazuh/dashboards/soc-visualizations.ndjson`
- `scripts/wazuh/import-dashboards.sh`
- `scripts/media/capture-dashboards.js`
- `assets/prints/week-05/01-home.png` a `04-mitre-attack.png`

## Acompanhamento

- As cinco visões nativas estão navegáveis, com período padrão definido e prints versionados.
- A dificuldade mais interessante foi a diferença entre o período global e o das visões do plugin, que não segue a configuração.
- Próximo passo: criar as visualizações custom sobre os alertas das semanas 1 a 4.
