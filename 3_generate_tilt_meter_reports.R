# This script generates reports for all deployments in xxx

# SECTION 1: Read in document history and report files

# SECTION 2: Specify xxxx for which to generate reports

# SECTION 2: Generate report(s)

# SECTION 1: SET UP ---------------------------------------------

library(readr)
library(dplyr)
library(here)
library(readxl)
library(tilt)

doc_hist <- read_excel(
  "R:/tracking_sheets/current_report_tracker.xlsx", sheet = "Tracking"
) %>%
  mutate(Date = as.character(Date)) %>%
  select(Depl_ID, Version, Date, Amendments)

report <- here("3_tilt_meter_report_template.Rmd")

# SECTION 1: SET UP ---------------------------------------------

county <- "halifax"

depls <- list.files(
  paste0("R:/data_branches/current/tilt_meter/processed_data/qc_data/", county),
  pattern = ".rds",
  full.names = FALSE
) %>%
  tilt_extract_deployment_info2()
#depl_id <- depls$deployment_id

file_name <- paste(
  depls$deployment_id,
  gsub(pattern = " ", "_", depls$station),
  depls$depl_date,
  "Current_Report.docx", sep = "_"
)

# SECTION 2: GENERATE REPORTS --------------------------------------------------------

sapply(depls$deployment_id, function(x) {

  rmarkdown::render(
    input = report,
    output_file = file_name,
    params = list(
      depl_id = x,
      doc_hist = filter(doc_hist, Depl_ID == x))
  )
})

