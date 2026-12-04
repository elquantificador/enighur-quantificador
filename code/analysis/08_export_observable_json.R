# ============================================================
# Exportar los datos de los gráficos interactivos
# Author: Daniel Sánchez Pazmiño
# Purpose: Escribir un JSON por gráfico del artículo para la versión
#   interactiva (Observable Plot) en elquantificador.org. Los valores
#   salen de las mismas tablas y bases que usan los gráficos de R. Los
#   gráficos 2, 3 y 4 repiten el cálculo de
#   code/analysis/01_plot_ingresos_gastos_hogares.R sobre la base de
#   trabajo del INEC, con el factor de expansión del hogar.
# Inputs:  data/intermediate/grafico1_processed.rds,
#   data/raw/enighur/2025/Enighur_Bases_de_datos_R/Bases de trabajo/
#     Bases_trabajo_R/Bases_trabajo.RData (no se versiona),
#   outputs/tables/enighur_ingresos_y_gastos_resumen.xlsx,
#   outputs/tables/productos_alimentos_mas_presentes_region_2025.csv
# Outputs: outputs/observable/grafico1.json ... grafico6.json
# ============================================================

# 0. Setup ----

library(dplyr)
library(jsonlite)
library(purrr)
library(readr)
library(readxl)
library(stringr)

summary_path <- "outputs/tables/enighur_ingresos_y_gastos_resumen.xlsx"
products_path <- "outputs/tables/productos_alimentos_mas_presentes_region_2025.csv"
rdata_path <- paste0(
  "data/raw/enighur/2025/Enighur_Bases_de_datos_R/Bases de trabajo/",
  "Bases_trabajo_R/Bases_trabajo.RData"
)
output_dir <- "outputs/observable"
script_path <- "code/analysis/08_export_observable_json.R"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# Las etiquetas siguen el formato del artículo: coma para miles en
# dólares y coma decimal en porcentajes y montos con decimales.

usd_round <- function(x) {
  paste0("$", formatC(round(x), format = "d", big.mark = ","))
}

usd_decimal <- function(x) {
  paste0("$", formatC(x, format = "f", digits = 1, decimal.mark = ","))
}

pct_decimal <- function(x) {
  paste0(formatC(100 * x, format = "f", digits = 1, decimal.mark = ","), "%")
}

# Percentil ponderado: el primer valor cuyo peso acumulado alcanza p, la
# misma regla que usan los gráficos de R.

wtd_quantile <- function(x, w, p) {
  ord <- order(x)
  x <- x[ord]
  w <- w[ord]
  x[which.max(cumsum(w) / sum(w) >= p)]
}

quintile_labels <- c(
  Q1 = "Q1 (más pobre)",
  Q2 = "Q2",
  Q3 = "Q3",
  Q4 = "Q4",
  Q5 = "Q5 (más rico)",
  Nacional = "Nacional"
)

# 1. Read inputs ----

grafico1 <- readRDS("data/intermediate/grafico1_processed.rds")

province_spend <- read_excel(summary_path, sheet = "gasto_provincia")
products_region <- read_csv(products_path, show_col_types = FALSE)
load(rdata_path)

# 2. Gráfico 1: flujo del ingreso al gasto ----

# El ingreso monetario se reparte entre gasto corriente, gasto de no
# consumo y ahorro; el gasto corriente, entre ocho categorías.

income <- grafico1$resumen$avg_ing_mon_cor

middle_nodes <- tibble(
  node_id = c("mid-1", "mid-2", "mid-3"),
  stage = 1,
  label = c("Gto. corriente", "Otro gto.", "Ahorro"),
  value = c(
    grafico1$resumen$avg_gas_corr,
    grafico1$resumen$avg_gas_no_con,
    grafico1$resumen$avg_ahorro
  ),
  color = c("#2D6A9F", "#8D99AE", "#1B4332")
)

category_nodes <- grafico1$category_rows |>
  transmute(
    node_id = paste0("right-", orden),
    stage = 2,
    label = if_else(label == "Muebles y hogar", "Muebles", label),
    value = valor_avg,
    color = color_hex
  )

flow_nodes <- bind_rows(
  tibble(
    node_id = "root",
    stage = 0,
    label = "Ingreso monetario",
    value = income,
    color = "#F8F9FA"
  ),
  middle_nodes,
  category_nodes
) |>
  mutate(share = value / income)

