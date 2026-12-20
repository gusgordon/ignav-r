ignav_client <- function(
  api_key = Sys.getenv("IGNAV_API_KEY"),
  base_url = "https://ignav.com",
  timeout = 30
) {
  api_key <- ignav_check_string(api_key, "api_key", allow_empty = TRUE)
  base_url <- sub("/+$", "", ignav_check_string(base_url, "base_url"))
  if (!is.numeric(timeout) || length(timeout) != 1L || is.na(timeout) ||
      !is.finite(timeout) || timeout <= 0) {
    stop("`timeout` must be a single positive finite number.", call. = FALSE)
  }

  structure(
    list(
      api_key = api_key,
      base_url = base_url,
      timeout = as.numeric(timeout)
    ),
    class = "ignav_client"
  )
}

print.ignav_client <- function(x, ...) {
  key_status <- if (nzchar(x$api_key)) "<set>" else "<not set>"
  cat("<ignav_client>\n")
  cat("  Base URL: ", x$base_url, "\n", sep = "")
  cat("  API key:  ", key_status, "\n", sep = "")
  cat("  Timeout:  ", x$timeout, "s\n", sep = "")
  invisible(x)
}

ignav_check_client <- function(client) {
  if (!inherits(client, "ignav_client")) {
    stop(
      "`client` must be an 'ignav_client' object created with ignav_client().",
      call. = FALSE
    )
  }
  client
}

ignav_check_string <- function(x, name, allow_empty = FALSE) {
  if (!is.character(x) || length(x) != 1L || is.na(x)) {
    stop(sprintf("`%s` must be a single character string.", name), call. = FALSE)
  }
  if (!allow_empty && !nzchar(x)) {
    stop(
      sprintf("`%s` must be a non-empty character string.", name),
      call. = FALSE
    )
  }
  x
}

ignav_format_date <- function(x, name) {
  if (inherits(x, "Date")) {
    if (length(x) != 1L || is.na(x)) {
      stop(
        sprintf("`%s` must be a single non-missing Date or YYYY-MM-DD string.", name),
        call. = FALSE
      )
    }
    return(format(x, "%Y-%m-%d"))
  }
  ignav_check_string(x, name)
}

ignav_collect_dots <- function(...) {
  dots <- list(...)
  if (length(dots) == 0L) {
    return(list())
  }
  nms <- names(dots)
  if (is.null(nms) || any(!nzchar(nms))) {
    stop("All additional arguments in `...` must be named.", call. = FALSE)
  }
  Filter(Negate(is.null), dots)
}

ignav_normalize_leg <- function(leg, index) {
  if (!is.list(leg) || is.null(names(leg))) {
    stop(sprintf("`legs[[%d]]` must be a named list.", index), call. = FALSE)
  }
  leg <- Filter(Negate(is.null), leg)
  required <- c("origin", "destination", "departure_date")
  missing_fields <- setdiff(required, names(leg))
  if (length(missing_fields) > 0L) {
    stop(
      sprintf(
        "`legs[[%d]]` is missing required field(s): %s.",
        index,
        paste(missing_fields, collapse = ", ")
      ),
      call. = FALSE
    )
  }
  leg[["origin"]] <- ignav_check_string(
    leg[["origin"]],
    sprintf("legs[[%d]]$origin", index)
  )
  leg[["destination"]] <- ignav_check_string(
    leg[["destination"]],
    sprintf("legs[[%d]]$destination", index)
  )
  leg[["departure_date"]] <- ignav_format_date(
    leg[["departure_date"]],
    sprintf("legs[[%d]]$departure_date", index)
  )
  if (is.list(leg[["departure_time_range"]])) {
    leg[["departure_time_range"]] <- Filter(
      Negate(is.null),
      leg[["departure_time_range"]]
    )
  }
  leg
}

