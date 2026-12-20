\name{ignav_search_one_way}
\alias{ignav_search_one_way}
\title{Search One-Way Flights}
\usage{
ignav_search_one_way(
  origin,
  destination,
  departure_date,
  ...,
  client = ignav_client()
)
}
\arguments{
\item{origin}{3-letter IATA origin airport or metro code (for example,
\code{"SFO"} or \code{"NYC"}).}

\item{destination}{3-letter IATA destination airport or metro code (for
example, \code{"JFK"} or \code{"LON"}).}

\item{departure_date}{Departure date as a \code{YYYY-MM-DD} character
string or a \code{\link[base]{Date}} object.}

\item{...}{Optional named request body fields accepted by
\code{POST /api/fares/one-way}, such as \code{adults}, \code{children},
\code{infants_in_seat}, \code{infants_on_lap}, \code{cabin_class},
\code{max_stops}, \code{checked_bags}, \code{carry_on_bags},
\code{max_price}, \code{departure_time_range}, \code{airlines_include},
\code{airlines_exclude}, \code{allow_mixed_carriers},
\code{allow_third_party}, and \code{market}. \code{NULL} values are
omitted.}

\item{client}{An \code{\link{ignav_client}} object. Defaults to
\code{ignav_client()}.}
}
\value{
A named list parsed from the JSON response with fields \code{origin},
\code{destination}, \code{departure_date}, \code{return_date}
(\code{NULL} for one-way searches), \code{itineraries} (list of itinerary
lists containing \code{price}, \code{outbound}, \code{cabin_class},
\code{bags}, \code{baggage_pricing}, \code{has_mixed_carriers}, and
\code{ignav_id}), and \code{observed_at}.
}
\description{
Calls \code{POST /api/fares/one-way} to search outbound itineraries and
prices for a single departure date.
}
\examples{
if (nzchar(Sys.getenv("IGNAV_API_KEY"))) {
  ignav_search_one_way(
    origin = "SFO",
    destination = "JFK",
    departure_date = Sys.Date() + 30,
    max_stops = 0,
    cabin_class = "economy"
  )
}
}
