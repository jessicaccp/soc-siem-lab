# T47: Teste de resiliência da VM (reboot e reconexão do agente)

## Metadados

- Semana: 8
- Atividade: T47
- Prioridade: P0
- Pré-requisitos: T10, T06
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T47: Teste de resiliência da VM (reboot e reconexão do agente)

Reboot a frio da VM com `virsh reboot victim`, em 15/11/2026:

| Evento | Horário (UTC) | Desde o início |
|---|---|---|
| Início | 23:27:34 | 0 s |
| VM respondendo a ping | 23:27:37 | 3 s |
| SSH da vítima disponível | 23:28:55 | 81 s |
| Agente `victim` Active no manager | 23:29:18 | 104 s |
| Syscheck: início da varredura | 23:28:57 | 83 s |
| Syscheck: fim da varredura | 23:29:10 | 96 s |

O agente reconecta sozinho ao manager, o syscheck re-arma com `scan_on_start` e a varredura termina em 13 s. A VM voltou com 1,5 GB de memória atual (o balloon persistiu no domínio) e o IP fixo `192.168.122.50`.

## Dificuldades

- O ping responde antes do SSH e do agente, então o teste de prontidão não pode ser o ping. O critério usado foi `ssh` autenticado e `agent_control` Active.
- O reboot do domínio não redefine a memória do balloon; o `setmem` anterior continuou valendo.
- A varredura de syscheck roda junto com a subida do agente; os alertas de integridade gerados no intervalo podem aparecer depois, mas o serviço re-arma sem intervenção.

## Aprendizados e avisos (handoff)

- O tempo até o SSH (cerca de 80 s) é o que importa para a demo; o agente volta cerca de 20 s depois.
- Se o agente não voltar, conferir `systemctl status wazuh-agent` e o log `ossec.log` na VM; a reconexão automática depende do `client.keys` intacto.
- O snapshot `clean-install` continua sendo o ponto de retorno, mas um reboot normal não o consome.

## Entregáveis

- Medições acima.
- `docs/guides/victim-vm.md` com o procedimento de reboot e verificação.

## Acompanhamento

- A VM reinicia e o agente volta sozinho, com syscheck re-armado.
- A dificuldade mais interessante foi separar ping de prontidão real.
- Próximo passo: reduzir a exposição da stack.