flow_links <- bind_rows(
  middle_nodes |> transmute(source = "root", target = node_id, value, color),
  category_nodes |> transmute(source = "mid-1", target = node_id, value, color)
)

grafico1_json <- list(
  id = "enighur-2026-grafico1",
  kind = "flow",
  config = list(
    value_format = "currency_round",
    show_shares = TRUE,
    share_with_value = TRUE,
    height = 560,
    height_compact = 640
  ),
  source_script = script_path,
  data = list(),
  nodes = flow_nodes,
  links = flow_links
)

# 3. Hogares con ingreso, gasto y gasolina ----

# El gasto en gasolina suma los tres códigos de combustible para
# vehículos del gasto monetario; un hogar sin registro gasta cero.

gasoline_households <- ENIGHUR2025_GASTOS_HMO |>
  transmute(
    Identif_hog,
    gasolina = rowSums(
      cbind(
        as.numeric(c7222001),
        as.numeric(c7222003),
        as.numeric(c7222005)
      ),
      na.rm = TRUE
    )
  )

households <- ENIGHUR2025_HOGARES_AGREGADOS |>
  transmute(
    Identif_hog,
    fexp = as.numeric(Fexp),
    ingreso = as.numeric(ing_mon_cor),
    gasto = as.numeric(gas_mon_cor)
  ) |>
  left_join(gasoline_households, by = join_by(Identif_hog)) |>
  mutate(gasolina = coalesce(gasolina, 0))

# Los quintiles cortan el ingreso monetario en los percentiles 20, 40,
# 60 y 80 ponderados.

quintile_breaks <- map_dbl(
  c(0.2, 0.4, 0.6, 0.8),
  \(p) wtd_quantile(households$ingreso, households$fexp, p)
)

households <- households |>
  mutate(
    quintil_ingreso = cut(
      ingreso,
      breaks = c(-Inf, quintile_breaks, Inf),
      labels = c("Q1", "Q2", "Q3", "Q4", "Q5"),
      include.lowest = TRUE
    )
  )

# 4. Gráfico 2: distribución del ingreso ----

# Tramos de $100 hasta el percentil 95 del ingreso, redondeado a la
# centena siguiente; cada barra es la parte de los hogares con ingreso
# positivo bajo ese tope. El último tramo incluye el tope.

income_households <- households |>
  filter(!is.na(ingreso), ingreso > 0)

income_cutoff <- ceiling(
  wtd_quantile(income_households$ingreso, income_households$fexp, 0.95) / 100
) * 100

income_median <- wtd_quantile(
  income_households$ingreso,
  income_households$fexp,
  0.5
)

median_label <- usd_round(income_median)

histogram_bins <- income_households |>
  filter(ingreso <= income_cutoff) |>
  mutate(xmin = pmin(floor(ingreso / 100) * 100, income_cutoff - 100)) |>
  summarise(peso = sum(fexp, na.rm = FALSE), .by = xmin) |>
  arrange(xmin) |>
  transmute(
    xmin,
    xmax = xmin + 100,
    centro = xmin + 50,
    porcentaje = round(100 * peso / sum(peso, na.rm = FALSE), 2),
    tramo = paste0(usd_round(xmin), " a ", usd_round(xmax))
  )

grafico2_json <- list(
  id = "enighur-2026-grafico2",
  kind = "histogram",
  config = list(
    x = "centro",
    x1 = "xmin",
    x2 = "xmax",
    y = "porcentaje",
    label = "tramo",
    tip_hide_x = TRUE,
    value = "porcentaje",
    value_label = "Hogares",
    value_format = "percent_points",
    y_format = "percent_points",
    y_label = "Porcentaje de hogares",
    x_label = "Ingreso monetario corriente mensual del hogar",
    x_format = "currency",
    x_domain_max = income_cutoff,
    palette = list("Hogares" = "#2D6A9F"),
    reference_lines = list(
      mediana = list(
        value = income_median,
        label = paste("Mediana 2025:", median_label),
        short_label = paste("Mediana:", median_label),
        label_x = income_median + 40,
        label_y = 10.6,
        color = "#A8400A",
        dashed = TRUE,
        textAnchor = "start"
      )
    )
  ),
  source_script = script_path,
  data = histogram_bins
)

# 5. Gráfico 3: gasto por quintil ----

