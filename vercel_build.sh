#!/bin/sh
# ============================================================
# Build de VERCEL para AlquilaLima
#
# Se configura como Build Command del proyecto:
#   Vercel -> Settings -> Build & Output -> Build Command:
#   sh vercel_build.sh
#
# Es AUTOCONTENIDO e IDEMPOTENTE:
#  - Instala las dependencias él mismo. Vercel las instala antes del
#    build, pero con el MISMO python3 que ejecuta manage.py (el script
#    usaba "python", que en Vercel puede apuntar a otro Python sin
#    Django: causa típica de "exited with 1").
#  - Aplica las migraciones a la base externa (Neon): Vercel no
#    tiene shell, así que migrar aquí es la vía.
#  - seed_demo solo carga si la base está vacía.
#  - collectstatic: Vercel lo ejecuta solo, pero correrlo aquí no
#    hace daño y garantiza los estáticos ante cualquier cambio.
#
# Variables que Vercel debe tener definidas ANTES del build
# (Settings -> Environment Variables, entorno Production):
#   DATABASE_URL   cadena POOLED de Neon (la que contiene "-pooler"),
#                  SIN comillas y SIN espacios.
#   CLOUDINARY_URL cloudinary://api_key:api_secret@cloud_name
#   ... y el resto: SECRET_KEY, CRON_TOKEN, YAPE_NUMERO, etc.
# ============================================================
set -e

# En Vercel el binario correcto es python3 (python puede no existir).
if command -v python3 >/dev/null 2>&1; then
    PY=python3
else
    PY=python
fi

echo "== 1/5 Comprobando configuración =="
# En serverless no hay disco persistente: SQLite no sirve. Un Postgres
# externo (Neon) es obligatorio.
if [ -z "$DATABASE_URL" ]; then
    echo ""
    echo "ERROR: la variable DATABASE_URL no esta definida."
    echo "Ve a Vercel -> Settings -> Environment Variables, anade"
    echo "DATABASE_URL con la cadena POOLED de Neon (la que contiene"
    echo "\"-pooler\"), sin comillas ni espacios, y haz Redeploy."
    exit 1
fi

echo "== 2/5 Instalando dependencias (requirements.txt) =="
$PY -m pip install --quiet --disable-pip-version-check -r requirements.txt

echo "== 3/5 Migraciones (Neon) =="
$PY manage.py migrate --no-input

echo "== 4/5 Datos de demostracion (solo si la base esta vacia) =="
SEMILLA="${SEED_DEMO:-True}"
if [ "$SEMILLA" != "False" ] && [ "$SEMILLA" != "false" ]; then
    # Con CLOUDINARY_URL definida, las fotos de la demo suben a tu
    # cuenta de Cloudinary durante el build y quedan en su CDN.
    $PY manage.py seed_demo || echo "(seed_demo omitido)"
fi

echo "== 5/5 Estaticos para WhiteNoise (collectstatic) =="
$PY manage.py collectstatic --no-input --clear

echo ""
echo "BUILD COMPLETO: Vercel empaquetara config/wsgi.py como funcion Python."
