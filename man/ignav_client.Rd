\name{ignav_client}
\alias{ignav_client}
\alias{print.ignav_client}
\title{Create an Ignav API Client}
\usage{
ignav_client(
  api_key = Sys.getenv("IGNAV_API_KEY"),
  base_url = "https://ignav.com",
  timeout = 30
)

\method{print}{ignav_client}(x, ...)
}
\arguments{
\item{api_key}{Character string containing your Ignav API key. Defaults to
the \env{IGNAV_API_KEY} environment variable. Authenticated endpoints
require a non-empty key in the \code{X-Api-Key} header.}

\item{base_url}{Character string giving the API base URL. Defaults to
\code{"https://ignav.com"}. Trailing slashes are removed.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{30}.}

\item{x}{An \code{ignav_client} object to print.}

\item{...}{Unused; included for S3 \code{print} method compatibility.}
}
\value{
\code{ignav_client()} returns an object of class \code{"ignav_client"},
which is a named list containing \code{api_key}, \code{base_url}, and
\code{timeout}.

\code{print.ignav_client()} prints a summary of the client without revealing
the API key and returns \code{x} invisibly.
}
\description{
Constructs a reusable configuration object holding your Ignav API key, base
URL, and HTTP timeout for authenticated API requests.
}
\seealso{
\code{\link{ignav_airports}}, \code{\link{ignav_search_one_way}},
\code{\link{ignav_search_round_trip}}, \code{\link{ignav_search_fares}},
\code{\link{ignav_cheapest_dates}}, \code{\link{ignav_booking_links}}
}
\examples{
client <- ignav_client(api_key = "example-key")
client
}
