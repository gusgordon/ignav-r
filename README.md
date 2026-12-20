# ignav

An R client for the [Ignav](https://ignav.com) flight prices and booking links API, built on `httr2`.

## Installation

Install the development version from GitHub:

```r
# install.packages("remotes")
remotes::install_github("gusgordon/ignav-r")
```

## Authentication

Sign up for an API key at [ignav.com/signup](https://ignav.com/signup) and set the `IGNAV_API_KEY` environment variable (for example in `~/.Renviron`):

```r
Sys.setenv(IGNAV_API_KEY = "your-api-key")
```

You can also pass a key explicitly with `ignav_client(api_key = "your-api-key")`.

## Quick Start

```r
library(ignav)

# Check API health (no API key required)
ignav_health()

# Resolve airport IATA codes
ignav_airports("London", limit = 5)

# Compare cheapest fares across up to 31 departure dates
cal <- ignav_cheapest_dates(
  origin = "SFO",
  destination = "JFK",
  departure_date_range = list(
    start = Sys.Date() + 30,
    end = Sys.Date() + 44
  ),
  stay_days = 7
)

# Search one-way flights
ow <- ignav_search_one_way(
  origin = "SFO",
  destination = "JFK",
  departure_date = Sys.Date() + 30,
  max_stops = 0,
  cabin_class = "economy"
)

# Search round-trip flights
rt <- ignav_search_round_trip(
  origin = "SFO",
  destination = "JFK",
  departure_date = Sys.Date() + 30,
  return_date = Sys.Date() + 37,
  adults = 1
)

# Search open-jaw or multi-city itineraries (1 to 4 legs)
mc <- ignav_search_fares(
  legs = list(
    list(origin = "SFO", destination = "JFK", departure_date = Sys.Date() + 30),
    list(origin = "BOS", destination = "SFO", departure_date = Sys.Date() + 37)
  )
)

# Look up booking links for a selected itinerary
links <- ignav_booking_links(ignav_id = ow$itineraries[[1]]$ignav_id)
```

## Documentation

- [Ignav Quickstart](https://ignav.com/docs/quickstart)
- [Ignav API Reference](https://ignav.com/docs/api-reference)

## License

MIT. See `LICENSE` for details.