ignav_normalize_body <- function(body) {
  body <- Filter(Negate(is.null), body)

  if (!is.null(body[["departure_date"]])) {
    body[["departure_date"]] <- ignav_format_date(
      body[["departure_date"]],
      "departure_date"
    )
  }
  if (!is.null(body[["return_date"]])) {
    body[["return_date"]] <- ignav_format_date(
      body[["return_date"]],
      "return_date"
    )
  }
  if (!is.null(body[["airlines_include"]])) {
    body[["airlines_include"]] <- I(as.character(body[["airlines_include"]]))
  }
  if (!is.null(body[["airlines_exclude"]])) {
    body[["airlines_exclude"]] <- I(as.character(body[["airlines_exclude"]]))
  }
  if (is.list(body[["departure_time_range"]])) {
    body[["departure_time_range"]] <- Filter(
      Negate(is.null),
      body[["departure_time_range"]]
    )
  }
  if (is.list(body[["return_time_range"]])) {
    body[["return_time_range"]] <- Filter(
      Negate(is.null),
      body[["return_time_range"]]
    )
  }
  if (!is.null(body[["legs"]])) {
    legs <- unname(body[["legs"]])
    body[["legs"]] <- lapply(
      seq_along(legs),
      function(i) ignav_normalize_leg(legs[[i]], i)
    )
  }
  if (!is.null(body[["outbound_flight_number"]])) {
    body[["outbound_flight_number"]] <- as.character(
      body[["outbound_flight_number"]]
    )
  }
  if (!is.null(body[["inbound_flight_number"]])) {
    body[["inbound_flight_number"]] <- as.character(
      body[["inbound_flight_number"]]
    )
  }

  body
}

ignav_user_agent <- function() {
  ver <- tryCatch(
    unname(getNamespaceVersion("ignav")),
    error = function(e) "0.1.0"
  )
  sprintf("ignav-r/%s (https://github.com/gusgordon/ignav-r)", ver)
}

ignav_error_body <- function(resp) {
  text <- tryCatch(httr2::resp_body_string(resp), error = function(e) "")
  if (!nzchar(text)) {
    return(NULL)
  }
  parsed <- tryCatch(
    jsonlite::fromJSON(text, simplifyVector = FALSE),
    error = function(e) NULL
  )
  if (!is.list(parsed) || !is.list(parsed[["error"]])) {
    return(NULL)
  }
  err <- parsed[["error"]]
  parts <- character()
  code <- err[["code"]]
  type <- err[["type"]]
  field <- err[["field"]]
  message <- err[["message"]]
  if (is.character(code) && length(code) == 1L && nzchar(code)) {
    parts <- c(parts, sprintf("Code: %s", code))
  }
  if (is.character(type) && length(type) == 1L && nzchar(type)) {
    parts <- c(parts, sprintf("Type: %s", type))
  }
  if (is.character(field) && length(field) == 1L && nzchar(field)) {
    parts <- c(parts, sprintf("Field: %s", field))
  }
  if (is.character(message) && length(message) == 1L && nzchar(message)) {
    parts <- c(parts, message)
  }
  if (length(parts) == 0L) NULL else parts
}

ignav_perform <- function(
  client,
  method,
  path,
  query = NULL,
  body = NULL,
  auth = TRUE
) {
  ignav_check_client(client)
  if (isTRUE(auth) && !nzchar(client$api_key)) {
    stop(
      "Ignav API key is required. Set the IGNAV_API_KEY environment variable ",
      "or pass `api_key` to ignav_client().",
      call. = FALSE
    )
  }

  req <- httr2::request(paste0(client$base_url, path))
  req <- httr2::req_method(req, method)
  req <- httr2::req_user_agent(req, ignav_user_agent())
  req <- httr2::req_headers(req, Accept = "application/json")
  if (isTRUE(auth)) {
    req <- httr2::req_headers(
      req,
      `X-Api-Key` = client$api_key,
      .redact = "X-Api-Key"
    )
  }
  req <- httr2::req_timeout(req, client$timeout)
  if (!is.null(query) && length(query) > 0L) {
    req <- do.call(httr2::req_url_query, c(list(req), query))
  }
  if (!is.null(body)) {
    payload <- as.character(jsonlite::toJSON(body, auto_unbox = TRUE))
    req <- httr2::req_body_raw(req, body = payload, type = "application/json")
  }
  req <- httr2::req_error(req, body = ignav_error_body)

  resp <- httr2::req_perform(req)
  jsonlite::fromJSON(httr2::resp_body_string(resp), simplifyVector = FALSE)
}
