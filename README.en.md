# Demand forecasting for border retail with ML and parallel computing

[![Tests](https://github.com/ImSebass/Sistema-prediccion/actions/workflows/tests.yml/badge.svg)](https://github.com/ImSebass/Sistema-prediccion/actions/workflows/tests.yml)

**Forecasting engine for product-level demand in small retailers of Cúcuta (Colombia), combining statistical and deep-learning models with OpenMP, MPI and CUDA.**

Final project for *167411 – Fundamentos de Computación Paralela y Distribuida*, Universidad de Pamplona.
Authors: Asly Valentina Acuña Palencia · Juan Sebastián Cárdenas Acevedo · Julio Sebastián Carrillo Reyes.

> Versión en español: [README.md](README.md) · Detailed technical guide (Spanish): [02_Codigo/README.md](02_Codigo/README.md)

> **Synthetic data.** No real point-of-sale exports were available. `02_Codigo/src/pronostico/datos/generador_sintetico.py` generates 5 stores, 1,280 products and 30 months (about 3.3 M ticket lines) calibrated to the border context: paydays, bonuses, Colombian holidays, school season, exchange-rate shocks and intermittent demand. All results below come from that synthetic data.

## Pipeline

```mermaid
flowchart LR
    G[Synthetic POS generator<br/>+ exogenous series] --> E[ETL · MPI<br/>store × month partitions]
    E --> F[Feature kernel · C + OpenMP<br/>and Numba]
    F --> L[Local models per series<br/>SARIMAX · Prophet · TSB<br/>MPI task engine]
    F --> N[Global LSTM and Prophet-LSTM hybrid<br/>PyTorch, CUDA or multithreaded CPU]
    L --> V[Evaluation<br/>WAPE · MASE · RMSE · bias]
    N --> V
    V --> I[Inventory policy simulation R, S]
    V --> P[DemandAI web dashboard<br/>self-contained HTML]
```

| Stage | Parallelism | Technology | Code |
|---|---|---|---|
| POS cleaning, anonymization, aggregation | Data partitions, LPT scheduling | MPI (mpi4py) | `src/pronostico/paralelo/etl_mpi.py` |
| TSB/SES grid fit and rolling features | Loop over series, shared memory | OpenMP in C, Numba | `src/pronostico/features/kernel_omp.c`, `omp.py` |
| SARIMAX and Prophet per series | Independent tasks with variable cost | MPI block, cyclic and dynamic scheduling | `src/pronostico/paralelo/motor_mpi.py` |
| Global LSTM and hybrid | Tensor batches | CUDA via PyTorch, CPU fallback | `src/pronostico/modelos/lstm_global.py` |
| Cluster run | 1 MPI rank per node × T threads | MPI + OpenMP | `src/pronostico/paralelo/hibrido_mpi_omp.py` |

## Technical decisions

- **Reproducible data instead of a 71 MB raw file.** The raw POS file is not versioned because it regenerates deterministically with `scripts/01_generar_datos.py`.
- **Several scheduling strategies for uneven tasks.** SARIMAX and Prophet fits vary a lot in cost per series, so the MPI engine compares static block, cyclic and dynamic scheduling.
- **Speed-up analysis, not just timings.** `benchmark/` applies Amdahl, Gustafson and Karp–Flatt to the measurements.

## Measured results (single 2-thread machine, synthetic data)

| Measurement | 1 worker | 2 workers |
|---|---|---|
| OpenMP feature kernel in C (1,280 series, median) | 1.80 s | 0.87 s |
| MPI ETL (median) | 8.46 s | 4.55 s |

Forecast accuracy (`02_Codigo/resultados/precision/tabla_precision.csv`): the global LSTM had the lowest WAPE (0.517) against 0.705 for the seasonal naive baseline. An additional OpenMP run with up to 8 threads is in `02_Codigo/resultados/corridas/`. Cluster (4 nodes) and GPU measurements were not run; `scripts/run_all.sh` reproduces them with `HOSTFILE` and `NP`.

## Run it

Requires Linux (or WSL2), Python 3.11+, gcc and OpenMPI.

```bash
cd 02_Codigo
bash scripts/00_instalar_linux.sh # .venv, dependencies, OpenMP kernel and 11 tests (--cpu: PyTorch without CUDA)
source .venv/bin/activate && export PYTHONPATH=src
bash scripts/run_all.sh           # full pipeline; overwrites the published files in resultados/ and figuras/
```

With Docker and a GPU: `docker build -f docker/Dockerfile -t pronostico . && docker run --gpus all pronostico`.

Web dashboard: open `02_Codigo/plataforma/dist/DemandAI.html` (works offline), or run `python scripts/13_plataforma_web.py --servir` from `02_Codigo/`.

## Repository contents

| Folder | Contents |
|---|---|
| `01_Documento/` | IEEE paper (current: V3; V1 and V2 in `versiones_anteriores/`) |
| `02_Codigo/` | Source, pipeline scripts 01–14, tests, Dockerfile, results, figures, DemandAI platform |
| `03_Documentacion/` | User and installation manuals, system guide, letters, AI-use statement |
| `04_Presentacion/` | Defense slides (current: V3) |

## Stack

Python · NumPy · pandas · statsmodels (SARIMAX) · Prophet · PyTorch (LSTM) · scikit-learn · Numba · C/OpenMP · mpi4py/OpenMPI · Docker (CUDA base image) · pytest
