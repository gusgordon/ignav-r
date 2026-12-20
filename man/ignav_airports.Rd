\name{ignav_airports}
\alias{ignav_airports}
\title{Look Up Airport IATA Codes}
\usage{
ignav_airports(q, limit = NULL, client = ignav_client())
}
\arguments{
\item{q}{Character string search query matching an airport code, airport
name, city, or country (at least 2 characters on the API).}

\item{limit}{Optional whole number between 1 and 20 giving the maximum
number of airport matches to return. Defaults to \code{NULL} (API default
of 10).}

\item{client}{An \code{\link{ignav_client}} object. Defaults to
\code{ignav_client()}.}
}
\value{
A list of airport records parsed from the JSON array returned by
\code{GET /api/airports}. Each element is a named list with character fields
\code{code}, \code{name}, \code{city}, and \code{country}.
}
\description{
Calls \code{GET /api/airports} to resolve a city, country, airport name, or
code into concrete 3-letter airport IATA codes.
}
\examples{
if (nzchar(Sys.getenv("IGNAV_API_KEY"))) {
  ignav_airports("London", limit = 5)
}
}
