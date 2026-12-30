#!/usr/bin/env bash
# Checks the version in version/ and publishes it as the latest release.
# Usage: publicar.sh [--check]   (needs ANDROID_HOME and, to publish, gh)
set -euo pipefail
cd "$(dirname "$0")"
REPO=riquelmechile/contadorai-descargas
PACKAGE=cl.contadorai.app
# ContadorAI's signing certificate. Phones reject an update signed with another.
CERTIFICATE=f38fe710c568cc7e0151f64a3853b9d88507245e4029d944acde54c702e98f62
TOOLS="$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)"
fail() { echo "No se publica: $1" >&2; exit 1; }

shopt -s nullglob
apks=(version/*.apk)
[ "${#apks[@]}" -eq 1 ] || fail "debe haber un solo APK en version/"
apk="${apks[0]}"
feed() { jq -er ".$1" version/latest.json; }
code="$(feed versionCode)"; name="$(feed versionName)"
[[ "$code" =~ ^[0-9]+$ && "$name" =~ ^[0-9]+(\.[0-9]+)*$ ]] || fail "la versión no es válida"
tag="v$name-$code"
file="ContadorAI-$name-$code.apk"

[ "$(basename "$apk")" = "$file" ] || fail "el APK no se llama $file"
[ "$(feed apkUrl)" = "https://github.com/$REPO/releases/download/$tag/$file" ] || fail "apkUrl no apunta a esta versión"
[ "$(feed size)" = "$(stat -c %s "$apk")" ] || fail "el tamaño no coincide"
[ "$(feed sha256)" = "$(sha256sum "$apk" | cut -d' ' -f1)" ] || fail "el sha256 no coincide"
badging="$("$TOOLS/aapt2" dump badging "$apk")"
[[ "$badging" == "package: name='$PACKAGE' versionCode='$code' versionName='$name'"* ]] || fail "el APK es de otra app o versión"
certificates="$("$TOOLS/apksigner" verify --min-sdk-version 28 --print-certs "$apk")" || fail "la firma no es válida"
[ "$(grep -o 'SHA-256 digest: [0-9a-f]*' <<<"$certificates" | cut -d' ' -f3 | sort -u)" = "$CERTIFICATE" ] \
  || fail "no está firmado solo con la clave de ContadorAI"
echo "Revisado: $file"
[ "${1:-}" = "--check" ] && exit 0

last="$(gh api "repos/$REPO/releases?per_page=100" --jq '[.[].tag_name | capture("-(?<code>[0-9]+)$").code | tonumber] | max // 0')"
[ "$code" -gt "$last" ] || fail "ya está publicada la versión $last"
# gh keeps it as a draft until both files are up, so no phone sees half a release.
feed notes > notas.txt
gh release create "$tag" "$apk" version/latest.json --repo "$REPO" --target main --latest \
  --title "ContadorAI $name" --notes-file notas.txt
