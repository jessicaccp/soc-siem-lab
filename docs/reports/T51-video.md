# T51: Gravar vídeo de 3 a 5 minutos

## Metadados

- Semana: 9
- Atividade: T51
- Prioridade: P0
- Pré-requisitos: T50
- Status: partial
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T51: Gravar vídeo de 3 a 5 minutos

- `assets/demo.mp4`: 3min18s, 2,1 MB, 1680x1050, H.264, com faixa de áudio silenciosa para compatibilidade.
- Composição: título (15 s), cinco camadas (15 s), resultados (18 s), dashboard `SOC: Projeto` (15 s), três clipes já existentes do ambiente (`live-alert` 38 s, `replay-pcap` 40 s, `hids-auth` 30 s), execução do Shuffle (15 s) e encerramento (12 s).
- Textos em português, com acentuação, gerados por legendas ASS sobre fundo escuro. A legibilidade foi conferida em frames extraídos do vídeo.
- O vídeo fica fora do git (`assets/*.mp4`), como os demais artefatos grandes.

O vídeo não tem narração: a máquina de captura não tem microfone e a gravação foi feita por composição, não por OBS com áudio. O conteúdo falado fica no roteiro `docs/demo-script.md`; o vídeo serve como plano B visual e como registro dos cenários.

## Dificuldades

- O ffmpeg disponível não tem o filtro `drawtext`. As telas de texto foram feitas com o filtro `subtitles` (libass), que já era usado no `render.sh`, e arquivos `.ass` temporários.
- Os três clipes existentes somam 108 s; para chegar a 3 minutos, o vídeo ganhou as telas de contexto, métricas e dashboard.
- A faixa de áudio silenciosa foi adicionada para o arquivo abrir em players que exigem áudio; não substitui a narração.

## Aprendizados e avisos (handoff)

- Para regravar com narração: abrir `docs/demo-script.md`, rodar `scripts/demo/demo.sh` com OBS e cobrir os mesmos blocos; a composição atual serve de storyboard.
- O vídeo de 3min18s está dentro da faixa de 3 a 5 minutos.
- A legibilidade dos textos foi conferida nos frames de título e resultados.

## Entregáveis

- `assets/demo.mp4` (local, fora do git)
- Storyboard no `docs/demo-script.md`

## Acompanhamento

- O vídeo de reserva existe e cobre contexto, arquitetura, cenários e resultados.
- A dificuldade mais interessante foi compor as telas de texto sem o filtro `drawtext`.
- Pendência: narração e revisão de áudio, que dependem de microfone e de uma nova gravação.
- Próximo passo: preparar os slides.
