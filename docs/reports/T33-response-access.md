# T33: Preparar o acesso SSH por chave à VM vítima

## Metadados

- Semana: 6
- Atividade: T33
- Prioridade: P0
- Pré-requisitos: T20, T19
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T33: Preparar o acesso SSH por chave à VM vítima

- `scripts/vm/setup-response-access.sh`: gera a chave `~/.ssh/victim_demo` (ed25519, sem passphrase), cria o usuário `responder` com senha bloqueada, instala a chave em `authorized_keys`, copia os scripts de bloqueio e cria o sudoers restrito.
- `scripts/vm/block-ip.sh`: bloqueio manual de `tcp/22` para um IPv4, com validação e proteção contra loopback; instalado em `/usr/local/sbin/block-ip`.
- `scripts/vm/block-ssh-ar.sh`: script de Active Response, instalado em `/var/ossec/active-response/bin/block-ssh`; lê o JSON do AR, valida o `srcip`, bloqueia `tcp/22` e agenda a remoção em 180 s.
- `/etc/sudoers.d/soc-response`: `responder ALL=(root) NOPASSWD: /usr/local/sbin/block-ip`, validado com `visudo -cf`.
- Teste real: `ssh -i ~/.ssh/victim_demo responder@192.168.122.50 'sudo /usr/local/sbin/block-ip block 198.51.100.10'` e o `unblock` correspondente, ambos com saída `ssh block/unblock for 198.51.100.10`.
- Fingerprint da chave: `SHA256:LcS57/OJ06vOhI1pRrKqntcgwE7fD0lKD2PSqmX3/QE soc-response (ED25519)`.

A chave privada fica no host, fora do repositório. O usuário `responder` não aceita senha; só a chave e o comando de bloqueio.

## Dificuldades

- `scripts/attacks/lib.sh` passou a preferir a chave para qualquer usuário da vítima, e o primeiro `setup` falhou ao tentar autenticar como `victim` com a chave do `responder`. A lib passou a usar a chave só quando `VICTIM_USER` é o usuário de resposta.
- O `setsid -w` usado no acesso por senha não existe no BusyBox da imagem de ataque. O caminho por senha continuou com `setsid -w` no host, e a versão em container usa o ssh direto com `SSH_ASKPASS_REQUIRE=force`.
- O `block-ssh` como script shell não roda como AR até o agente aceitar scripts próprios. A verificação de CA foi desligada (`<ca_verification>no</ca_verification>`) e o comando foi declarado no `agent.conf` centralizado; o detalhe está na T36.
- O bloqueio de `tcp/22` é intencional: bloquear todo o tráfego derrubaria a conexão do agente com o gerente e impediria a remoção do próprio bloqueio.

## Aprendizados e avisos (handoff)

- A chave é `~/.ssh/victim_demo`; o script a gera se não existir, mas não a versiona. Em outro host, rodar o `setup` de novo.
- O `sudo` do `responder` só aceita `/usr/local/sbin/block-ip`; qualquer outro comando é negado. O script valida o IPv4 e recusa `127.0.0.1`.
- O `block-ip` manual é para teste e limpeza; a resposta automática usa o `block-ssh` no AR.
- O `setup` também desliga a verificação de CA do agente. Sem isso, o AR custom não executa.

## Entregáveis

- `scripts/vm/setup-response-access.sh`
- `scripts/vm/block-ip.sh`
- `scripts/vm/block-ssh-ar.sh`
- `docs/guides/response.md`

## Acompanhamento

- Acesso por chave e bloqueio manual funcionando, com o segredo fora do git.
- A dificuldade mais interessante foi conciliar o usuário de resposta restrito com o mesmo caminho de SSH usado pelos ataques.
- Próximo passo: ligar o bloqueio ao workflow do Shuffle.
