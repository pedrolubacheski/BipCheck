#!/usr/bin/env bash
# Diz quais partes da CI precisam rodar, no formato chave=valor do GITHUB_OUTPUT.
# Sem BASE_SHA (push na main), roda tudo. Arquivo que não se encaixa em nenhuma regra também roda tudo:
# na dúvida, testar a mais.
set -euo pipefail

app=false functions=false firmware=false integration=false
all() { app=true functions=true firmware=true integration=true; }

if [ -z "${BASE_SHA:-}" ]; then
  all
else
  # --no-renames: um arquivo movido conta na pasta antiga e na nova
  files=$(git diff --name-only --no-renames "$BASE_SHA...HEAD")
  while IFS= read -r file; do
    case "$file" in
      '') ;;
      app/*) app=true integration=true ;;
      firmware/*) firmware=true ;;
      supabase/functions/*) functions=true integration=true ;;
      supabase/*) integration=true ;;
      docs/* | *.md) ;;
      *) all ;;
    esac
  done <<< "$files"
fi

echo "app=$app"
echo "functions=$functions"
echo "firmware=$firmware"
echo "integration=$integration"
