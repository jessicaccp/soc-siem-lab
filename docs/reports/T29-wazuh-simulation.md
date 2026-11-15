# T29: Rodar a simulação de ataques do Wazuh

## Metadados

- Semana: 4
- Atividade: T29
- Prioridade: P0
- Pré-requisitos: T10
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T29: Rodar a simulação de ataques do Wazuh

- `scripts/attacks/wazuh-simulation.sh`: executa, como root na vítima, criação de usuário, grupo, remoção de usuário, bloqueio de senha, entrada em `/etc/sudoers.d`, executável em `/etc` e cron em `/etc/cron.d`.
- O script roda por ssh com `sudo -S`, sem senha interativa, usando o mesmo caminho de acesso da T24.
- No fim, pede uma varredura de syscheck pela API do manager (`PUT /syscheck?agents_list=001`), para os alertas de integridade não esperarem o ciclo de 12 h. As credenciais vêm de `configs/wazuh/.env`, fora do git.

Resultado em 15/11/2026 22:08, janela de 2 minutos: 60 alertas, com 550 (checksum alterado, 15), 5501, 5502, 5402, 5715, 553 (arquivo removido), 554 (arquivo adicionado), 5901, 5902 e 5903 (grupo e usuário criados e removido). A variedade cobre contas, permissões e integridade de arquivos.

## Dificuldades

- A primeira versão reiniciava o agente para forçar a varredura de syscheck. As alterações feitas antes do restart não geraram alerta de integridade, porque a varredura sobe junto com o agente e os eventos se perdem antes da conexão com o manager. Resolvido pedindo a varredura pela API depois das mudanças, com o agente já conectado.
- O usuário não pode ler `/var/ossec` da vítima; a inspeção do `ossec.conf` e dos logs exigiu `sudo`.
- O `scan_on_start` sozinho não garante a varredura depois de uma alteração recente; a chamada explícita à API é o caminho determinístico.

## Aprendizados e avisos (handoff)

- A simulação altera o estado da vítima. O snapshot `clean-install` (`docs/guides/victim-vm.md`) é o ponto de retorno, ou a limpeza manual do `docs/guides/attacks.md`.
- A API do manager exige dois passos: `POST /security/user/authenticate` com o usuário `wazuh-wui` e depois `PUT /syscheck?agents_list=001` com o token.
- O `agents_list` vai como query string, não no corpo: o corpo com `agent_list` retorna erro de esquema.

## Entregáveis

- `scripts/attacks/wazuh-simulation.sh`
- `docs/guides/attacks.md` com limpeza e conferência
- Evidência: 60 alertas HIDS em 2 minutos, 10 IDs de regra distintos

## Acompanhamento

- A variedade de alertas HIDS necessária para a demonstração está disponível em um comando.
- A dificuldade mais interessante foi o alerta de syscheck que sumia quando a varredura começava junto com o agente.
- Próximo passo: seguir para os dashboards, começando pelos nativos do Wazuh.
