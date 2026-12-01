#!/usr/bin/env bash
# Host-side checklist for the presentation (T55). It does not replace the
# physical room check; it prints the manual items at the end.
set -euo pipefail

# libvirt traduz os rótulos; as verificações abaixo leem o texto em inglês.
export LC_ALL=C

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
VIDEO="${VIDEO:-$ROOT/assets/demo.mp4}"
fail=0
check() { if eval "$2"; then printf 'ok   %s\n' "$1"; else printf 'FAIL %s\n' "$1"; fail=1; fi; }

printf '%s\n' '== Host'
check "dashboard 302" "curl -sk -o /dev/null -w '%{http_code}' https://localhost/ | grep -qx 302"
check "shuffle 200" "curl -s -o /dev/null -w '%{http_code}' http://localhost:3001 | grep -qx 200"
check "agent victim Active" "docker exec wazuh-wazuh.manager-1 /var/ossec/bin/agent_control -l 2>/dev/null | grep -q 'victim.*Active'"
check "vm victim running" "LIBVIRT_DEFAULT_URI=qemu:///system virsh domstate victim | grep -c running >/dev/null"
check "video exists" "[ -s '$VIDEO' ]"
check "script da demo" "[ -x '$ROOT/scripts/demo/demo.sh' ]"
check "roteiro" "[ -s '$ROOT/docs/demo-script.md' ]"
check "slides" "[ -s '$ROOT/docs/slides.md' ]"
check "faq" "[ -s '$ROOT/docs/faq.md' ]"
if command -v ffprobe >/dev/null 2>&1 && [ -s "$VIDEO" ]; then
  dur="$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$VIDEO" 2>/dev/null || true)"
  printf 'video: %s s\n' "${dur:-desconhecida}"
fi

printf '\n%s\n' '== Sala (manual)'
cat <<'EOF'
- Projetor ou monitor e o adaptador de vídeo correto.
- Duas tomadas ou extensão; carregador do host.
- Rede da sala: a demo roda no host com a VM; não depende de internet para o cenário preparado.
- Vídeo em arquivo local, sem depender de rede.
- Testar a demo uma vez no local, com o dashboard e o Shuffle abertos.
- Plano B: vídeo; plano C: o AR nativo bloqueia mesmo sem o Shuffle.
EOF

[ "$fail" -eq 0 ] || exit 1
printf '\nHost pronto; confira os itens de sala manualmente.\n'
