# Decisões técnicas

Registro das decisões que não são óbvias pelo código. Cada entrada tem a data, o contexto, a escolha e o custo. As decisões de arquitetura iniciais continuam no `ROADMAP.md` (D1 a D10).

## D11: Divisão de papéis da resposta automática (15/11/2026)

**Contexto:** a T34 pedia um nó no Shuffle que abrisse SSH na vítima e bloqueasse o IP. O Shuffle 2.2.1 não tem app de SSH instalado, e colocar a chave privada dentro do workflow exportado exporia o segredo no repositório.

**Decisão:** o bloqueio é feito no endpoint por um Active Response custom, `block-ssh`, e o Shuffle orquestra: recebe o alerta, decide, chama a API do Wazuh para disparar o AR e registra o resultado na execução. O mesmo AR também é disparado nativamente pela regra 100300, como resposta imediata e fallback se o Shuffle estiver fora.

**Consequências:**
- O comando bloqueia apenas `tcp/22` por 180 s e se remove sozinho. Bloquear todo o tráfego derrubaria a conexão do agente com o manager e o próprio AR de remoção.
- A chave SSH da T33 fica fora do workflow, no host, para administração e testes.
- Há dois caminhos para o mesmo bloqueio. O `iptables -C` evita regra duplicada; os dois temporizadores de remoção são inofensivos.
- Se o Shuffle estiver fora, o endpoint ainda é bloqueado pela regra 100300.

## D12: Filtro da integração por regra (15/11/2026)

**Contexto:** a integração do Wazuh com o Shuffle enviava todo alerta de nível 12 ou superior. Com o replay de pcap e os logins de teste, isso gerou mais de 100 execuções e uma fila que atrasou a resposta em minutos.

**Decisão:** a integração passa a enviar apenas as regras 100300 e 100301 (brute force de SSH). As regras de malware 100200/100201 continuam no índice e no dashboard, mas não acionam o `block-ssh`: a ação é específica de SSH e não faz sentido para um endereço de C2. A 100310, de login de IP em lista, é informativa e não aciona resposta.

**Consequências:** o volume de execuções cai; alertas de varredura e de lista continuam no índice e nos dashboards. Para incluir outra regra na resposta, acrescentar o ID na lista e recriar o manager.

## D13: Heap do OpenSearch do Shuffle em 512 MB (15/11/2026)

**Contexto:** com Wazuh, Shuffle, a vítima de 2 GB e o heap de 1 GB, o OpenSearch do Shuffle e o indexer do Wazuh reiniciaram por pressão de memória (R4).

**Decisão:** o heap do OpenSearch do Shuffle passa de 1 GB para 512 MB. A VM ficou com 1,5 GB via balloon quando necessário.

**Consequências:** o ambiente completo cabe nos 7,6 GB do host e os serviços param de reiniciar. O Shuffle fica mais lento no primeiro start; o índice é pequeno e não guarda os alertas do Wazuh.

## D14: O ID do webhook do Shuffle é gerado na importação (15/11/2026)

**Contexto:** ao criar o workflow em um banco novo, o backend do Shuffle gera um ID de trigger diferente do ID do JSON exportado. A URL no `wazuh_manager.conf` deixa de bater com o webhook.

**Decisão:** o `scripts/shuffle/import-workflow.sh` alinha o workflow ao usuário e à organização atuais (o JSON exportado carrega `owner`, `org_id` e `execution_org` de outro banco), corrige o `source_id` do branch para o trigger vigente, atualiza o `<hook_url>` do `wazuh_manager.conf`, reinicia o backend para recarregar a organização e valida uma execução sintética. O JSON do repositório é atualizado com os IDs vigentes.

**Consequências:** a importação em clone limpo não tem mais cópia manual de URL. O `PUT` de workflow pode perder o trigger e a API de execuções responde 401 enquanto o `owner` ou a organização não são alinhados; a importação usa POST e o ajuste do documento no índice `workflow-000001`, seguido do restart do backend. O backend e o orborus precisam subir na ordem de `scripts/shuffle/start-stack.sh`.

## D15: T43 como spike de exploit ao vivo (15/11/2026)

**Contexto:** no acompanhamento, o professor sugeriu gerar o tráfego malicioso em vez de depender de pcaps prontos. O NIDS do projeto já tem ataques ao vivo (nmap e hydra) e replay de pcap, mas a evidência de exploit/malware vem só do replay.

**Decisão:** manter a T43 como P1, em uma sessão de até 90 minutos, com alvo preferido vsftpd 2.3.4 na VM e fallback Metasploitable2 ou container com vsftpd 2.3.4. A detecção usa uma regra local do Suricata, porque a assinatura ET do vsftpd está comentada no ruleset baixado, e a regra 100220 no Wazuh. A 100220 fica fora da integração do Shuffle, que filtra por `rule_id`; o exploit não aciona a resposta de SSH. O replay continua no projeto como teste determinístico.

**Consequências:** se a detecção ao vivo fechar, a T43 entra como bloco opcional de 1 a 2 minutos na demo e o replay deixa de ser a única evidência de exploit. Se não fechar, o relatório registra a decisão e o projeto atual segue sem mudança. O spike não altera a arquitetura nem o vídeo antes de validar.

## D16: Notificação da resposta e nível da regra 100310 (15/11/2026)

**Contexto:** o T34 pedia uma notificação por e-mail ou chat; o workflow grava a mensagem na execução do Shuffle, sem canal externo. A regra 100310, de login de IP em lista, disparava em todo login do usuário `responder`, que usa o mesmo IP da máquina SOC: 84 alertas nível 12 em 24 h, todos legítimos.

**Decisão:** no laboratório, a notificação e o registro da resposta são a execução do Shuffle, com o nó `log_response`; não há e-mail nem chat externo. A 100310 passa a nível 6 e só casa o usuário `victim`, o que mantém o teste da T27 e remove o ruído do usuário de resposta. O escopo do T34 fica registrado como registro e notificação no Shuffle, sem canal externo.

**Consequências:** a tela de execuções do Shuffle é a evidência da notificação. Se o projeto precisar de e-mail ou chat, isso vira uma atividade separada, com um provedor e uma credencial. A 100310 deixa de ser um alerta crítico no dashboard.