# La caja va del percentil 25 al 75 y los bigotes del 10 al 90 del gasto
# monetario de los hogares con gasto positivo de cada quintil. Los
# colores son los bordes de las cajas del gráfico de R.

quintile_colors <- c(
  Q1 = "#A7BED3",
  Q2 = "#7DA6C2",
  Q3 = "#5B8FB4",
  Q4 = "#2E6E98",
  Q5 = "#154360"
)

spend_boxes <- households |>
  filter(!is.na(quintil_ingreso), !is.na(gasto), gasto > 0) |>
  summarise(
    p10 = wtd_quantile(gasto, fexp, 0.10),
    p25 = wtd_quantile(gasto, fexp, 0.25),
    p50 = wtd_quantile(gasto, fexp, 0.50),
    p75 = wtd_quantile(gasto, fexp, 0.75),
    p90 = wtd_quantile(gasto, fexp, 0.90),
    .by = quintil_ingreso
  ) |>
  arrange(quintil_ingreso) |>
  mutate(
    across(p10:p90, \(x) round(x, 2)),
    quintil = unname(quintile_labels[as.character(quintil_ingreso)]),
    etiqueta = usd_round(p50),
    color = unname(quintile_colors[as.character(quintil_ingreso)])
  ) |>
  select(quintil, p10, p25, p50, p75, p90, etiqueta, color)

grafico3_json <- list(
  id = "enighur-2026-grafico3",
  kind = "box",
  config = list(
    x = "quintil",
    low = "p10",
    q1 = "p25",
    median = "p50",
    q3 = "p75",
    high = "p90",
    median_label = "etiqueta",
    value = "p50",
    value_format = "currency_round",
    y_label = "Gasto monetario total mensual por hogar",
    x_label = "Quintiles de ingreso",
    palette = spend_boxes$color,
    tip_fields = list(
      list(field = "quintil", label = "Quintil"),
      list(field = "p90", label = "Percentil 90", format = "currency_round"),
      list(field = "p75", label = "Percentil 75", format = "currency_round"),
      list(field = "p50", label = "Mediana", format = "currency_round"),
      list(field = "p25", label = "Percentil 25", format = "currency_round"),
      list(field = "p10", label = "Percentil 10", format = "currency_round")
    )
  ),
  source_script = script_path,
  data = select(spend_boxes, -color)
)

# 6. Gráfico 4: gasto en gasolina por quintil ----

# Promedio por hogar sobre todos los hogares del grupo, incluidos los
# que no compran gasolina; la participación divide el gasto en gasolina
# para el gasto monetario total del grupo.

gasoline_by_group <- households |>
  filter(!is.na(quintil_ingreso)) |>
  mutate(grupo = as.character(quintil_ingreso)) |>
  bind_rows(
    households |>
      filter(!is.na(ingreso), !is.na(gasto)) |>
      mutate(grupo = "Nacional")
  )

gasoline_bars <- gasoline_by_group |>
  summarise(
    gasto_gasolina = sum(gasolina * fexp, na.rm = FALSE) /
      sum(fexp, na.rm = FALSE),
    participacion = sum(gasolina * fexp, na.rm = FALSE) /
      sum(gasto * fexp, na.rm = TRUE),
    hogares_compran = sum(fexp * (gasolina > 0), na.rm = FALSE) /
      sum(fexp, na.rm = FALSE),
    .by = grupo
  ) |>
  arrange(match(grupo, c("Nacional", "Q1", "Q2", "Q3", "Q4", "Q5"))) |>
  transmute(
    quintil = unname(quintile_labels[grupo]),
    gasto = round(gasto_gasolina, 1),
    participacion = round(100 * participacion, 1),
    hogares_compran = round(100 * hogares_compran, 1),
    etiqueta = paste0(usd_decimal(gasto), " | ", pct_decimal(participacion / 100))
  )

