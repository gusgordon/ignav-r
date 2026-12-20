read_req_body_text <- function(req) {
  raw_data <- req$body$data
  if (is.raw(raw_data)) rawToChar(raw_data) else as.character(raw_data)
}

read_req_body_json <- function(req) {
  jsonlite::fromJSON(read_req_body_text(req), simplifyVector = FALSE)
}

test_that("ignav_health calls GET /api/health without X-Api-Key", {
  captured <- NULL
  httr2::local_mocked_responses(function(req) {
    captured <<- req
    httr2::response_json(
      status_code = 200L,
      body = list(ok = TRUE, release = "2026.12.20-abc123")
    )
  })

  res <- ignav_health(base_url = "https://ignav.com/")

  expect_equal(captured$method, "GET")
  expect_equal(captured$url, "https://ignav.com/api/health")
  expect_null(captured$headers[["X-Api-Key"]])
  expect_true(res$ok)
  expect_equal(res$release, "2026.12.20-abc123")
})

test_that("ignav_airports sends query params and X-Api-Key header", {
  client <- ignav_client(api_key = "test-key")
  captured <- NULL

  httr2::local_mocked_responses(function(req) {
    captured <<- req
    httr2::response_json(
      status_code = 200L,
      body = list(
        list(
          code = "LHR",
          name = "London Heathrow Airport",
          city = "London",
          country = "United Kingdom"
        ),
        list(
          code = "LGW",
          name = "London Gatwick Airport",
          city = "London",
          country = "United Kingdom"
        )
      )
    )
  })

  res <- ignav_airports("London", limit = 5, client = client)

  expect_equal(captured$method, "GET")
  expect_equal(
    httr2::req_get_headers(captured, redacted = "reveal")[["X-Api-Key"]],
    "test-key"
  )
  expect_equal(
    httr2::req_get_headers(captured, redacted = "redact")[["X-Api-Key"]],
    "<REDACTED>"
  )
  expect_match(captured$url, "^https://ignav\\.com/api/airports\\?")
  expect_match(captured$url, "q=London")
  expect_match(captured$url, "limit=5")
  expect_length(res, 2L)
  expect_equal(res[[1]]$code, "LHR")
  expect_equal(res[[2]]$city, "London")

  expect_error(ignav_airports("", client = client), "`q`")
  expect_error(ignav_airports("LON", limit = 0, client = client), "`limit`")
  expect_error(ignav_airports("LON", limit = 21, client = client), "`limit`")
  expect_error(ignav_airports("LON", limit = 2.5, client = client), "`limit`")
})

test_that("ignav_search_one_way serializes body and parses itinerary response", {
  client <- ignav_client(api_key = "test-key")
  captured <- NULL

  httr2::local_mocked_responses(function(req) {
    captured <<- req
    httr2::response_json(
      status_code = 200L,
      body = list(
        origin = "SFO",
        destination = "JFK",
        departure_date = "2027-02-18",
        return_date = NULL,
        observed_at = "2026-12-20T10:00:00Z",
        itineraries = list(
          list(
            price = list(amount = 249, currency = "USD", status = "verified"),
            outbound = list(
              carrier = "UA",
              duration_minutes = 335L,
              segments = list(
                list(
                  marketing_carrier_code = "UA",
                  flight_number = "101",
                  operating_carrier_name = "United Airlines",
                  departure_airport = "SFO",
                  departure_time_local = "2027-02-18T08:00:00",
                  departure_timezone = "America/Los_Angeles",
                  departure_time_utc = "2027-02-18T16:00:00Z",
                  arrival_airport = "JFK",
                  arrival_time_local = "2027-02-18T16:35:00",
                  arrival_timezone = "America/New_York",
                  arrival_time_utc = "2027-02-18T21:35:00Z",
                  duration_minutes = 335L,
                  aircraft = "Boeing 757-200"
                )
              )
            ),
            inbound = NULL,
            cabin_class = "economy",
            bags = list(carry_on = 1L, checked = 0L),
            baggage_pricing = list(
              carry_on_bags = 1L,
              checked_bags = 0L,
              status = "reported_included"
            ),
            has_mixed_carriers = FALSE,
            ignav_id = "itinerary-id-001"
          )
        )
      )
    )
  })

  res <- ignav_search_one_way(
    origin = "SFO",
    destination = "JFK",
    departure_date = as.Date("2027-02-18"),
    adults = 1L,
    cabin_class = "economy",
    max_stops = 0L,
    carry_on_bags = 1L,
    airlines_include = "UA",
    departure_time_range = list(earliest_hour = 6L, latest_hour = 12L),
    max_price = NULL,
    client = client
  )

  expect_equal(captured$method, "POST")
  expect_equal(captured$url, "https://ignav.com/api/fares/one-way")
  expect_equal(
    httr2::req_get_headers(captured, redacted = "reveal")[["X-Api-Key"]],
    "test-key"
  )

  raw_body <- read_req_body_text(captured)
  expect_match(raw_body, '"airlines_include":\\["UA"\\]')

  sent <- read_req_body_json(captured)
  expect_equal(sent$origin, "SFO")
  expect_equal(sent$destination, "JFK")
  expect_equal(sent$departure_date, "2027-02-18")
  expect_equal(sent$max_stops, 0L)
  expect_equal(sent$carry_on_bags, 1L)
  expect_equal(sent$airlines_include, list("UA"))
  expect_equal(sent$departure_time_range$earliest_hour, 6L)
  expect_false("max_price" %in% names(sent))

  expect_equal(res$origin, "SFO")
  expect_equal(res$itineraries[[1]]$ignav_id, "itinerary-id-001")
  expect_equal(res$itineraries[[1]]$price$amount, 249)
  expect_equal(res$itineraries[[1]]$baggage_pricing$status, "reported_included")
})

