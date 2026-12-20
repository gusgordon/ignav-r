\docType{package}
\name{ignav-package}
\alias{ignav}
\alias{ignav-package}
\title{ignav: Interface to the 'Ignav' Flight Prices and Booking Links API}
\description{
Provides an 'httr2' interface to the 'Ignav' flight search API
(\url{https://ignav.com}), supporting airport IATA code lookups, one-way,
round-trip, multi-city, and open-jaw fare searches, 31-day cheapest-date
fare calendars, and direct booking link lookups.
}
\details{
Create a client with \code{\link{ignav_client}} (reading the
\env{IGNAV_API_KEY} environment variable by default) and call the endpoint
wrappers:
\itemize{
  \item \code{\link{ignav_health}} for unauthenticated API health checks.
  \item \code{\link{ignav_airports}} to resolve airport IATA codes.
  \item \code{\link{ignav_search_one_way}} for one-way flight searches.
  \item \code{\link{ignav_search_round_trip}} for round-trip flight searches.
  \item \code{\link{ignav_search_fares}} for 1 to 4 leg flexible searches.
  \item \code{\link{ignav_cheapest_dates}} for 31-day cheapest-date calendars.
  \item \code{\link{ignav_booking_links}} for direct booking URLs.
}
}
\seealso{
Useful links:
\itemize{
  \item \url{https://ignav.com}
  \item \url{https://ignav.com/docs/api-reference}
  \item \url{https://github.com/gusgordon/ignav-r}
  \item Report bugs at \url{https://github.com/gusgordon/ignav-r/issues}
}
}
\author{
Gus Gordon \email{gus@ignav.com}
}
\keyword{internal}
