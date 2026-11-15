# T24: Gerar ataques reais (nmap, hydra)

## Metadados

- Semana: 4
- Atividade: T24
- Prioridade: P0
- Pré-requisitos: T19, T12
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T24: Gerar ataques reais (nmap, hydra)

- `scripts/attacks/attacker.dockerfile`: imagem Alpine 3.22 com nmap, nmap-scripts, hydra e openssh-client. As ferramentas rodam em container com `--network host`, então a origem do ataque é a própria máquina SOC (`192.168.122.1`), visível ao Suricata na `virbr0`.
- `scripts/attacks/lib.sh`: construção da imagem sob demanda, execução no container e acesso ssh à vítima, com chave de T33 quando existir e senha de teste até lá.
- `scripts/attacks/nmap-scan.sh`: varredura SYN com detecção de serviço em todas as portas TCP. Executado duas vezes, 9,74 s e 10,17 s por rodada.
- `scripts/attacks/hydra-ssh.sh`: força bruta de SSH com 20 senhas e 4 tarefas paralelas. Quatro rodadas; em todas o par `victim` / `victim123` foi encontrado no fim da wordlist.
- `scripts/attacks/passwords.txt`: wordlist de laboratório, com a senha real na última posição para gerar falhas antes do acerto.
- `docs/guides/attacks.md`: comandos, regras esperadas por cenário e limpeza.

Saída da varredura: 22/tcp aberta com OpenSSH 8.9p1 Ubuntu e 80/tcp com Apache 2.4.52, 65.533 portas fechadas. A varredura gerou alerta de rede (regra 100210, ET SCAN Possible Nmap User-Agent Observed) e a força bruta gerou as regras de sshd 5760, 5763 e 40112.

## Dificuldades

- A imagem Alpine com o pacote `nmap` não trazia os scripts NSE, e o `-sV` abortava com `could not locate nse_main.lua`. Resolvido com o pacote `nmap-scripts`.
- O hydra retorna código diferente de zero quando encontra a senha; o `set -e` encerrava o script antes de mostrar o resultado. O status passou a ser lido da saída, com `|| true`.
- `nmap` e `hydra` não estão instalados no host e o usuário não tem sudo sem senha. A saída foi empacotar as duas ferramentas na imagem do projeto, o que também deixou a versão reprodutível.

## Aprendizados e avisos (handoff)

- O container de ataque precisa de `--network host` para sair pela ponte e ser visto pelo Suricata. Com bridge padrão a origem seria o IP do container, fora de `192.168.122.0/24`.
- A primeira execução de cada script constrói a imagem `soc-siem/attacker` (94 MB). Depois disso, a rodada leva cerca de 10 s.
- A wordlist não é um segredo: a senha da vítima já está documentada em `docs/guides/victim-vm.md` e o ambiente é de laboratório. Ainda assim, não reutilizar esse arquivo fora do laboratório.

## Entregáveis

- `scripts/attacks/attacker.dockerfile`
- `scripts/attacks/lib.sh`
- `scripts/attacks/nmap-scan.sh`
- `scripts/attacks/hydra-ssh.sh`
- `scripts/attacks/passwords.txt`
- `docs/guides/attacks.md`

## Acompanhamento

- Ataques reais reproduzíveis, saindo da máquina SOC e visíveis ao Suricata, com varredura e força bruta contra a VM.
- A dificuldade mais interessante foi o ambiente sem sudo no host: rodar as ferramentas em container resolveu o problema e fixou as versões.
- Próximo passo: conferir no dashboard quais regras built-in dispararam com esses ataques.
