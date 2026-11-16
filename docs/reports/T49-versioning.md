# T49: Versionar todas as configurações

## Metadados

- Semana: 8
- Atividade: T49
- Prioridade: P0
- Pré-requisitos: T26, T27, T28, T34
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T49: Versionar todas as configurações

Verificação do que vai ao git e teste de clone limpo em `/tmp/soc-clean`, a partir do `develop` com a semana 8 integrada.

| Item | Resultado |
|---|---|
| `.env` dos três composes | fora do git; os `.env.example` entram |
| Certificados do indexer | fora do git (`configs/wazuh/config/wazuh_indexer_ssl_certs/`) |
| Chave de resposta | fora do git (`~/.ssh/victim_demo`) |
| Pcaps e vídeo | fora do git (`assets/pcaps/*.pcap`, `assets/*.mp4`, `assets/media/`) |
| Banco do Shuffle | fora do git (`shuffle-database/` com `.gitignore` próprio) |
| Regras custom, decoders e listas | versionados |
| `agent.conf`, `local_rules.xml`, `suricata_rules.xml` | versionados |
| Workflow do Shuffle e dashboard | versionados (`workflows/`, `dashboards/`) |
| Scripts de ataque, resposta e demo | versionados |
| Documentação | versionada (`architecture.md`, `decisions.md`, relatórios, guias) |

Teste no clone:

```bash
git clone . /tmp/soc-clean
cp configs/{wazuh,suricata,shuffle}/.env.example .../.env
cd configs/wazuh && docker compose config -q         # ok
cd configs/suricata && docker compose config -q      # ok
cd configs/shuffle && docker compose config -q       # ok
cd configs/wazuh && docker compose -f generate-indexer-certs.yml run --rm generator
```

Resultado: os três `compose config` passaram, o gerador criou os 12 certificados e todos os arquivos necessários existem no clone (regras, `agent.conf`, lista de indicadores, workflow, dashboard, scripts, arquitetura e relatórios). `git status` no clone ficou limpo.

A subida completa a partir do clone não foi executada porque a stack em execução ocupa as portas e os volumes; a mesma composição já foi exercitada na partida a frio da T46. O clone é idêntico ao commit validado.

## Dificuldades

- O diretório de certificados do clone fica com dono `root` (o gerador roda como root), o que impede apagar o clone com o usuário comum. A remoção do diretório de teste foi feita por um container auxiliar.
- O `.env.example` do Shuffle tem valores de exemplo; o `compose config` aceita, mas a subida real precisa dos valores preenchidos. O guia de primeira execução cobre isso.
- O banco do Shuffle é um bind mount com `.gitignore` próprio; limpar o conteúdo não remove o `.gitignore`, que é versionado.

## Aprendizados e avisos (handoff)

- O clone limpo precisa do `.env` de cada peça e do gerador de certificados antes de subir; a ordem está no `first-run.md`.
- O Shuffle depende da rede `wazuh_default`, criada pelo compose do Wazuh; o clone deve subir o Wazuh primeiro.
- Os artefatos grandes e os segredos não entram no repo; o que entra é a receita e a versão.

## Entregáveis

- Repositório com as configurações versionadas
- Evidência do clone: `compose config` ok, 12 certificados, arquivos presentes

## Acompanhamento

- O repositório reproduz a configuração a partir de um clone limpo.
- A dificuldade mais interessante foi o dono root dos certificados, que atrapalha a limpeza do clone, não a reprodução.
- Próximo passo: ensaio da demo.
