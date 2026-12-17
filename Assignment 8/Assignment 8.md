# Assignment 8
Jared Tyler
2026-12-17

## Part 1: Heron sightings within the search area

``` r
bounds <- c(45.55, -64.70, 46.00, -64.25)
heron <- get_inat_obs(query = "Great Blue Heron", bounds = bounds)
plot(heron$longitude, heron$latitude)
#ggsave("./Assignment 8/images/Part 1/without_maps.png")

map("world", add = TRUE, fill = TRUE, col = adjustcolor("lightgrey", alpha.f = 0.5), border="darkgray")
#ggsave("./Assignment 8/images/Part 1/with_maps.png")
```

> In one or two sentences, describe what changed between the original
> plot we ran last week (without the maps addition) and your new plot
> with a visual reference via the maps line. Consider what you observed
> when adding the line of code from the `maps` package, and any spatial
> trends you notice.

After adding the following line of code,

``` r
map("world", add = TRUE, fill = TRUE, col = adjustcolor("lightgrey", alpha.f = 0.5), border="darkgray")
```

it modified my existing plot by adding an overlay of the local geography
(in this case, it’s just land vs. Fundy). Technically, all the
quantitative information was still there in the original plot (latitude
and longitude on the axes), but it doesn’t mean anything at all until
you add the context of the area. It’s also now interesting to note that
clusters of herons were sighted at various points on the shoreline, as
well as in the area of Waterfowl Park (which doesn’t actually show up on
this map).

![](images/Part%201/without_maps.png) ![](images/Part%201/with_maps.png)

![](images/BaseRHeronPlot.png)

# Base R plot of heron data with limits, labels, **and description** in the gfm file.

## Part 2: iNaturalist observations in 2026

> Check the earliest date in your 2026 data. If it is not near January
> 1st, write one sentence explaining why *(hint: how many results did we
> ask for, and which observations does `get_inat_obs()` return first?)*.

``` r
daily |> arrange(observed_on)
```

As seen from the above code snippet & output, the earliest date is April
22. We selected `max_results = 5000` and that’s exactly how many results
were returned, sorted by most recent first, which means there must have
been 5000 observations since April 22 and anything earlier than that got
paginated out.

![](images/DailyObservations2026.png)

## Part 3: Why is one date range so busy?

> Using your Part 2 plot and `head(daily)`, identify the date range with
> the most observations in `obs`. In a short paragraph (2-5 sentences),
> explain why observations could be higher during that range.

I visually inspected the plot to see roughly where the range was, and
plugged in a quick filter to get a closer look at it:

``` r
daily |> filter(
  lubridate::month(observed_on) >= 9,
  lubridate::month(observed_on) <= 11,
  count >= 100,
)
```

This turned out even better than expected. It returned only six rows,
two of which still falling below the obvious peaks.

I determined the peak date range was **Sept 22 to Sept 25**.
Unfortunately I wasn’t able to discern why there were so many
observations during this period. The only noteworthy thing I found was
that Mount Allison held its Pride Week celebrations during that same
date range (Sept 21 - 25), but I didn’t find any events related to
wildlife or nature spaces, or any sort of connection.

I found the information about Pride Week in [a news article on MtA’s
website](https://mta.ca/about/news/mount-allison-will-celebrate-pride-week-september-21-25-thu-09172026-0852).

## Part 4: A three-panel heron figure with cowplot

> Temperature (°C) and precipitation (mm) use different units. Decide
> how to show both clearly: two lines with a secondary axis,
> `facet_wrap()`, or two stacked line plots. Explain your choice in one
> sentence.

I chose to plot temperature and precipitation as two lines on the same
chart with a secondary axis because I think it’s intuitive to view these
two weather metrics as a pair, and because I had already learned how to
setup a secondary axis for my final project.

# Below the figure, write two or three sentences on any pattern you notice between weather and heron sightings, or note that you do not see one.

![](images/Comparative3PanelFigure.png)
