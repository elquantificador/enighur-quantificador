# Ficha del artículo

Es el único lugar con datos propios del artículo; el README sigue la
plantilla común de los repositorios de El Quantificador.

## Identificación

- **Título:** Ingresos y gastos de los ecuatorianos, doce años después
- **Autoría:** Daniel Sánchez Pazmiño
- **Fecha de publicación:** 2026-06-05
- **Artículo publicado:** https://elquantificador.org/post/economia/2026-06-01-enighur-ingresos-gastos-ecuador/
- **Categoría:** Economía
- **Edición:** Enero-Junio 2026
- **Identificador del PDF (`doc_id`):** QNT-A705-5508-758A

## Estado

Publicado el 2026-06-05; el sitio registra una actualización el 2026-10-01. El
texto publicado está en `article/index.md`, sus seis figuras en
`article/images/` y el PDF en `pdf/articulos/2026-06-05-enighur.pdf`.

El repositorio se adaptó a la plantilla en noviembre de 2026. Sin las bases
del INEC en `data/raw/`, `MASTER.R` corre de punta a punta solo la parte que
usa datos versionados (el gráfico 1). Con las bases, corre los ocho scripts.
La corrida completa no se pudo verificar en la adaptación porque las bases no
estaban en la máquina donde se hizo.

## Pregunta y alcance

El artículo pregunta cuánto ganan los hogares de Ecuador y en qué gastan su
dinero. Usa la ENIGHUR 2024-2025 del INEC (recolección de diciembre de 2024 a
noviembre de 2025), con cobertura nacional, y compara puntualmente con la
ENIGHUR 2011-2012. La ENEMDU 2025 sirve de contraste para el ingreso del
hogar. La unidad de análisis es el hogar, desagregado por quintil de ingreso,
provincia y región.

## Requisitos

- R 4.5.2 (la corrida de verificación; `outputs/tables/session_info.txt`
  guarda el registro).
- Paquetes de R: cowplot, dplyr, ggplot2, haven, htmlwidgets, janitor,
  openxlsx, plotly, purrr, readr, readxl, scales, tidyverse. Para revisar el
  estilo: lintr y styler. Los scripts los verifican con `ensure_packages()` y
  no los instalan.
- Pasos manuales: descargar las bases del INEC y colocarlas en `data/raw/`
  (ver Fuentes de datos).

## Fuentes de datos

| Fuente | Institución | Periodo | Acceso | Script |
|---|---|---|---|---|
| ENIGHUR 2024-2025: bases de trabajo, bases primarias y tabulados | INEC | 2024-12 a 2025-11 | Manual | `code/analysis/01` a `06` |
| ENIGHUR 2011-2012: ingresos y gastos del hogar, sintaxis del agregado del gasto y tabulados | INEC, catálogo ANDA | 2011-2012 | Manual | `01_plot_ingresos_gastos_hogares.R`, `05_summarise_gasto_componentes_2025.R` |
| ENEMDU 2025 anual, personas | INEC | 2025 | Manual | `03_summarise_ingresos_enemdu_2025.R`, `04_summarise_ingresos_hogares_2025.R` |
| Extractos de los tabulados ENIGHUR 2024-2025 (cuadros 2.1.1, 2.1.3 y 2.2.1) | INEC; copia versionada | 2024-12 a 2025-11 | En el repositorio | `code/cleaning/01_prepare_grafico1.R` |

Ningún script descarga datos. Coloca las bases así, desde la raíz:

- `data/raw/enighur/2025/Enighur_Bases_de_datos_R/Bases de trabajo/Bases_trabajo_R/Bases_trabajo.RData`
- `data/raw/enighur/2025/Bases_primarias/Bases_primarias.RData`
- `data/raw/enighur/2025/Tabulados_ENIGHUR_2024-2025.xlsx`
- `data/raw/enighur/2012/required/ENIGHUR11_INGRESOS_H.sav` y
  `ENIGHUR11_GASTOS_HMO.sav` (los scripts aceptan también la ruta original
  del INEC bajo
  `data/raw/enighur/2012/bbd_ingresos_gastos_2011-2012/2011-2012/Ingresos_Gastos/02 BASE DE DATOS/02 TABLAS DE TRABAJO/`)
- `data/raw/enighur/2012/04_SINTAXIS/04 SINTAXIS/AGREGADO DEL GASTO.sps`
  (lo lee `05_summarise_gasto_componentes_2025.R`; la ficha anterior no lo
  listaba)
- `data/raw/enighur/2012/TABULADOS ENIGHUR 2011-2012.xlsx`
- `data/raw/enemdu/1_BDD_ENEMDU_2025_SPSS/BDDenemdu_personas_2025_anual.sav`

Enlaces: ENIGHUR 2024-2025 en
https://www.ecuadorencifras.gob.ec/encuesta-nacional-de-ingresos-y-gastos-de-los-hogares-urbanos-y-rurales/;
ENIGHUR 2011-2012 en https://anda.inec.gob.ec/anda5/index.php/catalog/291;
ENEMDU 2025 en
https://www.ecuadorencifras.gob.ec/documentos/web-inec/EMPLEO/2025/anual/1_BDD_ENEMDU_2025_SPSS.zip.

