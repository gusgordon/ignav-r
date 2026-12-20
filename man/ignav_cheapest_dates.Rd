\name{ignav_cheapest_dates}
\alias{ignav_cheapest_dates}
\title{Compare Cheapest Fares Across Up to 31 Departure Dates}
\usage{
ignav_cheapest_dates(
  origin,
  destination,
  departure_date_range,
  ...,
  client = ignav_client()
)
}
\arguments{
\item{origin}{3-letter IATA origin airport or metro code (for example,
\code{"NYC"} or \code{"SFO"}).}

\item{destination}{3-letter IATA destination airport or metro code (for
example, \code{"LON"} or \code{"JFK"}).}

\item{departure_date_range}{A named list with \code{start} and \code{end}
elements (each a \code{YYYY-MM-DD} character string or
\code{\link[base]{Date}} object) spanning 1 to 31 inclusive dates.}

\item{...}{Optional named request body fields accepted by
\code{POST /api/fares/cheapest-dates}, such as \code{stay_days},
\code{adults}, \code{children}, \code{infants_in_seat},
\code{infants_on_lap}, \code{cabin_class}, \code{max_stops},
\code{carry_on_bags}, \code{checked_bags}, \code{max_price},
\code{departure_time_range}, \code{return_time_range}, and \code{market}.
\code{NULL} values are omitted.}

\item{client}{An \code{\link{ignav_client}} object. Defaults to
\code{ignav_client()}.}
}
\value{
A named list parsed from the JSON response with fields \code{origin},
\code{destination}, \code{dates} (list of date entries containing
\code{departure_date}, \code{return_date}, \code{price}, and \code{status}
equal to \code{"priced"} or \code{"no_price"}), and \code{observed_at}.
}
\description{
Calls \code{POST /api/fares/cheapest-dates} to compare lowest estimated
whole-trip fares across a window of up to 31 departure dates. Follow up
with \code{\link{ignav_search_one_way}},
\code{\link{ignav_search_round_trip}}, or \code{\link{ignav_search_fares}}
for exact itineraries and booking links.
}
\examples{
if (nzchar(Sys.getenv("IGNAV_API_KEY"))) {
  ignav_cheapest_dates(
    origin = "SFO",
    destination = "JFK",
    departure_date_range = list(
      start = Sys.Date() + 30,
      end = Sys.Date() + 37
    ),
    stay_days = 7
  )
}
}
