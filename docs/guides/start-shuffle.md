# Shuffle standalone (SOAR)

## Objetivo

Subir o Shuffle standalone na máquina SOC: UI em `http://localhost:3001`, API em `http://localhost:5001` e o OpenSearch interno em `https://localhost:9201`. Guia da T18.

## Pré-requisitos

- Docker CE com o plugin Compose (`install-docker.md`).
- Portas 3001, 3443, 5001 e 9201 livres no loopback do host (a 9200 pertence ao indexer do Wazuh).
- Cerca de 2 GB de RAM livres. O compose limita o heap do OpenSearch em 512 MB; o arquivo oficial pede 3 GB, que não cabem junto com o Wazuh e a VM (risco R4).

## Passos

1. Copiar o arquivo de ambiente e preencher as senhas:

```bash
cd configs/shuffle
cp .env.example .env
# Preencher: SHUFFLE_DEFAULT_PASSWORD, SHUFFLE_DEFAULT_APIKEY (UUID de 36 caracteres),
# SHUFFLE_ENCRYPTION_MODIFIER, SHUFFLE_OPENSEARCH_PASSWORD e OPENSEARCH_INITIAL_ADMIN_PASSWORD.
chmod 600 .env
```

2. Subir a stack na ordem correta (OpenSearch, backend, frontend, Tenzir, orborus):

```bash
scripts/shuffle/start-stack.sh
```

O script espera o OpenSearch, espera o login do backend, remove um `tenzir-node` órfão que o orborus possa ter criado, sobe o orborus e, se ele não assumir a fila, reinicia backend e orborus na ordem. O backend cria o usuário administrador a partir das variáveis `SHUFFLE_DEFAULT_*` no primeiro start; no host de laboratório leva cerca de 4 minutos e o script espera até 5 minutos.

3. Acompanhar o primeiro start, se necessário:

```bash
docker compose logs -f backend
# a mensagem final do init é: "Successfully created user admin"
```

4. Acessar a UI em `http://localhost:3001` e entrar com as credenciais de `SHUFFLE_DEFAULT_USERNAME` e `SHUFFLE_DEFAULT_PASSWORD`.

## Verificação

```bash
docker compose ps --format '{{.Name}}\t{{.Status}}\t{{.Ports}}'
# shuffle-backend     Up   127.0.0.1:5001->5001/tcp
# shuffle-frontend    Up   127.0.0.1:3001->80/tcp, 127.0.0.1:3443->443/tcp
# shuffle-opensearch  Up   127.0.0.1:9201->9200/tcp
# shuffle-orborus     Up

curl -sk -u "admin:$SHUFFLE_OPENSEARCH_PASSWORD" https://localhost:9201/_cluster/health
# {"cluster_name":"shuffle-cluster","status":"yellow",...}

curl -s -o /dev/null -w '%{http_code}\n' http://localhost:3001
# 200

curl -s -X POST http://localhost:5001/api/v1/login -H 'Content-Type: application/json' \
  -d "{\"username\":\"$SHUFFLE_DEFAULT_USERNAME\",\"password\":\"$SHUFFLE_DEFAULT_PASSWORD\"}" | head -c 60
# {"success":true,...

docker stats --no-stream --format '{{.Name}}\t{{.MemUsage}}'
# shuffle-opensearch ~1,2 GiB | shuffle-backend ~45 MiB | shuffle-orborus ~50 MiB | shuffle-frontend ~6 MiB
```

O cluster fica `yellow` no estado estável: o Shuffle cria os índices com uma réplica e o cluster tem um nó só, então as réplicas ficam sem alocar. As primárias ficam ativas e a UI funciona; o `green` aparece apenas nos primeiros segundos, antes de o backend criar os índices.

## Parada e limpeza

```bash
docker compose stop           # para os containers, mantém os dados
docker compose down           # remove os containers e a rede, mantém os dados
rm -rf shuffle-database/*     # apaga o banco do Shuffle (usuário, workflows, execuções)
```

Os containers de execução (`worker-<uuid>` e `Shuffle-Tools_1-2-0_<nó>_<execução>`) são criados pelo orborus. Com `CLEANUP=true` no compose e `SHUFFLE_CONTAINER_AUTO_CLEANUP=true` no `.env`, eles são removidos ao fim de cada execução; uma execução completa deixou zero containers (T48). O subflow interno de health do Shuffle pode deixar um `shuffle-subflow` para trás; o `start-stack.sh` remove os órfãos antes de subir. Se sobrar algum após uma interrupção, `docker container prune -f` limpa os parados e `docker rm -f` remove um worker ainda em execução.

## Modo de execução dos workers