`MASTER.R` revisa si están las cinco bases principales (bases de trabajo,
bases primarias, tabulados 2025 y 2012, ENEMDU). Si falta alguna, corre solo
`01_prepare_grafico1.R` y `07_plot_grafico1.R`.

Datos versionados (excepciones en `.gitignore`):

- `data/raw/tabulados_enighur_2025/*.rds`: extractos de los tabulados del INEC
  y copia del mapeo, usados para el gráfico 1.
- `data/intermediate/mapeo_categorias_gasto.csv`: mapeo propio de las
  categorías de gasto del INEC (ENIGHUR) a las del artículo.
- `data/intermediate/grafico1_processed.rds`: base del gráfico 1; la reescribe
  `01_prepare_grafico1.R`.

## Salidas

| Figura del artículo | Archivo en `outputs/graphs/` | Script |
|---|---|---|
| Gráfico 1, ingresos y gastos promedio del hogar | `grafico1` y `sankey_ingresos_gastos_2025` | `07_plot_grafico1.R` y `02_plot_sankey_ingresos_gastos.R` |
| Gráfico 2, distribución del ingreso monetario | `distribucion_ingreso_2025` | `01_plot_ingresos_gastos_hogares.R` |
| Gráfico 3, gasto total por quintil | `gasto_total_por_quintil_ingreso_2025` | `01_plot_ingresos_gastos_hogares.R` |
| Gráfico 4, gasto en gasolina por quintil | `gasolina_promedio_por_quintil_2025` | `01_plot_ingresos_gastos_hogares.R` |
| Gráfico 5, gasto mediano por provincia | `gasto_total_mediano_provincia_2025` | `01_plot_ingresos_gastos_hogares.R` |
| Gráfico 6, productos más presentes por región | `productos_alimentos_mas_presentes_region_2025` | `06_plot_productos_alimentos_region.R` |

Cada figura está en `.png` y `.svg`. Las demás figuras de `outputs/graphs/`
son de trabajo (distribuciones con distintos recortes, participación de
alimentos por región, diagrama interactivo
`sankey_ingresos_gastos_interactivo.html`). El pipeline no copia figuras a
`article/images/`; una figura corregida se copia a mano.

Tablas en `outputs/tables/`:

- `enemdu_2025_ingreso_hogar_summary.xlsx`: resumen del ingreso del hogar con
  la ENEMDU 2025 (script 03).
- `resumen_ingresos_hogares_2025.xlsx`: tablas de ingreso de los hogares
  (script 04; no está versionada).
- `enighur_ingresos_y_gastos_resumen.xlsx`: resumen de ingresos y gastos
  (script 05).
- `productos_alimentos_mas_presentes_region_2025.csv`: productos de alimentos
  por región (script 06).
- `session_info.txt`: registro de la corrida.

## Verificación

Corrida del 2026-11-29 sin las bases del INEC: `MASTER.R` termina y
regenera `data/intermediate/grafico1_processed.rds` y
`outputs/graphs/grafico1.png` y `.svg`. Los tres archivos son idénticos a los
versionados, y `grafico1.svg` coincide con `article/images/grafico1.svg`
(salvo los finales de línea).

Las SVG versionadas de `outputs/graphs/` coinciden byte a byte con
`article/images/grafico1.svg` a `grafico6.svg` según la tabla de Salidas. Los
scripts 01 a 06 no se pudieron volver a correr; quedan las salidas
versionadas de la última corrida del autor.

## Material archivado

En `documentation/archive/`, sin cambios:

- `final_version/`: texto del artículo en R Markdown (`index.Rmd`), sus seis
  figuras y su bibliografía.
- `grafico1_README.md`: README de la carpeta portable del gráfico 1, cuyos
  scripts, datos y salidas pasaron a `code/`, `data/` y `outputs/`.
- `report/`: versión Quarto anterior (`report.qmd`, que lee figuras de la
  antigua `output/figures/`) y el borrador en Word.
- `index.Rmd`: front matter de otro artículo (embarazo infantil) que estaba en
  la raíz; no corresponde a este.
- `outline.md`, `references.bib`, `AGENTS.md` (guía de agentes con las rutas
  anteriores) y `Rplots.pdf` (salida suelta de una corrida anterior).

## Historial del repositorio

Antes de la plantilla, los scripts estaban en `scripts/`
(`01_ingresos_hogares.R`, `02_sankey_ingresos_gastos.R`,
`03_ingresos_hogares_enemdu_2025.R`, `04_resumen_ingresos_hogares_2025.R`,
`05_mediana_gasto_componentes_enighur_2025.R`,
`06_productos_alimentos_region.R`, `utils.R`, `packages.R`, `check.R`), las
salidas en `output/figures/` y `output/tables/`, y las bases del INEC en
`data/enighur/` y `data/enemdu/`. El gráfico 1 tenía una carpeta portable en
`final_version/grafico1/`. En la adaptación solo cambiaron las rutas.
