test_that("ignav_client constructs and prints without leaking api_key", {
  client <- ignav_client(
    api_key = "ignav_secret_12345",
    base_url = "https://ignav.com///",
    timeout = 15
  )

  expect_s3_class(client, "ignav_client")
  expect_equal(client$api_key, "ignav_secret_12345")
  expect_equal(client$base_url, "https://ignav.com")
  expect_equal(client$timeout, 15)

  printed <- paste(capture.output(res <- print(client)), collapse = "\n")
  expect_identical(res, client)
  expect_match(printed, "<ignav_client>")
  expect_match(printed, "https://ignav.com")
  expect_match(printed, "<set>")
  expect_false(grepl("ignav_secret_12345", printed, fixed = TRUE))
})

test_that("ignav_client reads IGNAV_API_KEY and validates arguments", {
  old <- Sys.getenv("IGNAV_API_KEY", unset = NA_character_)
  on.exit({
    if (is.na(old)) {
      Sys.unsetenv("IGNAV_API_KEY")
    } else {
      Sys.setenv(IGNAV_API_KEY = old)
    }
  }, add = TRUE)

  Sys.unsetenv("IGNAV_API_KEY")
  empty_client <- ignav_client()
  expect_equal(empty_client$api_key, "")
  printed <- paste(capture.output(print(empty_client)), collapse = "\n")
  expect_match(printed, "<not set>")

  expect_error(
    ignav_airports("SFO", client = empty_client),
    "IGNAV_API_KEY"
  )

  Sys.setenv(IGNAV_API_KEY = "env_key_abc")
  env_client <- ignav_client()
  expect_equal(env_client$api_key, "env_key_abc")

  expect_error(ignav_client(api_key = 123), "api_key")
  expect_error(ignav_client(base_url = ""), "base_url")
  expect_error(ignav_client(timeout = 0), "timeout")
  expect_error(ignav_client(timeout = Inf), "timeout")
  expect_error(ignav_airports("SFO", client = list()), "ignav_client")
})

test_that("API errors parse Ignav ErrorResponseModel envelope", {
  client <- ignav_client(api_key = "test-key")

  httr2::local_mocked_responses(function(req) {
    httr2::response_json(
      status_code = 400L,
      url = req$url,
      body = list(
        error = list(
          type = "invalid_request",
          code = "invalid_airport_code",
          message = "origin must be a supported 3-letter airport or metro IATA code.",
          field = "origin"
        )
      )
    )
  })

  err <- expect_error(
    ignav_search_one_way("INVALID", "JFK", "2027-02-18", client = client)
  )
  msg <- conditionMessage(err)
  expect_match(msg, "invalid_airport_code", fixed = TRUE)
  expect_match(msg, "invalid_request", fixed = TRUE)
  expect_match(msg, "Field: origin", fixed = TRUE)
  expect_match(msg, "3-letter airport", fixed = TRUE)
})

test_that("API errors handle non-JSON responses gracefully", {
  client <- ignav_client(api_key = "test-key")

  httr2::local_mocked_responses(function(req) {
    httr2::response(
      status_code = 503L,
      url = req$url,
      headers = list("Content-Type" = "text/plain"),
      body = charToRaw("Service Unavailable")
    )
  })

  expect_error(
    ignav_airports("SFO", client = client),
    regexp = "503"
  )
})