test_that("ignav_search_round_trip sends return_date and return_time_range", {
  client <- ignav_client(api_key = "test-key")
  captured <- NULL

  httr2::local_mocked_responses(function(req) {
    captured <<- req
    httr2::response_json(
      status_code = 200L,
      body = list(
        origin = "SFO",
        destination = "JFK",
        departure_date = "2027-02-18",
        return_date = "2027-02-25",
        observed_at = "2026-12-20T10:00:00Z",
        itineraries = list(
          list(
            price = list(amount = 420, currency = "USD", status = "verified"),
            outbound = list(carrier = "DL", duration_minutes = 340L, segments = list()),
            inbound = list(carrier = "DL", duration_minutes = 370L, segments = list()),
            cabin_class = "economy",
            has_mixed_carriers = FALSE,
            ignav_id = "rt-id-002"
          )
        )
      )
    )
  })

  res <- ignav_search_round_trip(
    origin = "SFO",
    destination = "JFK",
    departure_date = as.Date("2027-02-18"),
    return_date = as.Date("2027-02-25"),
    return_time_range = list(earliest_hour = 14L, latest_hour = 20L),
    allow_third_party = FALSE,
    market = "US",
    client = client
  )

  expect_equal(captured$url, "https://ignav.com/api/fares/round-trip")
  sent <- read_req_body_json(captured)
  expect_equal(sent$return_date, "2027-02-25")
  expect_equal(sent$return_time_range$latest_hour, 20L)
  expect_identical(sent$allow_third_party, FALSE)
  expect_equal(res$itineraries[[1]]$inbound$carrier, "DL")
})

test_that("ignav_search_fares supports multi-leg and shorthand requests", {
  client <- ignav_client(api_key = "test-key")
  captured <- NULL

  httr2::local_mocked_responses(function(req) {
    captured <<- req
    httr2::response_json(
      status_code = 200L,
      body = list(
        legs = list(
          list(origin = "SFO", destination = "JFK", departure_date = "2027-02-18"),
          list(origin = "BOS", destination = "SFO", departure_date = "2027-02-25")
        ),
        itineraries = list(
          list(
            price = list(amount = 510, currency = "USD", status = "verified"),
            legs = list(
              list(carrier = "UA", duration_minutes = 335L, segments = list()),
              list(carrier = "UA", duration_minutes = 390L, segments = list())
            ),
            cabin_class = "economy",
            has_mixed_carriers = FALSE,
            ignav_id = "flex-id-003"
          )
        ),
        observed_at = "2026-12-20T10:00:00Z"
      )
    )
  })

  res <- ignav_search_fares(
    legs = list(
      list(
        origin = "SFO",
        destination = "JFK",
        departure_date = as.Date("2027-02-18")
      ),
      list(
        origin = "BOS",
        destination = "SFO",
        departure_date = "2027-02-25",
        max_stops = 0L
      )
    ),
    cabin_class = "economy",
    client = client
  )

  expect_equal(captured$url, "https://ignav.com/api/fares/search")
  sent <- read_req_body_json(captured)
  expect_length(sent$legs, 2L)
  expect_equal(sent$legs[[1]]$departure_date, "2027-02-18")
  expect_equal(sent$legs[[2]]$max_stops, 0L)
  expect_equal(res$itineraries[[1]]$ignav_id, "flex-id-003")

  # Single-leg array remains a JSON array on the wire
  ignav_search_fares(
    legs = list(
      list(origin = "SFO", destination = "JFK", departure_date = "2027-02-18")
    ),
    client = client
  )
  expect_match(read_req_body_text(captured), '"legs":\\[\\{')

  # Shorthand mode works too
  ignav_search_fares(
    origin = "SFO",
    destination = "JFK",
    departure_date = "2027-02-18",
    client = client
  )
  sent_short <- read_req_body_json(captured)
  expect_equal(sent_short$origin, "SFO")
  expect_null(sent_short$legs)

  # Validation errors
  expect_error(
    ignav_search_fares(
      legs = list(list(origin = "SFO", destination = "JFK", departure_date = "2027-02-18")),
      origin = "SFO",
      client = client
    ),
    "Do not combine"
  )
  expect_error(ignav_search_fares(cabin_class = "economy", client = client), "Provide either")
  expect_error(ignav_search_fares(legs = list(), client = client), "1 to 4")
  expect_error(ignav_search_fares("unnamed", client = client), "must be named")
})

