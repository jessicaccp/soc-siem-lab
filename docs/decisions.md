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

**Decisão:** a integração passa a enviar apenas as regras 100200, 100201 (malware do Suricata) e 100300 (brute force). A 100310, de login de IP em lista, é informativa e não aciona resposta.

**Consequências:** o volume de execuções cai; alertas de varredura e de lista continuam no índice e nos dashboards. Para incluir outra regra na resposta, acrescentar o ID na lista e recriar o manager.

## D13: Heap do OpenSearch do Shuffle em 512 MB (15/11/2026)

**Contexto:** com Wazuh, Shuffle, a vítima de 2 GB e o heap de 1 GB, o OpenSearch do Shuffle e o indexer do Wazuh reiniciaram por pressão de memória (R4).

**Decisão:** o heap do OpenSearch do Shuffle passa de 1 GB para 512 MB. A VM ficou com 1,5 GB via balloon quando necessário.

**Consequências:** o ambiente completo cabe nos 7,6 GB do host e os serviços param de reiniciar. O Shuffle fica mais lento no primeiro start; o índice é pequeno e não guarda os alertas do Wazuh.

## D14: O ID do webhook do Shuffle é gerado na importação (15/11/2026)

**Contexto:** ao criar o workflow em um banco novo, o backend do Shuffle gera um ID de trigger diferente do ID do JSON exportado. A URL no `wazuh_manager.conf` deixa de bater com o webhook.

**Decisão:** após rodar `scripts/shuffle/import-workflow.sh`, copiar a URL impressa para o `<hook_url>` da integração no `wazuh_manager.conf` e recriar o manager. O JSON do repositório é atualizado com o ID vigente para documentar o estado validado.

**Consequências:** a importação em clone limpo tem um passo manual de troca de URL, documentado em `docs/guides/response.md` e `docs/guides/start-shuffle.md`. Um `PUT` de workflow pode perder o trigger; a importação que recria o workflow é a que registra o webhook.

## D15: T43 como spike de exploit ao vivo (15/11/2026)

**Contexto:** no acompanhamento, o professor sugeriu gerar o tráfego malicioso em vez de depender de pcaps prontos. O NIDS do projeto já tem ataques ao vivo (nmap e hydra) e replay de pcap, mas a evidência de exploit/malware vem só do replay.

**Decisão:** manter a T43 como P1, em uma sessão de até 90 minutos, com alvo preferido vsftpd 2.3.4 na VM e fallback Metasploitable2 ou container com vsftpd 2.3.4. A detecção usa uma regra local do Suricata, porque a assinatura ET do vsftpd está comentada no ruleset baixado, e a regra 100220 no Wazuh. A 100220 fica fora da integração do Shuffle, que filtra por `rule_id`; o exploit não aciona a resposta de SSH. O replay continua no projeto como teste determinístico.

**Consequências:** se a detecção ao vivo fechar, a T43 entra como bloco opcional de 1 a 2 minutos na demo e o replay deixa de ser a única evidência de exploit. Se não fechar, o relatório registra a decisão e o projeto atual segue sem mudança. O spike não altera a arquitetura nem o vídeo antes de validar.
