#!/bin/sh
# Comando de build para VERCEL (se ejecuta tras instalar requirements.txt,
# antes de empaquetar la función; vercel collectstatic corre aparte).
#
# Vercel no tiene Shell: igual que en Render, las migraciones se aplican
# aquí. Es idempotente: "migrate" no repite nada y seed_demo solo carga
# si la base de datos está vacía.
#
# Variables que Vercel debe tener definidas (Settings -> Environment
# Variables) ANTES del primer despliegue:
#   DATABASE_URL   (cadena POOLED de Neon, la que contiene "-pooler")
#   CLOUDINARY_URL (cloudinary://api_key:api_secret@cloud_name)
#   ... y el resto: SECRET_KEY, YAPE_NUMERO, etc. (ver README).
set -e

echo "== Aplicando migraciones (Neon) =="
python manage.py migrate --no-input

SEMILLA="${SEED_DEMO:-True}"
if [ "$SEMILLA" != "False" ] && [ "$SEMILLA" != "false" ]; then
    echo "== Datos de demostración (solo si la base está vacía) =="
    # Con CLOUDINARY_URL definida, las fotos de la demo suben a tu cuenta
    # de Cloudinary durante el build y quedan servidas desde su CDN.
    python manage.py seed_demo || echo "(seed_demo omitido)"
fi

echo "== Build listo: Vercel ejecutará collectstatic automáticamente =="
