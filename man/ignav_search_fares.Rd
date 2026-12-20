\name{ignav_search_fares}
\alias{ignav_search_fares}
\title{Search Flexible One to Four Leg Flight Itineraries}
\usage{
ignav_search_fares(..., client = ignav_client())
}
\arguments{
\item{...}{Named request body fields accepted by \code{POST /api/fares/search}.
Supply either \code{legs} (a list of 1 to 4 leg lists, each with
\code{origin}, \code{destination}, \code{departure_date}, and optional
\code{max_stops} and \code{departure_time_range}) or shorthand top-level
route fields (\code{origin}, \code{destination}, \code{departure_date}, and
optional \code{return_date}, \code{departure_time_range},
\code{return_time_range}), plus optional shared filters such as
\code{adults}, \code{children}, \code{infants_in_seat},
\code{infants_on_lap}, \code{cabin_class}, \code{max_stops},
\code{checked_bags}, \code{carry_on_bags}, \code{max_price},
\code{airlines_include}, \code{airlines_exclude},
\code{allow_mixed_carriers}, \code{allow_third_party}, and \code{market}.}

\item{client}{An \code{\link{ignav_client}} object. Defaults to
\code{ignav_client()}.}
}
\value{
A named list parsed from the JSON response with fields \code{legs} (list of
requested leg summaries), \code{itineraries} (list of complete multi-leg
itinerary objects containing \code{price}, \code{legs}, \code{cabin_class},
\code{bags}, \code{baggage_pricing}, \code{has_mixed_carriers}, and
\code{ignav_id}), and \code{observed_at}.
}
\description{
Calls \code{POST /api/fares/search} to search 1 to 4 chronological flight
legs in a single request, supporting one-way, round-trip, open-jaw, and
multi-city itineraries.
}
\examples{
if (nzchar(Sys.getenv("IGNAV_API_KEY"))) {
  ignav_search_fares(
    legs = list(
      list(
        origin = "SFO",
        destination = "JFK",
        departure_date = Sys.Date() + 30
      ),
      list(
        origin = "BOS",
        destination = "SFO",
        departure_date = Sys.Date() + 37
      )
    ),
    cabin_class = "economy"
  )
}
}
