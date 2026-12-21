# Corridas adicionales

Mediciones hechas en equipos distintos al del artículo. Se guardan aparte para no mezclarlas con las cifras
publicadas, que son las de `resultados/benchmark/`, `eda/`, `precision/` e `inventario/`.

## `2026-11-17_12-hilos/`

Ejecución parcial del 17 de noviembre de 2026 en un equipo con 12 hilos disponibles.

Kernel TSB en C/OpenMP, escalabilidad fuerte (1 280 series, mediana de 5 repeticiones):

| Hilos | T (s) | RIC (s) | S(p) |
|---|---|---|---|
| 1 | 2,460 | 0,508 | 1,00 |
| 2 | 1,867 | 0,672 | 1,32 |
| 4 | 1,002 | 0,070 | 2,45 |
| 8 | 0,649 | 0,076 | 3,79 |

El RIC con 1 y 2 hilos es alto (21 % y 36 % de la mediana), así que esos dos puntos y los speedups que dependen
de ellos son poco precisos. Los pronósticos fueron idénticos con cualquier número de hilos.

| Archivo | Contenido | Diferencia con el resultado publicado |
|---|---|---|
| `openmp.json`, `fig4_escalabilidad.png` | Benchmark OpenMP y Numba con 1, 2, 4 y 8 hilos | El publicado llega a 2 hilos |
| `hipotesis.json` | Pruebas H1–H3 | Solo cambia el bloque OpenMP de H1 |
| `etl_resumen.json`, `eda.json` | ETL MPI con 2 procesos y análisis exploratorio | Solo cambian los tiempos |
| `seleccion_oe2.json` | Selección de modelos | Solo cambian los tiempos (errores iguales con tolerancia de 0,1 %) |
| `pedidos_sugeridos.csv` | Pedidos sugeridos (script 12) | 1 alerta más y pedido total de 9 982 unidades frente a 9 851 |