mock_json_response <- function(body, status_code = 200L, url = "https://ignav.com") {
  json <- as.character(jsonlite::toJSON(body, auto_unbox = TRUE, null = "null"))
  httr2::response(
    status_code = status_code,
    url = url,
    headers = list("Content-Type" = "application/json"),
    body = charToRaw(json)
  )
}

test_that("ignav_cheapest_dates serializes departure_date_range and parses statuses", {
  client <- ignav_client(api_key = "test-key")
  captured <- NULL

  httr2::local_mocked_responses(function(req) {
    captured <<- req
    mock_json_response(
      url = req$url,
      body = list(
        origin = "SFO",
        destination = "JFK",
        dates = list(
          list(
            departure_date = "2027-02-18",
            return_date = "2027-02-25",
            price = list(amount = 315, currency = "USD", status = "unverified"),
            status = "priced"
          ),
          list(
            departure_date = "2027-02-19",
            return_date = "2027-02-26",
            price = NULL,
            status = "no_price"
          )
        ),
        observed_at = "2026-12-20T10:00:00Z"
      )
    )
  })

  res <- ignav_cheapest_dates(
    origin = "SFO",
    destination = "JFK",
    departure_date_range = list(
      start = as.Date("2027-02-18"),
      end = as.Date("2027-02-19")
    ),
    stay_days = 7L,
    max_stops = 1L,
    client = client
  )

  expect_equal(captured$url, "https://ignav.com/api/fares/cheapest-dates")
  sent <- read_req_body_json(captured)
  expect_equal(sent$departure_date_range$start, "2027-02-18")
  expect_equal(sent$departure_date_range$end, "2027-02-19")
  expect_equal(sent$stay_days, 7L)

  expect_length(res$dates, 2L)
  expect_equal(res$dates[[1]]$status, "priced")
  expect_equal(res$dates[[1]]$price$amount, 315)
  expect_equal(res$dates[[2]]$status, "no_price")
  expect_null(res$dates[[2]]$price)

  expect_error(
    ignav_cheapest_dates("SFO", "JFK", list(start = "2027-02-18"), client = client),
    "departure_date_range"
  )
})

test_that("ignav_booking_links supports ignav_id and manual modes", {
  client <- ignav_client(api_key = "test-key")
  captured <- NULL

  httr2::local_mocked_responses(function(req) {
    captured <<- req
    httr2::response_json(
      status_code = 200L,
      body = list(
        itinerary = list(
          price = list(amount = 249, currency = "USD", status = "verified"),
          outbound = list(carrier = "UA", duration_minutes = 335L, segments = list()),
          inbound = NULL,
          cabin_class = "economy",
          has_mixed_carriers = FALSE
        ),
        booking_options = list(
          list(
            legs = list("outbound"),
            links = list(
              list(
                provider_name = "United Airlines",
                provider_type = "airline",
                specificity = "exact_flight",
                fare_name = "Economy",
                price = list(amount = 249, currency = "USD", status = "verified"),
                url = "https://www.united.com/en/us/fsr/choose-flights"
              )
            )
          )
        )
      )
    )
  })

  res <- ignav_booking_links(
    ignav_id = "itinerary-id-001",
    allow_third_party = FALSE,
    client = client
  )

  expect_equal(captured$url, "https://ignav.com/api/fares/booking-links")
  sent <- read_req_body_json(captured)
  expect_equal(sent$ignav_id, "itinerary-id-001")
  expect_identical(sent$allow_third_party, FALSE)
  expect_equal(res$booking_options[[1]]$links[[1]]$provider_type, "airline")
  expect_equal(res$booking_options[[1]]$links[[1]]$specificity, "exact_flight")

  # Manual lookup mode
  ignav_booking_links(
    origin = "SFO",
    destination = "JFK",
    departure_date = as.Date("2027-02-18"),
    outbound_carrier_code = "UA",
    outbound_flight_number = 101L,
    adults = 1L,
    market = "US",
    client = client
  )
  sent_manual <- read_req_body_json(captured)
  expect_equal(sent_manual$outbound_flight_number, "101")
  expect_equal(sent_manual$departure_date, "2027-02-18")

  # Validation errors
  expect_error(
    ignav_booking_links(ignav_id = "id-1", origin = "SFO", client = client),
    "Do not combine"
  )
  expect_error(
    ignav_booking_links(origin = "SFO", client = client),
    "required manual"
  )
})
