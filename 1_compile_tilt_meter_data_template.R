# DATE: 2025-03-17
# NAME:
# tilt VERSION: 0.0.1
# NOTES:

# SECTION 1: Generate File Path
# Update station and depl_date with the station name and deployment date of interest

# SECTION 2: Compile & View

# SECTION 3: Check station location Check station coordinates in the ocean and did not drift.

# SECTION 4: Identify Trim Dates
# use the trimdates app to zoom in on the start and end of the deployment
# record the timestamp of the first and last observations

# SECTION 5: Trim Data

# SECTION 6: Export Data
# export compiled data as an csv file in the county/new folder

library(data.table)
library(dplyr)
library(leaflet)
library(lubridate)
library(sensorstrings)
library(tilt)

# SECTION 1: **Generate File Path** -------------------------------------------------------------

depl_station <- "Careys Point" # must match metadata tracking sheet
depl_date <- "2024-09-19"

path <- tilt_import_path(depl_station, depl_date)

depl_info <- tilt_read_tracking() %>%
  dplyr::filter(station == depl_station, deployment_date == as_date(depl_date))

# depl_id <- depl_info$deployment_id
# county <- depl_info$county
# waterbody <- depl_info$waterbody
# station <- depl_station

# SECTION 2: Compile & View -----------------------------------------------------------------

files <- list.files(path, pattern = "*csv")

sn <- tilt_extract_sn(files)

dat_raw <- tilt_read_data(path, files)

# this might take a few minutes to plot
dat_raw %>%
  tilt_pivot_longer() %>%
  tilt_plot_ts()

# SECTION 3: Check Station Location ---------------------------------------

st_location <- data.frame(
  station = depl_station,
  latitude = depl_info$deployment_latitude,
  longitude = depl_info$deployment_longitude,
  retrieval_latitude = depl_info$retrieval_latitude,
  retrieval_longitude = depl_info$retrieval_longitude
)

#ss_check_station_radius(st_location) # checks against water quality stations
ss_check_station_in_ocean(st_location) # slow because reads in shape file
ss_check_station_drift(st_location, max_drift = 0)

leaflet(st_location) %>%
  addProviderTiles(providers$CartoDB.Positron) %>%
  addCircleMarkers(
    data = st_location,
    lng = ~longitude, lat = ~latitude, label = ~station,
    weight = 1, fillOpacity = 0.75, radius = 5
  ) %>%
  addScaleBar(
    position = "bottomleft",
    options = scaleBarOptions(imperial = FALSE)
  )


# SECTION 4: Identify Trim Dates --------------------------------------------------------------
# if the app viewer is blank, click "Open in Browser"
# close the app between deployment start and deployment end

# deployment start
tilt_open_trimdates_app(dat_raw, filter_to = "start", period = "7 days")

# enter timestamp for first GOOD observation:
depl_start <- as_datetime("2024-09-19 15:43:00")

# deployment end
tilt_open_trimdates_app(dat_raw, filter_to = "end", period = "14 days")

# enter timestamp for last GOOD observation:
depl_end <- as_datetime('2024-11-28 14:22:00')

# SECTION 5: Trim Data --------------------------------------------------------------

dat <- dat_raw %>%
  filter(timestamp_utc >= depl_start, timestamp_utc <= depl_end)

# review and adjust if necessary
tilt_open_trimdates_app(dat, filter_to = "start", period = "2 days")
tilt_open_trimdates_app(dat, filter_to = "end", period = "2 days")

tilt_plot_ts(dat, geom = "line", n_col = 1, scales = "free")

# SECTION 6: Export Data ------------------------------------------------------------------

dat <- dat %>%
  mutate(
    deployment_id = depl_info$depl_id,
    county = depl_info$county,
    waterbody = depl_info$waterbody,
    station = depl_info$depl_station,
  #  bin_height_above_sea_floor_m =
  ) %>%
  select(
    deployment_id, county, waterbody, station, timestamp_utc,
    bin_height_above_sea_floor_m,
    everything()
  )

export_path <- tilt_export_path(depl_info)

saveRDS(dat, export_path)

