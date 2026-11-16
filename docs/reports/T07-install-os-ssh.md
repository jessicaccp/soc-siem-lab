# T07: Instalar o SO na VM e liberar o acesso ssh

## Metadados

- Semana: 2
- Atividade: T07
- Prioridade: P0
- Pré-requisitos: T05
- Status: done
- Data de conclusão: 15/09/2026

## Resumo do que foi feito

### T07: Instalar o SO na VM e liberar o acesso ssh

- O sistema operacional é a cloud image Ubuntu 22.04 LTS aplicada pelo cloud-init na T05; a instalação interativa não é usada porque o host é headless.
- `openssh-server` presente na imagem: `1:8.9p1-3ubuntu0.17`.
- Acesso por senha validado a partir da máquina SOC, sem terminal interativo, com `SSH_ASKPASS` e `SSH_ASKPASS_REQUIRE=force`: usuário `victim`, hostname `victim`, grupos `victim adm sudo`, interface `enp1s0` em `192.168.122.50/24`.
- `sudo` exige senha (`sudo -n true` retorna `sudo: a password is required`), condição da fragilidade usada na T26.
- IP fixo confirmado após reinício pela reserva de DHCP do MAC `52:54:00:2b:1f:10`.
- Snapshot `clean-install` criado com a VM desligada, antes do agente, dos serviços frágeis e dos ataques.

A criação do disco, da rede e do cloud-init está no relatório da T05; este relatório cobre a validação do SO e do acesso ssh.

## Dificuldades

- O teste de senha precisava ser não interativo e o `sshpass` não está instalado. Resolvido com `SSH_ASKPASS` e um script temporário com a senha, sem instalar pacote.
- O IP da VM não pode ser obtido com `virsh domifaddr --source arp` no kernel do WSL2; a conferência usa o lease do dnsmasq (`virsh net-dhcp-leases default`).
- O `sudo` com senha foi confirmado com `sudo -n true`; a fragilidade é intencional e será usada pelos ataques.

## Aprendizados e avisos (handoff)

- Acesso: `ssh victim@192.168.122.50`, senha `victim123` (a mesma do `sudo`).
- O snapshot `clean-install` é o ponto de retorno antes do agente e dos ataques; reverter descarta tudo o que veio depois.
- O IP é fixo por reserva de DHCP; um reboot da VM mantém `192.168.122.50`.
- O relatório da T05 é o detalhe da criação da VM; este é o da validação do SO e do ssh.

## Entregáveis

- `docs/reports/T07-install-os-ssh.md`
- Evidência no relatório da T05 e no `docs/guides/victim-vm.md`

## Acompanhamento

- O SO e o acesso ssh estão validados, com IP fixo e ponto de retorno limpo.
- A dificuldade mais instrutiva foi o login não interativo sem `sshpass`.
- Próximo passo: T08, liberar as portas do Wazuh.
