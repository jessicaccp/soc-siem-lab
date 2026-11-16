# T55: Preparar o ambiente da apresentação final

## Metadados

- Semana: 10
- Atividade: T55
- Prioridade: P0
- Pré-requisitos: T54
- Status: partial
- Data de conclusão: 15/11/2026

## Resumo do que foi feito

### T55: Preparar o ambiente da apresentação final

- Checklist de sala adicionado ao `docs/demo-script.md`: tomadas, adaptador de vídeo, tempo de subida, dashboard, Shuffle, vídeo local, VM e ensaio.
- Plano B registrado: vídeo `assets/demo.mp4` e prints versionados; plano C: o Active Response nativo bloqueia mesmo sem o Shuffle.
- O cenário não depende de internet: a demo roda no host com a VM na rede isolada do libvirt.

A validação física (sala, projetor, tomadas, rede da sala) não foi executada: depende do local e de uma pessoa no dia. O checklist e o plano B estão prontos para essa conferência.

## Dificuldades

- O ambiente de apresentação não existe nesta sessão; a única parte testável é a subida no host e o plano B, já cobertos por T46, T50 e T51.
- O vídeo está sem narração (T51 parcial); se a sala não tiver áudio, os slides e o roteiro cobrem.

## Aprendizados e avisos (handoff)

- Chegar com o vídeo em arquivo local e os prints em PDF ou pasta; não depender de rede.
- Subir a stack antes do horário e deixar o dashboard e o Shuffle abertos.
- Se o host não ligar, o plano B é o vídeo; se o vídeo falhar, os prints e o roteiro.

## Entregáveis

- `docs/demo-script.md` com o checklist e os planos B/C.
- `assets/demo.mp4` local.

## Acompanhamento

- O plano B está pronto; a validação física fica pendente para o dia.
- A dificuldade é a dependência do local, não do ambiente técnico.
- Próximo passo: preparar respostas para perguntas prováveis.
