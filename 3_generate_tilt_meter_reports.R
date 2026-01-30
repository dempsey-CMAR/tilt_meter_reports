# This script generates reports for all deployments in xxx

# SECTION 1: Read in document history and report files

# SECTION 2: Specify xxxx for which to generate reports

# SECTION 2: Generate report(s)

library(readr)
library(dplyr)
library(here)
library(readxl)
library(tilt)

# SECTION 1: SET UP ---------------------------------------------

county <- "pictou"

# qc files are exported to the << current >> folder so they are assembled with the
# ADCP current data
depls <- list.files(
  paste0("R:/data_branches/current/processed_data/deployment_data/", county),
  pattern = "TILT.rds", full.names = FALSE
) %>%
  tilt_extract_deployment_info2()

depls <- depls[2, ]

file_name <- paste(
  depls$deployment_id,
  gsub(pattern = " ", "_", depls$station),
  depls$depl_date,
  "Current_Report.pdf", sep = "_"
)

hist <- read_excel(
  "R:/tracking_sheets/current_report_tracker.xlsx", sheet = "Tracking"
) %>%
  filter(Depl_ID %in% depls$deployment_id)


# SECTION 2: GENERATE REPORTS --------------------------------------------------------

report <- here("3_tilt_meter_report_template.qmd")

sapply(depls$deployment_id, function(x) {

  quarto::quarto_render(
    input = report,
    output_file =  file_name[grep(x, file_name)],
    execute_params = list(
      depl_id = x,
      doc_version = filter(hist, Depl_ID == x)$Version,
      doc_date = as.character(filter(hist, Depl_ID == x)$Date),
      doc_notes = filter(hist, Depl_ID == x)$Amendments
    )
  )
})



# sapply(depls$deployment_id, function(x) {
#
#   rmarkdown::render(
#     input = report,
#     output_file = file_name,
#     params = list(
#       depl_id = x,
#       doc_hist = filter(doc_hist, Depl_ID == x))
#   )
# })

