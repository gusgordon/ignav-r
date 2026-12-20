\name{ignav_search_round_trip}
\alias{ignav_search_round_trip}
\title{Search Round-Trip Flights}
\usage{
ignav_search_round_trip(
  origin,
  destination,
  departure_date,
  return_date,
  ...,
  client = ignav_client()
)
}
\arguments{
\item{origin}{3-letter IATA origin airport or metro code (for example,
\code{"SFO"} or \code{"NYC"}).}

\item{destination}{3-letter IATA destination airport or metro code (for
example, \code{"JFK"} or \code{"LON"}).}

\item{departure_date}{Outbound departure date as a \code{YYYY-MM-DD}
character string or a \code{\link[base]{Date}} object.}

\item{return_date}{Return date as a \code{YYYY-MM-DD} character string or a
\code{\link[base]{Date}} object, on or after \code{departure_date}.}

\item{...}{Optional named request body fields accepted by
\code{POST /api/fares/round-trip}, including all one-way filters plus
\code{return_time_range}. \code{NULL} values are omitted.}

\item{client}{An \code{\link{ignav_client}} object. Defaults to
\code{ignav_client()}.}
}
\value{
A named list parsed from the JSON response with fields \code{origin},
\code{destination}, \code{departure_date}, \code{return_date},
\code{itineraries} (each containing \code{price}, \code{outbound},
\code{inbound}, \code{cabin_class}, \code{bags}, \code{baggage_pricing},
\code{has_mixed_carriers}, and \code{ignav_id}), and \code{observed_at}.
}
\description{
Calls \code{POST /api/fares/round-trip} to compare whole-trip prices for
round-trip itineraries. Pass an itinerary's \code{ignav_id} to
\code{\link{ignav_booking_links}} to retrieve booking URLs.
}
\examples{
if (nzchar(Sys.getenv("IGNAV_API_KEY"))) {
  ignav_search_round_trip(
    origin = "SFO",
    destination = "JFK",
    departure_date = Sys.Date() + 30,
    return_date = Sys.Date() + 37,
    adults = 1
  )
}
}
