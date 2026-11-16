# Automação dos testes e da apresentação

Scripts para o que pode ser executado sem uma pessoa. O que depende de sala, voz ou de um reboot físico continua manual e está indicado no fim.

## Scripts

| Script | Atividade | O que faz |
|---|---|---|
| `scripts/checks/clone-run.sh` | T49 | Sobe uma stack clonada em projetos Docker separados, com a VM vítima atual, roda o smoke e o replay, e restaura a stack atual |
| `scripts/checks/reboot-test.sh` | T46 | Mede a stack antes e depois de um reboot; `schedule` instala uma unidade de boot para a medição |
| `scripts/checks/presentation.sh` | T55 | Confere o host, o vídeo, o roteiro, os slides e o FAQ; imprime o checklist da sala |
| `scripts/checks/smoke.sh` | C09 | Confere stack, agente, regras, portas e uma execução SOAR sintética |
| `scripts/media/narrate.sh` | T51 | Gera narração sintética com `edge-tts` e mistura no vídeo silencioso |

## Clone (T49)

```bash
scripts/checks/clone-run.sh --dry-run   # mostra o plano, não altera nada
scripts/checks/clone-run.sh             # execução completa; para a stack atual durante o teste
KEEP_CLONE=1 scripts/checks/clone-run.sh
```

O script usa a VM vítima atual e copia a chave do agente do volume `wazuh_wazuh_etc` para o manager do clone. Os projetos do clone são `socclean` (Wazuh) e `shuffleclean` (Shuffle), com a rede `socclean_default` e o banco do Shuffle dentro de `/tmp/soc-clone-run`. A stack atual é parada e restaurada no fim, inclusive em caso de falha.

O teste completo usa a VM atual, não uma VM nova. A subida com uma VM nova continua sendo a próxima evolução: o `create-victim-vm.sh` aceita `VM_NAME`, `VM_IP`, `VM_MAC`, `VM_MEMORY_MB`, `VM_VCPUS` e `VM_DISK_SIZE` e adiciona a reserva de DHCP quando o MAC ainda não está na rede. A remoção da reserva e do disco da VM nova fica manual.

## Reboot (T46)

```bash
scripts/checks/reboot-test.sh before
sudo scripts/checks/reboot-test.sh schedule
sudo reboot
# depois do boot:
cat /var/tmp/soc-reboot-after.log
```

`before` e `after` podem ser rodados sem root; `schedule` cria `/etc/systemd/system/soc-reboot-check.service` e a medição pós-boot roda como o usuário. O reboot em si é uma ação da pessoa; o script automatiza a medição. `cleanup` remove a unidade.

## Apresentação (T55)

```bash
scripts/checks/presentation.sh
```

Confere dashboard, Shuffle, agente, VM, vídeo, roteiro, slides e FAQ. A lista de sala (projetor, tomadas, rede, teste local) é manual; o script só a imprime.

## Narração (T51)

```bash
pip install --user edge-tts
scripts/media/narrate.sh docs/narration.txt assets/demo-narrado.mp4
```

O vídeo silencioso continua em `assets/demo.mp4`. A narração sintética é um plano B; uma gravação humana é preferível. O `edge-tts` usa um serviço online e a voz `pt-BR-FranciscaNeural`; o texto fica em `docs/narration.txt`.

## Ajustes nos scripts existentes

- `scripts/vm/create-victim-vm.sh`: aceita `VM_NAME`, `VM_IP`, `VM_MAC`, `VM_MEMORY_MB`, `VM_VCPUS`, `VM_DISK_SIZE` e `BASE_IMAGE`; se o domínio existir, não altera a rede.
- `scripts/checks/smoke.sh`: aceita `SMOKE_VM`.
- `scripts/shuffle/start-stack.sh`: aceita `WAZUH_NETWORK`.
- `scripts/shuffle/import-workflow.sh`: aceita `WAZUH_MANAGER_CONTAINER` e `WAZUH_MANAGER_COMPOSE_DIR`.
- `scripts/vm/setup-response-access.sh`: reinicia o agente e valida o serviço.
- `scripts/vm/block-ip.sh`: valida cada octeto e recusa loopback.
- `scripts/wazuh/import-dashboards.sh`: falha quando o `_import` não retorna sucesso.
- `scripts/attacks/wazuh-simulation.sh`: checa `.env`, `jq` e `curl`.

## Verificação

```bash
for f in scripts/checks/*.sh scripts/shuffle/*.sh scripts/vm/*.sh scripts/media/narrate.sh; do bash -n "$f"; done
docker run --rm -v "$PWD:/mnt:ro" koalaman/shellcheck:stable -S warning /mnt/scripts/checks/*.sh /mnt/scripts/shuffle/*.sh /mnt/scripts/vm/*.sh
scripts/checks/presentation.sh
scripts/checks/reboot-test.sh before && scripts/checks/reboot-test.sh after
scripts/checks/clone-run.sh --dry-run
```

O `smoke.sh` completo foi executado no ambiente atual; o `clone-run.sh` completo e o reboot físico não foram executados nesta etapa.

## O que continua manual

- Validação física da sala da apresentação.
- Narração humana; a TTS é opcional e depende de `edge-tts`.
- Disparo do reboot do host, mesmo com a medição agendada.
- Subida do clone com uma VM nova e reserva de DHCP própria; o clone atual reusa a VM vítima.
