# T52: Preparar os slides

## Metadados

- Semana: 9
- Atividade: T52
- Prioridade: P0
- Pré-requisitos: T44, T39
- Status: done
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T52: Preparar os slides

- `docs/slides.md`: deck de 10 slides em Markdown (Marp): problema, arquitetura, fluxo, decisões, detecção, resposta, demonstração, resultados, lições e evolução.
- Título acadêmico simples, sem frase de efeito e sem filete decorativo; espaço entre o bloco de título e o conteúdo; numeração do Marp.
- Números conferidos com os relatórios: 4.146 para 1.058 alertas no replay, 74,5% de redução, 119 alertas de malware, 18 s até o bloqueio, 180 s de bloqueio, duas execuções limpas da demo e vídeo de 3min18s.
- O conteúdo segue o roteiro de `docs/demo-script.md` e as decisões de `docs/decisions.md`, sem repetir justificativas longas.

Exportação para PDF, quando a ferramenta estiver instalada:

```bash
npx @marp-team/marp-cli docs/slides.md -o docs/slides.pdf
```

O PDF não foi gerado nesta sessão porque o Marp CLI não está instalado; o Markdown é a fonte editável.

## Dificuldades

- O deck é fonte Markdown, não um `.pptx`; a revisão visual final depende da exportação e de uma conferência humana.
- Os slides de resultados usam os números do replay e do ensaio; se a demo for regravada, os tempos podem variar alguns segundos.
- O vídeo não tem narração (T51 parcial); o slide de demonstração aponta para o arquivo local e para o roteiro.

## Aprendizados e avisos (handoff)

- Editar `docs/slides.md` e exportar; não criar outro arquivo de slides para evitar duas versões.
- O slide 10 é o de evolução; Grafana, Metasploit e retenção estão fora do escopo entregue, mas ficam como próximos passos.
- O vídeo e os prints são o plano B; o deck não depende deles para abrir.

## Entregáveis

- `docs/slides.md`

## Acompanhamento

- O deck cobre problema, solução, demo, resultados e evolução, alinhado ao roteiro.
- A dificuldade mais interessante foi manter os números consistentes entre slides, relatórios e vídeo.
- Próximo passo: verificação final da documentação.
