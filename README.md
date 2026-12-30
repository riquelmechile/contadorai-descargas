# contadorai-descargas

Instaladores de ContadorAI para Android. La app busca aquí sus versiones nuevas.

**[Descargar la última versión](https://github.com/riquelmechile/contadorai-descargas/releases/latest)**

## Cómo se publica

1. Se sube una rama `publicar/<versión>` con el APK firmado y su `latest.json` en `version/`.
2. GitHub revisa la firma, la versión, el tamaño y el sha256 con `publicar.sh`. Si algo no coincide, no publica.
3. Crea el release y borra la rama.

La clave de firma no está en este repositorio.
