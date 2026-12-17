Assignment 8
================
Jared Tyler
17 December 2026

## Part 1: Heron sightings within the search area

![](images/BaseRHeronPlot.png)

> In one or two sentences, describe what changed between the original
> plot we ran last week (without the maps addition) and your new plot
> with a visual reference via the maps line. Consider what you observed
> when adding the line of code from the `maps` package, and any spatial
> trends you notice.

After adding the following line of code,

``` r
map("world", add = TRUE, fill = TRUE, col = adjustcolor("lightgrey", alpha.f = 0.5), border = "darkgray")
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

## Part 2: iNaturalist observations in 2026

> Check the earliest date in your 2026 data. If it is not near January
> 1st, write one sentence explaining why *(hint: how many results did we
> ask for, and which observations does `get_inat_obs()` return first?)*.

``` r
daily |> arrange(observed_on)
```

    ## # A tibble: 144 × 2
    ##    observed_on count
    ##    <date>      <int>
    ##  1 2026-04-22     23
    ##  2 2026-04-25      1
    ##  3 2026-04-29      5
    ##  4 2026-04-30      3
    ##  5 2026-05-01      1
    ##  6 2026-05-06      1
    ##  7 2026-05-17      1
    ##  8 2026-05-18      3
    ##  9 2026-05-24      5
    ## 10 2026-05-25      1
    ## # ℹ 134 more rows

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

    ## # A tibble: 6 × 2
    ##   observed_on count
    ##   <date>      <int>
    ## 1 2026-09-21    101
    ## 2 2026-09-22    866
    ## 3 2026-09-23    548
    ## 4 2026-09-24    953
    ## 5 2026-09-25    455
    ## 6 2026-09-27    144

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

![](images/Comparative3PanelFigure.png) I’m surprised to say that I
don’t notice any pattern between weather and heron sightings in this
figure. The weather (both temperature and precipitation) seem to be
following their usual trends, with nothing more special about that
late-September period than many others.