O `docker-compose.yml` oficial pede `SHUFFLE_SWARM_CONFIG=run` no orborus, que cria os workers como serviços do Docker Swarm e precisa da rede overlay `shuffle_swarm_executions`. A máquina SOC não tem Swarm ativo (`docker info` responde `Swarm: inactive`), então essa rede não é criada, o container do Tenzir não sobe e nenhuma execução sai da fila. O projeto usa `SHUFFLE_SWARM_CONFIG=false` no `.env`, valor que o compose lê na variável do orborus: nesse modo os workers rodam como containers comuns, na rede do compose.

Consequências:

- O `tenzir-node`, que o orborus sobe para o pipeline de logs, passou a ser declarado no compose do projeto; a seção "Container do Tenzir" tem a causa da falha, o procedimento e o estado validado. O projeto não usa pipelines e as execuções não dependem dele.
- Depois de recriar o container do orborus, o backend recusa a fila por cerca de 90 segundos com `Orborus UUID mismatch`, até o failover trocar o líder. Nesse intervalo as execuções ficam paradas em `EXECUTING`.

## Container do Tenzir

O orborus sobe um container do Tenzir por conta própria, para o recurso de pipeline de logs do Shuffle 2.2.x. O projeto não usa pipelines, e essa criação não funciona neste ambiente: o orborus publica a porta `1514`, que já pertence ao manager do Wazuh, a criação falha, o container fica sem rede e o orborus registra erro em cada ciclo (`Bind for :::1514 failed: port is already allocated`). Mesmo sem rede o container roda e consome memória sem responder a nada: 212 MB logo após subir e 435 MB cerca de uma hora depois.

O serviço passou a ser declarado em `configs/shuffle/docker-compose.yml`, com o mesmo entrypoint, o mesmo comando, o mesmo usuário e a mesma rede que o orborus usa, criada pelo compose com o nome fixo `tenzir-network`, mais o limite de 1 GB e a política `unless-stopped` do compose. Encontrando um container com esse nome já em execução, o orborus não cria outro e para de logar erro.

Verificação:

```bash
docker compose ps tenzir                                        # running
docker inspect --format '{{.HostConfig.Memory}}' tenzir-node     # 1073741824
docker logs shuffle-orborus 2>&1 | grep -i tenzir                # nenhum erro novo
docker exec shuffle-orborus sh -c 'wget -qO- --timeout=5 http://tenzir-node:5160/api/v0/ping'
# o servidor responde, com HTTP 404 nesse caminho; o que importa é resolver o nome e conectar
```

Estado validado (27/09/2026): container `running`, sem reinícios, 487 MB de 1 GB, 12% de CPU, e nenhum erro novo do orborus depois da subida sob o compose.

O `docker compose stop tenzir` volta ao comportamento anterior: o orborus tenta criar o dele e falha com o conflito da porta `1514`. Se em uma subida o orborus criar o container antes do compose, o container dele fica sem rede e o nosso não sobe por conflito de nome: remover com `docker rm -f tenzir-node` e subir de novo com `docker compose up -d tenzir`.

## Workflow de resposta a brute force (T20)

A definição fica versionada em `configs/shuffle/workflows/brute-force-response.json`, exportada do banco do Shuffle. Para registrar o workflow e o webhook em uma instância limpa:

```bash
scripts/shuffle/import-workflow.sh
# workflow: brute-force-response (<id do workflow>)
# trigger:  <id do trigger>
# execução: <id> FINISHED / blocked
```

O script lê o usuário e a organização atuais, cria o workflow se ele não existir (ou usa o existente pelo nome), alinha `org_id`, `owner` e `execution_org`, corrige o `source_id` do branch do webhook para o trigger vigente, atualiza o JSON exportado, registra o hook, reinicia o backend para recarregar a organização, atualiza o `<hook_url>` do manager e valida uma execução sintética. O `PUT` do workflow pode perder o trigger; a importação usa o POST e o ajuste do documento no índice `workflow-000001`.

O id do hook é o id do trigger, porque a URL é `POST /api/v1/hooks/webhook_<id>` (44 caracteres, com o prefixo). O backend esconde o workflow se o `owner` ou a organização do JSON forem de outro banco; por isso o script alinha os dois antes de recarregar.

| Nó | App e ação | Papel |
|---|---|---|
| `Webhook` | trigger do tipo WEBHOOK | recebe o alerta do Wazuh |
| `parse_alert` | Shuffle Tools, `execute_python` | lê o alerta de `$exec.all_fields` e extrai `rule_id`, `level`, `description`, `srcip` e `agent` |
| `run_active_response` | Shuffle Tools, `execute_python` | chama a API do Wazuh e dispara o AR `block-ssh` para o `srcip` |
| `log_response` | Shuffle Tools, `repeat_back_to_me` | registra a resposta no histórico da execução |

O ramo segue `parse_alert` -> `run_active_response` -> `log_response`, sempre com a condição de nível maior que 11 no primeiro salto. O nó de resposta precisa do Wazuh no ar; a API é chamada em `https://192.168.122.1:55000` com o usuário `wazuh-wui`. O procedimento completo, com o teste do bloqueio, está em `response.md`.