grafico4_json <- list(
  id = "enighur-2026-grafico4",
  kind = "horizontal-bar",
  config = list(
    category = "quintil",
    series = "quintil",
    category_order = c(
      "Q5 (más rico)", "Q4", "Q3", "Q2", "Q1 (más pobre)", "Nacional"
    ),
    value = "gasto",
    value_label = "Gasto promedio",
    value_format = "currency",
    label = "etiqueta",
    label_offset = 1,
    x_label = "Gasto mensual promedio en gasolina por hogar",
    x_domain = c(0, 75),
    margin_left = 130,
    hide_legend = TRUE,
    palette = list(
      "Q5 (más rico)" = "#1F618D",
      "Q4" = "#5499C7",
      "Q3" = "#8CBBD9",
      "Q2" = "#B8D2E8",
      "Q1 (más pobre)" = "#D9E6F2",
      "Nacional" = "#5C6B73"
    ),
    tip_fields = list(
      list(field = "quintil", label = "Quintil"),
      list(field = "gasto", label = "Gasto promedio", format = "currency"),
      list(field = "participacion", label = "Parte del gasto monetario", format = "percent_points"),
      list(field = "hogares_compran", label = "Hogares que compran gasolina", format = "percent_points")
    )
  ),
  source_script = script_path,
  data = gasoline_bars
)

# 7. Gráfico 5: provincias con mayor gasto ----

national_median <- province_spend |>
  filter(provincia == "Nacional") |>
  pull(mediana_gasto_total)

province_bars <- province_spend |>
  filter(provincia != "Nacional") |>
  slice_max(mediana_gasto_total, n = 5) |>
  transmute(
    provincia,
    mediana = round(mediana_gasto_total, 2),
    etiqueta = usd_round(mediana_gasto_total)
  )

grafico5_json <- list(
  id = "enighur-2026-grafico5",
  kind = "horizontal-bar",
  config = list(
    category = "provincia",
    series = "provincia",
    value = "mediana",
    value_label = "Mediana del gasto",
    value_format = "currency_round",
    label = "etiqueta",
    label_offset = 15,
    x_label = "Gasto corriente total mensual por hogar",
    x_domain = c(0, 2100),
    x_ticks_compact = c(0, 1000, 2000),
    margin_left = 110,
    hide_legend = TRUE,
    palette = set_names(
      as.list(if_else(province_bars$provincia == "Galápagos", "#C84244", "#6FA8DC")),
      province_bars$provincia
    ),
    tip_fields = list(
      list(field = "provincia", label = "Provincia"),
      list(field = "mediana", label = "Mediana del gasto", format = "currency_round")
    ),
    reference_x = round(national_median, 2),
    reference_label = paste0("Mediana nacional: ", usd_round(national_median))
  ),
  source_script = script_path,
  data = province_bars
)

# 8. Gráfico 6: productos por región ----

product_labels <- c("Leche entera en funda" = "Leche entera")

product_cells <- products_region |>
  transmute(
    region = ambito,
    producto = coalesce(unname(product_labels[producto]), producto),
    porcentaje = round(100 * share_hogares, 1),
    etiqueta = pct_decimal(share_hogares)
  )

product_order <- product_cells |>
  filter(region == "Nacional") |>
  arrange(desc(porcentaje)) |>
  pull(producto)

grafico6_json <- list(
  id = "enighur-2026-grafico6",
  kind = "heatmap",
  config = list(
    x = "region",
    y = "producto",
    fill = "porcentaje",
    cell_label = "etiqueta",
    x_domain = c("Nacional", "Costa", "Sierra", "Amazonía/Oriente"),
    y_domain = product_order,
    colors = c("#D5DEE8", "#17365A"),
    hide_legend = TRUE,
    x_axis_top = TRUE,
    category_mobile_labels = list(Nacional = "Nac.", `Amazonía/Oriente` = "Amaz."),
    height = 560,
    margin_left = 130,
    tip_fields = list(
      list(field = "producto", label = "Producto"),
      list(field = "region", label = "Región"),
      list(field = "porcentaje", label = "Hogares que lo compraron", format = "percent_points")
    )
  ),
  source_script = script_path,
  data = product_cells
)

# 9. Write outputs ----

charts <- list(
  grafico1 = grafico1_json,
  grafico2 = grafico2_json,
  grafico3 = grafico3_json,
  grafico4 = grafico4_json,
  grafico5 = grafico5_json,
  grafico6 = grafico6_json
)

iwalk(
  charts,
  \(chart, name) write_json(
    chart,
    file.path(output_dir, paste0(name, ".json")),
    auto_unbox = TRUE,
    digits = NA,
    pretty = TRUE,
    dataframe = "rows"
  )
)

message("JSON de los gráficos interactivos escritos en ", output_dir)
