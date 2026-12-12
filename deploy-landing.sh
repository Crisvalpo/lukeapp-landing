#!/usr/bin/env bash
set -euo pipefail

source_dir="${1:-$HOME/lukeapp-landing-tmp}"
public_dir="$HOME/lukeapp-landing"
origin="http://127.0.0.1:3050"
host="www.lukeapp.cl"

test -s "$source_dir/index.html"
test -s "$source_dir/navidad-banner.webp"
test -s "$public_dir/index.html"

served_hash=$(curl -fsS --max-time 10 -H "Host: $host" "$origin/" | sha256sum | cut -d ' ' -f 1)
file_hash=$(sha256sum "$public_dir/index.html" | cut -d ' ' -f 1)
if [[ "$served_hash" != "$file_hash" ]]; then
  printf 'El puerto 3050 no está sirviendo el index.html esperado.\n' >&2
  exit 1
fi

backup_dir=$(mktemp -d "$HOME/lukeapp-landing-backup.XXXXXX")
cp "$public_dir/index.html" "$backup_dir/"
if [[ -f "$public_dir/navidad-banner.webp" ]]; then cp "$public_dir/navidad-banner.webp" "$backup_dir/"; fi
index_tmp=$(mktemp "$public_dir/.index.XXXXXX")
image_tmp=$(mktemp "$public_dir/.banner.XXXXXX")
trap 'rm -f -- "$index_tmp" "$image_tmp"' EXIT
install -m 644 "$source_dir/navidad-banner.webp" "$image_tmp"
install -m 644 "$source_dir/index.html" "$index_tmp"
mv -f -- "$image_tmp" "$public_dir/navidad-banner.webp"
mv -f -- "$index_tmp" "$public_dir/index.html"

if ! curl -fsS --max-time 10 -H "Host: $host" "$origin/" | cmp -s - "$source_dir/index.html" ||
   ! curl -fsS --max-time 10 -H "Host: $host" "$origin/navidad-banner.webp" | cmp -s - "$source_dir/navidad-banner.webp"; then
  install -m 644 "$backup_dir/index.html" "$index_tmp"
  mv -f -- "$index_tmp" "$public_dir/index.html"
  if [[ -f "$backup_dir/navidad-banner.webp" ]]; then
    install -m 644 "$backup_dir/navidad-banner.webp" "$image_tmp"
    mv -f -- "$image_tmp" "$public_dir/navidad-banner.webp"
  fi
  printf 'Falló la verificación del origen. Se restauró la portada.\n' >&2
  exit 1
fi

printf 'Portada e imagen publicadas en el origen. Respaldo en %s\n' "$backup_dir"
