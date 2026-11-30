# Aviso sobre datos

Este repositorio usa datos publicados originalmente por el Instituto Nacional
de Estadística y Censos (INEC). LIDE no es titular de esos datos y no los
licencia. Cada fuente mantiene sus propios términos de uso, citación y
redistribución. Consulta `documentation/fuentes.csv` y el sitio del INEC antes
de reutilizarlos.

Las bases de la ENIGHUR y la ENEMDU no se versionan: se descargan del INEC y
se colocan en `data/raw/` (ver `documentation/ficha.md`). Sí se versionan:

- `data/raw/tabulados_enighur_2025/`: extractos en `.rds` de los tabulados de
  la ENIGHUR 2024-2025 del INEC usados para el gráfico 1, junto con una copia
  del mapeo propio de categorías.
- `data/intermediate/mapeo_categorias_gasto.csv`: mapeo elaborado por LIDE de
  las categorías de gasto del INEC a las categorías del artículo.
- `data/intermediate/grafico1_processed.rds`: base procesada del gráfico 1.

Lo que LIDE sí produce, como tablas derivadas y resultados agregados, se
distribuye bajo CC BY-NC 4.0 según `LICENSE-content`.

Si eres titular de alguno de estos datos y quieres que lo retiremos, escríbenos
a elquantificador@laboratoriolide.org.
