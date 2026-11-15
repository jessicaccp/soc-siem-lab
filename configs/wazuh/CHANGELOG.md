# Changelog das regras do Wazuh

Alterações nas regras custom, com a evidência que motivou cada ajuste. As regras ficam em `config/wazuh_cluster/local_rules.xml` e `config/wazuh_cluster/suricata_rules.xml`.

## 15/11/2026 (T40, T41)

- **100290 (nova, nível 0):** descarta as assinaturas internas do Suricata (`^SURICATA `), que respondiam por 3.092 de 4.146 alertas no replay do pcap do neris. As regras de malware e de varredura continuam com nível próprio.
- **100301 (nova, nível 12):** brute force com usuário inexistente, 5 falhas da mesma origem em 300 s sobre a regra 5710. O hydra `-l ghost` gerava só a built-in 5712, de nível 10, abaixo do limiar da resposta.
- **100300 (sem mudança):** brute force com usuário válido, 5 falhas em 300 s sobre a 5760.
- **Integração do Shuffle:** passou a enviar 100200, 100201, 100300 e 100301 (D12).
- **Active Response:** passou a cobrir 100300 e 100301.
- **100310 (sem mudança):** login de IP em lista de indicadores; não entra na integração para não responder a cada login.

Resultado no replay do neris: 1.058 alertas no índice contra 4.146 antes (redução de 74,5%), mantendo 119 alertas de malware nível 12 e os alertas de varredura.

Teste do 100301 com evento real: hydra `-l ghost` às 23:20:46, alerta nível 12, bloqueio confirmado no Shuffle (`52d553bd-6491-4920-9e86-4aaf3a745b96`), hydra interrompido.
