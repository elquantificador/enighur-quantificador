# Código

## Propósito

Todo el código que produce los resultados del artículo, en el orden en que
lo corre `MASTER.R`.

## Contenido

- `cleaning/01_prepare_grafico1.R`: prepara la base del gráfico 1 desde los
  extractos versionados de los tabulados.
- `analysis/01_plot_ingresos_gastos_hogares.R`: figuras de distribución del
  ingreso, gasto por quintil, gasolina, gasto mediano por provincia y
  alimentos por región.
- `analysis/02_plot_sankey_ingresos_gastos.R`: diagrama de ingresos y gastos
  (estático e interactivo) desde los tabulados del INEC.
- `analysis/03_summarise_ingresos_enemdu_2025.R`: resumen del ingreso del
  hogar con la ENEMDU 2025.
- `analysis/04_summarise_ingresos_hogares_2025.R`: tablas de ingreso de los
  hogares, ENIGHUR 2025 y ENEMDU 2025.
- `analysis/05_summarise_gasto_componentes_2025.R`: medianas y resúmenes de
  gasto por componente, con comparación 2012.
- `analysis/06_plot_productos_alimentos_region.R`: productos de alimentos
  más presentes por región.
- `analysis/07_plot_grafico1.R`: gráfico 1 del artículo.
- `functions/packages.R` y `functions/utils.R`: carga de paquetes, tema y
  exportación de figuras.
- `setup/check_inputs.R`: verificación rápida de rutas, fuera del pipeline.
- `setup/style_project.R`: aplica `styler` y corre `lintr`.

## Convención de nombres

`NN_verbo_descripcion.R`, con el número de orden de ejecución.

## Dependencias

Los scripts no instalan paquetes: `ensure_packages()` se detiene si falta
alguno.
