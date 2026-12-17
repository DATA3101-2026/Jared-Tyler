library(tidyverse)
library(httr2)
library(rinat)
library(RJSONIO)
library(sf)
library(cowplot) # TODO describe what cowplot does
library(maps)


# ---- Setup ----

load_data <- function(cache_file, fetch_fn) {
  cache_file <- str_c("./Assignment 8/data/", cache_file)
  if (file.exists(cache_file)) {
    # print(str_c("reading cache ", cache_file))
    return(read_json(cache_file))
  }

  # print("fetching data ...")
  data <- fetch_fn()
  # print(str_c("writing cache ", cache_file))
  # if (!dir.exists("./Assignment 8/data/")) dir.create("./Assignment 8/data/", recursive = TRUE)
  # write(toJSON(data), cache_file)

  data
}


# ---- Part 1: Heron sightings within the search area ----

# Search area around Sackville; c(south lat, west lon, north lat, east lon)
bounds <- c(45.55, -64.70, 46.00, -64.25)

heron <- load_data("./heron.json", function() {
  get_inat_obs(query = "Great Blue Heron", bounds = bounds)
})

# latitude: 45.81341, longitude: -64.38258
# heron <- heron |>
#   filter(latitude >= 45.81340, latitude <= 45.81342) |>
#   filter(longitude >= -64.38259, longitude <= -64.38257)

plot(heron$longitude, heron$latitude,
  type = "n",
  xlim = c(bounds[2], bounds[4]), xaxp = c(bounds[2], bounds[4], 9),
  ylim = c(bounds[1], bounds[3]), yaxp = c(bounds[1], bounds[3], 9),
  cex.sub = 0.8, cex.lab = 1.3, cex.main = 1.5,
  main = "Heron sightings near Sackville, NB",
  sub = "Data Source: iNaturalist (package: rinat)",
  xlab = "Longitude (degrees)", ylab = "Latitude (degrees)",
)

map("world", add = TRUE, fill = TRUE, border = "darkblue", col = adjustcolor("lightgrey", alpha.f = 0.5))

points(heron$longitude, heron$latitude,
  xlim = c(bounds[2], bounds[4]), xaxp = c(bounds[2], bounds[4], 9),
  ylim = c(bounds[1], bounds[3]), yaxp = c(bounds[1], bounds[3], 9),
  pch = "🦩", col = "blue", cex = 1.5,
)

map.cities(canada.cities, col = "red", vfont = c("serif", "bold"), pos = 1, offset = 1.4, cex = 1.2)


# ---- Part 2: iNaturalist observations in 2026 ----


# ---- Part 3: Why is one date range so busy? ----


# ---- Part 4: A three-panel heron figure with cowplot ----

weather <- load_data("./weather-test.json", function() {
  # Dunn building coords
  lat <- 45.902055
  lon <- -64.373069

  # Creating an API request
  resp <- request("https://api.open-meteo.com/v1/forecast") |>
    req_url_query(
      latitude = lat,
      longitude = lon,
      current = "temperature_2m,wind_speed_10m,wind_direction_10m,cloud_cover"
    ) |>
    req_perform()

  resp_body_json(resp)
})
