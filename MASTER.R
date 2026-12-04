# ============================================================
# Reproducir el artículo
# Author: Daniel Sánchez Pazmiño
# Purpose: Ejecutar en orden los scripts de limpieza y análisis de la
#   ENIGHUR 2024-2025 desde la raíz del repositorio. Las bases del INEC
#   se colocan a mano en data/raw/ (ver documentation/ficha.md); sin
#   ellas solo corre el gráfico 1, que usa extractos versionados.
# Inputs:  data/raw/enighur, data/raw/enemdu,
#   data/raw/tabulados_enighur_2025 y data/intermediate/mapeo_categorias_gasto.csv
# Outputs: data/intermediate/grafico1_processed.rds, outputs/graphs,
#   outputs/tables y outputs/observable
# ============================================================

# 0. Setup ----

library(purrr)

versioned_scripts <- c(
  "code/cleaning/01_prepare_grafico1.R",
  "code/analysis/07_plot_grafico1.R"
)

inec_scripts <- c(
  "code/cleaning/01_prepare_grafico1.R",
  "code/analysis/01_plot_ingresos_gastos_hogares.R",
  "code/analysis/02_plot_sankey_ingresos_gastos.R",
  "code/analysis/03_summarise_ingresos_enemdu_2025.R",
  "code/analysis/04_summarise_ingresos_hogares_2025.R",
  "code/analysis/05_summarise_gasto_componentes_2025.R",
  "code/analysis/06_plot_productos_alimentos_region.R",
  "code/analysis/07_plot_grafico1.R",
  "code/analysis/08_export_observable_json.R"
)

# Bases del INEC que no se versionan y se descargan a mano.

inec_inputs <- c(
  "data/raw/enighur/2025/Enighur_Bases_de_datos_R/Bases de trabajo/Bases_trabajo_R/Bases_trabajo.RData",
  "data/raw/enighur/2025/Bases_primarias/Bases_primarias.RData",
  "data/raw/enighur/2025/Tabulados_ENIGHUR_2024-2025.xlsx",
  "data/raw/enighur/2012/TABULADOS ENIGHUR 2011-2012.xlsx",
  "data/raw/enemdu/1_BDD_ENEMDU_2025_SPSS/BDDenemdu_personas_2025_anual.sav"
)

# Excepción de control de flujo: sin las bases del INEC el pipeline corre
# solo los scripts que usan datos versionados en el repositorio.

if (all(file.exists(inec_inputs))) {
  pipeline_scripts <- inec_scripts
} else {
  pipeline_scripts <- versioned_scripts
  message("Faltan bases del INEC en data/raw/: solo corre el gráfico 1.")
}

# 1. Run the pipeline ----

# Cada script corre en su propio entorno para que los objetos no pasen de
# un paso a otro; un stop() en cualquier script detiene la corrida.

walk(
  pipeline_scripts,
  \(pipeline_script) {
    source(pipeline_script, local = new.env(), encoding = "UTF-8")
  }
)

# 2. Write run record ----

dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

writeLines(
  capture.output(sessionInfo()),
  "outputs/tables/session_info.txt"
)

message("Pipeline completo. Revisa outputs/.")
