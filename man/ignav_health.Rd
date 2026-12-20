\name{ignav_health}
\alias{ignav_health}
\title{Check Ignav API Health}
\usage{
ignav_health(base_url = "https://ignav.com", timeout = 30)
}
\arguments{
\item{base_url}{Character string giving the API base URL. Defaults to
\code{"https://ignav.com"}.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{30}.}
}
\value{
A named list parsed from the JSON response with fields:
\describe{
  \item{ok}{Logical scalar (\code{TRUE}) indicating the API is serving
    requests.}
  \item{release}{Character string identifying the running release.}
}
}
\description{
Calls \code{GET /api/health} to verify that the Ignav API process is
serving requests and inspect the deployed release identifier. This endpoint
is public, unauthenticated, and does not require an API key.
}
\details{
No API key is required for \code{GET /api/health}; the example below checks
\env{IGNAV_API_KEY} only to skip live network requests during offline
checks.
}
\examples{
if (nzchar(Sys.getenv("IGNAV_API_KEY"))) {
  ignav_health()
}
}
