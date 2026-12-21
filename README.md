# Sistema de Predicción de Demanda para el Comercio Minorista Fronterizo mediante Machine Learning y Cómputo Paralelo

[![Tests](https://github.com/ImSebass/Sistema-prediccion/actions/workflows/tests.yml/badge.svg)](https://github.com/ImSebass/Sistema-prediccion/actions/workflows/tests.yml)

> English version: [README.en.md](README.en.md)

Proyecto final de **167411 – Fundamentos de Computación Paralela y Distribuida**, Universidad de Pamplona.

**Autores:** Asly Valentina Acuña Palencia · Juan Sebastián Cárdenas Acevedo · Julio Sebastián Carrillo Reyes

Motor de pronóstico de demanda por producto y establecimiento para MIPYMES de Cúcuta y su área metropolitana.
Combina modelos estadísticos y de aprendizaje profundo (SARIMAX, Prophet, TSB, LSTM global e híbrido
Prophet-LSTM) con los tres paradigmas de la asignatura: **OpenMP** (kernel en C con `#pragma omp` y Numba-omp),
**MPI** (mpi4py/OpenMPI: ETL distribuido y motor de tareas con planificación estática y dinámica) y **CUDA**
(PyTorch), más una configuración híbrida MPI + OpenMP.

```mermaid
flowchart LR
    G[POS sintético<br/>+ series exógenas] --> E[ETL · MPI<br/>particiones tienda × mes]
    E --> F[Kernel · C + OpenMP<br/>y Numba]
    F --> L[Modelos por serie<br/>SARIMAX · Prophet · TSB<br/>motor de tareas MPI]
    F --> N[LSTM global e híbrido<br/>PyTorch: CUDA o CPU]
    L --> V[Evaluación<br/>WAPE · MASE · RMSE · sesgo]
    N --> V
    V --> I[Simulación de inventario R, S]
    V --> P[Plataforma web DemandAI<br/>HTML autocontenido]
```

## Contenido del repositorio

```
├── 01_Documento/        artículo IEEE (vigente: V3)
│   └── versiones_anteriores/   V1 y V2
├── 02_Codigo/           código, datos, resultados y plataforma web
│   ├── src/pronostico/  paquete Python + kernel C/OpenMP
│   ├── scripts/         00: instalación en Linux · 01–14: pipeline
│   ├── tests/           pruebas (pytest)
│   ├── config/ docker/  hostfile del clúster y Dockerfile
│   ├── datos/           exógenas y demanda procesada
│   ├── resultados/      cifras del artículo, corridas adicionales y registros
│   ├── figuras/         figuras 2–8 del artículo
│   └── plataforma/      DemandAI (src/ y dist/DemandAI.html)
├── 03_Documentacion/    manuales, cartas y guía de funcionamiento
└── 04_Presentacion/     diapositivas (vigente: V3)
    └── versiones_anteriores/   V1 y V2
```

| Qué busca | Dónde está |
|---|---|
| Artículo | [`Proyecto_FinalV3` (PDF)](01_Documento/Proyecto_FinalV3_Acuna_Cardenas_Carrillo.pdf) · [registro de cambios V1 → V2](01_Documento/Registro_de_cambios_V1_a_V2.md) · [cambios V2 → V3](04_Presentacion/Cambios_Sistemas_Inteligentes.md) |
| Guía técnica del código | [`02_Codigo/README.md`](02_Codigo/README.md) |
| Plataforma web DemandAI | [`02_Codigo/plataforma/README.md`](02_Codigo/plataforma/README.md) |
| Cómo funciona el sistema, paso a paso | [`06_Guia_funcionamiento_sistema.md`](03_Documentacion/06_Guia_funcionamiento_sistema.md) |
| Manuales de usuario e instalación | [`03_Documentacion/`](03_Documentacion) |

## Empezar en Linux

```bash
sudo apt install git build-essential python3-venv python3-dev openmpi-bin libopenmpi-dev   # Debian/Ubuntu
git clone https://github.com/ImSebass/Sistema-prediccion.git
cd Sistema-prediccion/02_Codigo
bash scripts/00_instalar_linux.sh          # entorno .venv, dependencias, kernel OpenMP y 11 pruebas
```

Con `--cpu` instala PyTorch sin CUDA (equipos sin GPU NVIDIA) y con `--ligero` solo lo necesario para las pruebas
y la plataforma web. Requiere Python 3.11 o superior.

Al abrir una terminal nueva:

```bash
cd Sistema-prediccion/02_Codigo
source .venv/bin/activate && export PYTHONPATH=src
```

Los datos procesados y los resultados ya están en el repositorio: no hace falta ejecutar el pipeline para usar la
plataforma ni para seguir desarrollando. `bash scripts/run_all.sh` lo repite completo y **sobrescribe** `resultados/`
y `figuras/`, que contienen las cifras del artículo; revise `git diff` antes de confirmar esos cambios.

**Plataforma web:** abra `02_Codigo/plataforma/dist/DemandAI.html` en el navegador (funciona sin conexión),
o ejecute `python scripts/13_plataforma_web.py --servir` desde `02_Codigo/`.

El manual de instalación (`03_Documentacion/03_Manual_de_instalacion.docx`) cubre también Windows (WSL2), Docker con
GPU y el clúster de 4 nodos.

## Notas

- **Datos sintéticos.** El proyecto no cuenta todavía con exportaciones POS reales; los datos se generan con
  `02_Codigo/src/pronostico/datos/generador_sintetico.py`, calibrado al contexto fronterizo. El POS crudo
  (≈71 MB) no se versiona porque se regenera de forma determinista con `scripts/01_generar_datos.py`.
- **Medición de rendimiento.** Las cifras del artículo se obtuvieron en una sola máquina de 2 vCPU. Hay una corrida
  adicional de OpenMP hasta 8 hilos en
  [`resultados/corridas/`](02_Codigo/resultados/corridas/README.md). Las mediciones en el clúster de 4 nodos y en
  GPU siguen pendientes; se reproducen con `scripts/run_all.sh` usando `HOSTFILE` y `NP`.
