# January 30, 2026

library(here)
library(quarto)
library(tilt)

################ update this ################
county <- "Pictou"
############################################

path <- file.path("R:/data_branches/current/tilt_meter/processed_data/deployment_data")

depls <- list.files(
  paste0(path, "/", tolower(county), "/new"),
  pattern = ".rds", full.names = TRUE
)

# export html file for each county showing the flagged observations
sapply(depls, function(x) {

  quarto_render(
    input = here("2_apply_qc_tests_tilt_meter_template.qmd"),
    output_file = paste0(
      tilt_extract_deployment_info2(x)$depl_date, "_",
      tilt_extract_deployment_info2(x)$station,
      ".html"
    ),
    execute_params = list(depl_file = x))
})



# Single Deployment -------------------------------------------------------
x <- depls[18]
depl_file <- x
quarto_render(
  input = here("2_apply_qc_tests_tilt_meter_template.qmd"),
  output_file = paste0(
    tilt_extract_deployment_info2(x)$depl_date, "_",
    tilt_extract_deployment_info2(x)$station,
    ".html"
  ),
  execute_params = list(depl_file = x))



