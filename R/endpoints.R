ignav_health <- function(base_url = "https://ignav.com", timeout = 30) {
  client <- ignav_client(api_key = "", base_url = base_url, timeout = timeout)
  ignav_perform(client, method = "GET", path = "/api/health", auth = FALSE)
}

ignav_airports <- function(q, limit = NULL, client = ignav_client()) {
  q <- ignav_check_string(q, "q")
  query <- list(q = q)
  if (!is.null(limit)) {
    if (!is.numeric(limit) || length(limit) != 1L || is.na(limit) ||
        !is.finite(limit) || limit < 1 || limit > 20 ||
        limit != as.integer(limit)) {
      stop("`limit` must be a whole number between 1 and 20.", call. = FALSE)
    }
    query$limit <- as.integer(limit)
  }
  ignav_perform(client, method = "GET", path = "/api/airports", query = query)
}

ignav_search_one_way <- function(
  origin,
  destination,
  departure_date,
  ...,
  client = ignav_client()
) {
  origin <- ignav_check_string(origin, "origin")
  destination <- ignav_check_string(destination, "destination")
  departure_date <- ignav_format_date(departure_date, "departure_date")
  dots <- ignav_collect_dots(...)

  body <- ignav_normalize_body(c(
    list(
      origin = origin,
      destination = destination,
      departure_date = departure_date
    ),
    dots
  ))

  ignav_perform(client, method = "POST", path = "/api/fares/one-way", body = body)
}

ignav_search_round_trip <- function(
  origin,
  destination,
  departure_date,
  return_date,
  ...,
  client = ignav_client()
) {
  origin <- ignav_check_string(origin, "origin")
  destination <- ignav_check_string(destination, "destination")
  departure_date <- ignav_format_date(departure_date, "departure_date")
  return_date <- ignav_format_date(return_date, "return_date")
  dots <- ignav_collect_dots(...)

  body <- ignav_normalize_body(c(
    list(
      origin = origin,
      destination = destination,
      departure_date = departure_date,
      return_date = return_date
    ),
    dots
  ))

  ignav_perform(
    client,
    method = "POST",
    path = "/api/fares/round-trip",
    body = body
  )
}

ignav_search_fares <- function(..., client = ignav_client()) {
  dots <- ignav_collect_dots(...)
  has_legs <- !is.null(dots[["legs"]])
  shorthand_fields <- c("origin", "destination", "departure_date", "return_date")
  has_shorthand <- any(shorthand_fields %in% names(dots))

  if (has_legs && has_shorthand) {
    stop(
      "Do not combine `legs` with top-level route fields ",
      "(`origin`, `destination`, `departure_date`, `return_date`).",
      call. = FALSE
    )
  }
  if (!has_legs) {
    required <- c("origin", "destination", "departure_date")
    if (!all(required %in% names(dots))) {
      stop(
        "Provide either `legs` (1 to 4 legs) or `origin`, `destination`, ",
        "and `departure_date`.",
        call. = FALSE
      )
    }
    dots[["origin"]] <- ignav_check_string(dots[["origin"]], "origin")
    dots[["destination"]] <- ignav_check_string(
      dots[["destination"]],
      "destination"
    )
  } else {
    legs <- dots[["legs"]]
    if (!is.list(legs) || length(legs) < 1L || length(legs) > 4L) {
      stop("`legs` must be a list of 1 to 4 leg objects.", call. = FALSE)
    }
  }

  body <- ignav_normalize_body(dots)
  ignav_perform(client, method = "POST", path = "/api/fares/search", body = body)
}

ignav_cheapest_dates <- function(
  origin,
  destination,
  departure_date_range,
  ...,
  client = ignav_client()
) {
  origin <- ignav_check_string(origin, "origin")
  destination <- ignav_check_string(destination, "destination")
  if (!is.list(departure_date_range) ||
      is.null(departure_date_range[["start"]]) ||
      is.null(departure_date_range[["end"]])) {
    stop(
      "`departure_date_range` must be a list with `start` and `end` dates.",
      call. = FALSE
    )
  }
  date_range <- list(
    start = ignav_format_date(
      departure_date_range[["start"]],
      "departure_date_range$start"
    ),
    end = ignav_format_date(
      departure_date_range[["end"]],
      "departure_date_range$end"
    )
  )
  dots <- ignav_collect_dots(...)

  body <- ignav_normalize_body(c(
    list(
      origin = origin,
      destination = destination,
      departure_date_range = date_range
    ),
    dots
  ))

  ignav_perform(
    client,
    method = "POST",
    path = "/api/fares/cheapest-dates",
    body = body
  )
}

ignav_booking_links <- function(
  ignav_id = NULL,
  ...,
  client = ignav_client()
) {
  dots <- ignav_collect_dots(...)
  manual_only_fields <- c(
    "origin", "destination", "departure_date",
    "outbound_carrier_code", "outbound_flight_number",
    "return_date", "inbound_carrier_code", "inbound_flight_number",
    "adults", "children", "infants_in_seat", "infants_on_lap", "market"
  )

  if (!is.null(ignav_id)) {
    ignav_id <- ignav_check_string(ignav_id, "ignav_id")
    conflicts <- intersect(names(dots), manual_only_fields)
    if (length(conflicts) > 0L) {
      stop(
        sprintf(
          "Do not combine `ignav_id` with manual lookup field(s): %s.",
          paste(conflicts, collapse = ", ")
        ),
        call. = FALSE
      )
    }
    body <- ignav_normalize_body(c(list(ignav_id = ignav_id), dots))
  } else {
    required <- c(
      "origin", "destination", "departure_date",
      "outbound_carrier_code", "outbound_flight_number"
    )
    missing_fields <- setdiff(required, names(dots))
    if (length(missing_fields) > 0L) {
      stop(
        sprintf(
          "Provide `ignav_id`, or supply required manual field(s): %s.",
          paste(missing_fields, collapse = ", ")
        ),
        call. = FALSE
      )
    }
    body <- ignav_normalize_body(dots)
  }

  ignav_perform(
    client,
    method = "POST",
    path = "/api/fares/booking-links",
    body = body
  )
}
