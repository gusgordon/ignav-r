\name{ignav_booking_links}
\alias{ignav_booking_links}
\title{Retrieve Booking Links for a Selected Itinerary}
\usage{
ignav_booking_links(ignav_id = NULL, ..., client = ignav_client())
}
\arguments{
\item{ignav_id}{Optional opaque itinerary identifier returned by a fare
search (preferred). Do not combine with manual flight, passenger, or market
fields.}

\item{...}{Optional named request body fields accepted by
\code{POST /api/fares/booking-links}. When \code{ignav_id} is provided,
only \code{allow_third_party} may be supplied. For manual lookups (when
\code{ignav_id} is \code{NULL}), supply \code{origin}, \code{destination},
\code{departure_date}, \code{outbound_carrier_code}, and
\code{outbound_flight_number}, plus optional \code{return_date},
\code{inbound_carrier_code}, \code{inbound_flight_number}, \code{adults},
\code{children}, \code{infants_in_seat}, \code{infants_on_lap},
\code{market}, and \code{allow_third_party}.}

\item{client}{An \code{\link{ignav_client}} object. Defaults to
\code{ignav_client()}.}
}
\value{
A named list parsed from the JSON response with fields \code{itinerary}
(selected itinerary details) and \code{booking_options} (list of option
groups covering \code{legs} or zero-based \code{leg_indexes}, each with a
\code{links} list containing \code{provider_name}, \code{provider_type},
\code{specificity}, \code{fare_name}, \code{price}, \code{baggage_pricing},
and \code{url}).
}
\description{
Calls \code{POST /api/fares/booking-links} to retrieve airline-direct (and
optionally third-party) booking URLs for a chosen itinerary.
}
\examples{
if (nzchar(Sys.getenv("IGNAV_API_KEY"))) {
  ignav_booking_links(ignav_id = "example-ignav-id")
}
}
