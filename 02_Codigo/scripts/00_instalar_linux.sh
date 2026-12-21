#!/usr/bin/env bash
# Prepara el proyecto en Linux: entorno virtual, dependencias, kernel OpenMP y pruebas.
#
#   bash scripts/00_instalar_linux.sh            instalación completa
#   bash scripts/00_instalar_linux.sh --cpu      igual, con PyTorch sin CUDA (equipos sin GPU NVIDIA)
#   bash scripts/00_instalar_linux.sh --ligero   solo lo necesario para las pruebas y la plataforma web
#
# No usa sudo: si faltan paquetes del sistema, indica cuáles instalar y termina.
set -euo pipefail
cd "$(dirname "$0")/.."

MODO=${1:-}
case "$MODO" in ""|--cpu|--ligero) ;; *) echo "Opción no válida: $MODO (use --cpu o --ligero)" >&2; exit 2 ;; esac

faltan=()
command -v python3 >/dev/null || faltan+=(python3)
command -v gcc >/dev/null || faltan+=(gcc)
python3 -c 'import ensurepip' 2>/dev/null || faltan+=(python3-venv)
if [ "$MODO" != "--ligero" ]; then
  { command -v mpirun && command -v mpicc; } >/dev/null || faltan+=(openmpi)
fi
if [ ${#faltan[@]} -gt 0 ]; then
  echo "Faltan en el sistema: ${faltan[*]}" >&2
  echo "  Debian/Ubuntu: sudo apt install build-essential python3-venv python3-dev openmpi-bin libopenmpi-dev" >&2
  echo "  Fedora:        sudo dnf install gcc python3-devel openmpi openmpi-devel   (luego: module load mpi)" >&2
  echo "  Arch:          sudo pacman -S base-devel python openmpi" >&2
  exit 1
fi
python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))' || { echo "Se requiere Python 3.11 o superior." >&2; exit 1; }

[ -x .venv/bin/python ] || python3 -m venv .venv
PY=.venv/bin/python
"$PY" -m pip install --quiet --upgrade pip
case "$MODO" in
  --ligero) "$PY" -m pip install numpy pandas pyarrow scipy statsmodels pyyaml pytest ;;
  --cpu)    "$PY" -m pip install torch --index-url https://download.pytorch.org/whl/cpu
            "$PY" -m pip install -r requirements.txt ;;
  *)        "$PY" -m pip install -r requirements.txt ;;
esac

export PYTHONPATH=src
"$PY" -c 'from pronostico.features import omp; print("Kernel OpenMP:", omp.compilar(forzar=True))'
"$PY" -m pytest -q
echo
echo "Listo. Active el entorno con:  source .venv/bin/activate && export PYTHONPATH=src"
