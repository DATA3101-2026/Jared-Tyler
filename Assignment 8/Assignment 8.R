library(tidyverse)
library(httr2)
library(rinat)
library(RJSONIO)
library(sf)
library(cowplot) # cowplot helps when combining multiple plots into one figure
library(maps)
library(jsonlite)
library(lubridate)


# ---- Setup ----

if (!dir.exists("./Assignment 8/data/")) dir.create("./Assignment 8/data/", recursive = TRUE)
if (!dir.exists("./Assignment 8/images/Part 1/")) dir.create("./Assignment 8/images/Part 1/", recursive = TRUE)

# A function to keep it simple & consistent whenever I want to download data and save it to a file
load_data <- function(cache_file, fetch_fn) {
  cache_file <- str_c("./Assignment 8/data/", cache_file)
  if (file.exists(cache_file)) {
    print(str_c("reading cache ", cache_file))
    return(
      read_file(cache_file) |> fromJSON() |> as_tibble()
    )
  }

  print("fetching data ...")
  data <- fetch_fn()

  print(str_c("writing cache ", cache_file))
  write(toJSON(data), cache_file)

  return(
    data |> as_tibble()
  )
}


# ---- Part 1: Heron sightings within the search area ----


# Search area around Sackville; c(south lat, west lon, north lat, east lon)
bounds <- c(45.55, -64.70, 46.00, -64.25)

heron <- load_data("./heron.json", function() {
  get_inat_obs(query = "Great Blue Heron", bounds = bounds)
})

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

# map() draws on the top layer, so I had to draw the points separately after drawing the map
points(heron$longitude, heron$latitude,
  xlim = c(bounds[2], bounds[4]), xaxp = c(bounds[2], bounds[4], 9),
  ylim = c(bounds[1], bounds[3]), yaxp = c(bounds[1], bounds[3], 9),
  pch = "🦩", col = "blue", cex = 1.5,
)

# added a little "Sackville" indicator just for fun
map.cities(canada.cities, col = "red", vfont = c("serif", "bold"), pos = 1, offset = 1.4, cex = 1.2)

# TODO ggsave("./Assignment 8/images/BaseRHeronPlot.png")


# ---- Part 2: iNaturalist observations in 2026 ----


obs <- load_data("./observations_2026.json", function() {
  get_inat_obs(bounds = bounds, year = 2026, maxresults = 5000)
})

daily <- obs |>
  filter(lubridate::year(observed_on) == 2026) |>
  group_by(observed_on) |>
  mutate(observed_on = as_date(observed_on)) |>
  summarise(count = n())

ggplot(daily, aes(x = observed_on, y = count)) +
  geom_col(fill = "springgreen3") +
  # the newest observation was on Dec 14, so we're going from Jan 1 - Dec 14, 2026
  scale_x_date(date_breaks = "month", date_labels = "%b", limits = c(as_date("2026-01-01"), as_date("2026-12-14"))) +
  labs(
    title = "Daily iNaturalist Observations in 2026",
    subtitle = "Data Source: iNaturalist (package: rinat)",
    x = "Date of Observation",
    y = "Daily Observation Count"
  )

ggsave("./Assignment 8/images/DailyObservations2026.png", width = 1600, height = 900, units = "px")


# ---- Part 3: Why is one date range so busy? ----


daily |> filter(
  lubridate::month(observed_on) >= 9,
  lubridate::month(observed_on) <= 11,
  count >= 100,
)

daily |> filter(
  observed_on >= "2026-09-22",
  observed_on <= "2026-09-25",
)


# ---- Part 4: A three-panel heron figure with cowplot ----


heron_2026 <- heron |>
  filter(lubridate::year(observed_on) == 2026) |>
  mutate(observed_on = as_date(observed_on))

# Panel A: Map
panel_a <- inat_map(heron_2026, plot = FALSE, map = "world") +
  xlim(bounds[2], bounds[4]) +
  ylim(bounds[1], bounds[3]) +
  labs(
    title = "Heron sightings near Sackville, NB in 2026",
    subtitle = "Data Source: iNaturalist (package: rinat)",
    x = "Longitude (degrees)",
    y = "Latitude (degrees)",
  )


# Panel B: Dates sighted
heron_daily <- heron_2026 |>
  # there weren't many observations per day, so I grouped by week instead
  group_by(week = lubridate::week(observed_on)) |>
  summarise(count = n(), week_start = min(observed_on))

panel_b <- ggplot(heron_daily, aes(x = week_start, y = count)) +
  geom_col(fill = "blue") +
  # inspecting the dataframe showed that we have observation data from May 9 - Nov 22, 2026
  scale_x_date(date_breaks = "month", date_labels = "%b", limits = c(as_date("2026-05-09"), as_date("2026-11-22"))) +
  labs(
    title = "Weekly Heron sightings near Sackville, NB in 2026",
    subtitle = "Data Source: iNaturalist (package: rinat)",
    x = "Date of Observation",
    y = "Weekly Observation Count"
  )

# Panel C: Weather on those dates
weather <- load_data("./weather-history.json", function() {
  # Dunn building coords
  lat <- 45.902055
  lon <- -64.373069

  data <- request("https://archive-api.open-meteo.com/v1/archive") |>
    req_url_query(
      latitude = lat,
      longitude = lon,
      # same date range as heron_daily above
      start_date = "2026-05-09",
      end_date = "2026-11-22",
      daily = "temperature_2m_mean,precipitation_sum",
      timezone = "America/Halifax",
    ) |>
    req_perform() |>
    resp_body_json()

  return(
    as_tibble(data$daily) |>
      # easier names to work with
      rename(
        date = time,
        temperature = temperature_2m_mean,
        rain = precipitation_sum,
      ) |>
      # fields contained 1-element lists; had to unwrap them
      mutate(
        date = unlist(date),
        temperature = unlist(temperature),
        rain = unlist(rain),
      )
  )
})

weather <- weather |> mutate(date = as_date(date))

# adding a secondary axis requires scaling it to the primary axis
max_rain <- max(weather$rain)
max_temp <- max(weather$temperature)
scale_rain_data <- \(y) y * (max_temp / max_rain)
scale_rain_axis <- \(y) y * (max_rain / max_temp)

panel_c <- ggplot(weather, aes(x = date)) +
  geom_line(mapping = aes(y = temperature, color = "Temperature"), linewidth = 0.75) +
  geom_line(mapping = aes(y = scale_rain_data(rain), color = "Precipitation")) +
  # same date range as heron_daily above
  scale_x_date(date_breaks = "month", date_labels = "%b", limits = c(as_date("2026-05-09"), as_date("2026-11-22"))) +
  scale_y_continuous(sec.axis = sec_axis(name = "Total Precipitation (mm)", transform = scale_rain_axis)) +
  labs(
    title = "Daily Weather near Sackville, NB in 2026",
    subtitle = "Data Source: https://archive-api.open-meteo.com/v1/archive",
    color = "",
    x = "Date",
    y = "Mean Temperature (°C)",
  )

# Combining the plots via cowplot
cowplot::plot_grid(panel_a, panel_b, panel_c, labels = "AUTO", ncol = 1, align = "v")

ggsave("./Assignment 8/images/Comparative3PanelFigure.png")