O `parse_alert` recebe o objeto de alerta inteiro em `all_fields` e monta os campos em JSON no `print`; o `execute_python` devolve esse JSON dentro de `message`, e é por isso que as referências seguintes são `$parse_alert.message.<campo>`. O IP de origem sai de `data.srcip` (alertas de agente) ou de `data.src_ip` (alertas do Suricata), o que cobre as duas origens sem mudar o workflow.

O ramo entre `parse_alert` e `run_active_response` tem uma condição: `$parse_alert.message.level` maior que `11`, ou seja, só segue com severidade de nível 12 ou mais. Abaixo disso os nós seguintes são marcados como `SKIPPED`, com a razão `Minimum of one branch's conditions must be correct to continue`.

Teste do webhook, sem depender do manager:

```bash
curl -s -X POST http://localhost:3001/api/v1/hooks/webhook_<id do trigger> \
  -H 'Content-Type: application/json' \
  -d '{"severity":3,"title":"sshd: brute force","rule_id":"5763",
       "all_fields":{"rule":{"id":"5763","level":12},"agent":{"name":"victim"},
       "data":{"srcip":"192.168.122.1"}}}'
# {"success": true, "execution_id": "..."}
```

No histórico do workflow, o alerta de nível 12 fecha com `parse_alert` e `log_response` em `SUCCESS`; o de nível 5 fecha com `log_response` em `SKIPPED`.

## Integração do Wazuh (T21)

O manager encaminha os alertas de nível 12 ou mais para o webhook do workflow. O bloco fica em `configs/wazuh/config/wazuh_cluster/wazuh_manager.conf`:

```xml
  <integration>
    <name>shuffle</name>
    <hook_url>http://shuffle-frontend/api/v1/hooks/webhook_<trigger gerado pela importação></hook_url>
    <rule_id>100300,100301</rule_id>
    <alert_format>json</alert_format>
  </integration>
```

O `shuffle-frontend` entra na rede `wazuh_default` (external no compose do Shuffle), então o manager resolve o nome do container e chama a porta 80 interna; a publicação 3001 no host fica restrita ao loopback, para o navegador. A rede `wazuh_default` precisa existir: subir o Wazuh antes do Shuffle. Para aplicar, recriar o manager:

```bash
cd configs/wazuh && docker compose up -d wazuh.manager
docker exec wazuh-wazuh.manager-1 grep -i 'Enabling integration' /var/ossec/logs/ossec.log | tail -1
# 2026/09/26 ... wazuh-integratord: INFO: Enabling integration for: 'shuffle'.
```

Conferência de alcance, sem disparar execução:

```bash
docker exec wazuh-wazuh.manager-1 sh -c \
  'curl -s -o /dev/null -w "%{http_code}\n" http://shuffle-frontend/'
# 200
```

Quais alertas acionam: as regras de brute force de SSH (`100300` e `100301`), que são as que o `block-ssh` responde. As regras de malware do Suricata (`100200` e `100201`) continuam no índice e no dashboard, mas não acionam o bloqueio de SSH. A varredura (`100210` a `100212`), a lista (`100310`, nível 6) e as built-in de autenticação (5760/5720/5763) ficam fora da resposta.

## Notas

- Origem: `docker-compose.yml` do repositório [Shuffle/Shuffle](https://github.com/Shuffle/Shuffle), tag `v2.2.1`, a última estável (o `master` está em `2.3.0-rc2`). O antigo repositório `Shuffle/shuffle-docker` não existe mais. As imagens estão fixadas em `2.2.1`, inclusive a do worker usada pelo orborus.
- Diferenças em relação ao arquivo oficial: heap do OpenSearch de 512 MB em vez de 3 GB, porta 9201 no host em vez de 9200, `SHUFFLE_SWARM_CONFIG` vindo do `.env`, o serviço `tenzir` declarado no compose em vez de criado pelo orborus e remoção dos serviços comentados (cadvisor, memcached, docker-socket-proxy).
- O primeiro start precisa de internet: o orborus baixa a imagem do worker e o backend monta as imagens dos apps padrão (`frikky/shuffle:<app>_<versão>`), que ficam no cache do Docker e servem às execuções seguintes.
- Trocar `SHUFFLE_DEFAULT_PASSWORD`, `SHUFFLE_DEFAULT_APIKEY` ou a senha do OpenSearch depois do primeiro start não altera o usuário já gravado no banco: nesse caso, limpar `shuffle-database/` e subir de novo.
- O usuário administrador é criado pelo backend a partir do `.env`, sem etapa de registro por e-mail na UI.
- Os dados ficam em `shuffle-database/`, `shuffle-apps/` e `shuffle-files/`, ignorados pelo git.
