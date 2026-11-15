# T26: Criar regra custom de brute force

## Metadados

- Semana: 4
- Atividade: T26
- Prioridade: P0
- Pré-requisitos: T25
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T26: Criar regra custom de brute force

- `configs/wazuh/config/wazuh_cluster/local_rules.xml`, regra 100300: nível 12, 5 falhas da mesma origem em 300 s, com `ignore` de 120 s para não repetir a cada nova falha.
- A regra é filha da 5760 (sshd authentication failed) e usa `same_source_ip`.
- `configs/wazuh/docker-compose.yml` monta o arquivo em `/var/ossec/etc/rules/local_rules.xml`, somente leitura, e o manager recria o container para carregar as regras.
- Teste com `wazuh-logtest`: cinco linhas de `Failed password` da origem `192.168.122.2` (fora da lista de indicadores). As quatro primeiras geraram 5760 nível 5 e a quinta gerou 100300 nível 12.
- Teste com ataque real de hydra às 22:13:12: a regra 100300 disparou no quinto erro, nível 12, origem `192.168.122.1`, usuário `victim`.

A decisão de limiar da pergunta em aberto foi mantida: o `<level>` da integração com o Shuffle continua 12 e a regra custom sobe para 12, em vez de baixar o limiar da integração. Assim o SOAR não é acionado por qualquer falha de senha isolada.

## Dificuldades

- No primeiro teste real a 100300 não disparou: a regra de lista da T27, que estava em nível 12 para toda falha, vencia a corrida entre as regras irmãs. O diagnóstico e a correção estão no relatório da T27; aqui ficou a confirmação de que a 100300 dispara quando é a única regra de nível 12 no evento.
- O log do manager mostrou `Invalid frequency: 1. Must be higher than 1` ao testar a regra de lista com `frequency="1"`. A validação do Wazuh recusa 1 e o container não sobe o analysisd; a regra de lista mudou de abordagem na T27.
- Cada alteração de regra exige recriar o container do manager, não basta reiniciar: `docker compose up -d --force-recreate wazuh.manager`.

## Aprendizados e avisos (handoff)

- O `ignore` só tem efeito em regras com `frequency`; em regra simples ele é aceito na configuração e ignorado na avaliação.
- Regras irmãs competem pelo alerta: quando duas regras casam com o mesmo evento, o Wazuh emite a de maior nível e, no empate, a que vence a ordem de avaliação. Isso importa para a T27.
- Para validar rapidamente sem esperar ataque, usar `docker exec -i wazuh-wazuh.manager-1 /var/ossec/bin/wazuh-logtest` com linhas de log reais.
- Nível 12 aciona a integração com o Shuffle; com o Shuffle parado, o log do manager mostra erro de conexão em `wazuh-integratord`, o que é esperado.

## Entregáveis

- `configs/wazuh/config/wazuh_cluster/local_rules.xml` com a regra 100300.
- `configs/wazuh/docker-compose.yml` com o volume da regra.
- Evidência nos alertas: regra 100300, nível 12, em 15/11/2026 22:13:12.

## Acompanhamento

- Brute force de SSH passa a chegar ao SOAR no quinto erro, antes de a senha ser descoberta.
- A dificuldade mais interessante foi a corrida entre regras irmãs, que fez a regra de brute force desaparecer enquanto a regra de lista disparava em toda tentativa.
- Próximo passo: criar a regra de lista de indicadores sem gerar rajada de alertas.
