## plugin helper functions
move_cols <- function(x, y)
  x[ c(y, names(x)[-sapply(y, function(z) grep(paste0('\\b', z, '\\b'), 
                                               names(x)))]) ]

emptylist <- function(x, err = NULL) {
  list(
    time = NULL, found = NULL, data = tibble(), opts = x, errors = err
  )
}

stand_latlon <- function(x){
  lngs <- c('decimalLongitude', 'decimallongitude', 'Longitude', 'lng', 
            'longitude',
            'decimal_longitude', 'geopoint.lon')
  lats <- c('decimalLatitude', 'decimallatitude', 'Latitude', 'lat', 
            'latitude',
            'decimal_latitude', 'geopoint.lat')
  names(x)[ names(x) %in% lngs ] <- 'longitude'
  names(x)[ names(x) %in% lats ] <- 'latitude'
  x
}

add_latlong_if_missing <- function(x) {
  if (is.null(unclass(x)$longitude)) x$longitude <- NA
  if (is.null(unclass(x)$latitude)) x$latitude <- NA
  return(x)
}

stand_dates <- function(dat, from){
  datevars <- list(gbif = 'eventDate', obis = 'eventDate',
    inat = 'observed_on', ebird = 'obsDt', 
    vertnet = 'eventdate',
    idigbio = 'datecollected', ala = 'eventDate')
  var <- datevars[[from]]
  if ( is_null(dat[[var]]) ) {
    dat
  } else {
    dat[[var]] <- switch(
      from,
      gbif = as_date(ymd_hms(dat[[var]], truncated = 3, quiet = TRUE)),
      inat = as_date(ymd_hms(dat[[var]], truncated = 3, quiet = TRUE)),
      ebird = as_date(ymd_hm(dat[[var]], truncated = 3, quiet = TRUE)),
      vertnet = as_date(ymd(dat[[var]], truncated = 3, quiet = TRUE)),
      idigbio = as_date(ymd_hms(dat[[var]], truncated = 3, quiet = TRUE)),
      obis = date_obis(dat[[var]]),
      ala = as_date(date_ala(dat[[var]]))
    )
    dat
  }
}

date_obis <- function(x) {
  # A month or a range does not identify a day. A repeated date does.
  day <- "([0-9]{8}|[0-9]{4}-[0-9]{1,2}-[0-9]{1,2}|[0-9]{4}/[0-9]{1,2}/[0-9]{1,2})"
  x <- sub(paste0("^", day, "/\\1$"), "\\1", x)
  clock <- "[T ][0-9]{2}(:?[0-9]{2}(:?[0-9]{2}([.,][0-9]+)?)?)?"
  zone <- "(Z|[+-][0-9]{2}(:?[0-9]{2})?)?"
  full <- grepl(paste0("^", day, "(", clock, zone, ")?$"), x)
  x[!full] <- NA_character_

  # Explicit orders avoid guessing formats from a sample of the page.
  orders <- c("YmdHMOSz", "YmdHMz", "YmdHz", "YmdHMOS", "YmdHM", "YmdH", "Ymd")
  as_date(lubridate::parse_date_time2(x, orders = orders))
}

date_ala <- function(x) {
  x <- as.POSIXct(x/1000, origin = "1970-01-01", tz = "UTC")
  sub("\\sUTC$", "", x)
}


is_null <- function(...) {
  xx <- tryCatch(..., error = function(e) e)
  inherits(xx, "error") || is.null(xx)
}

limit_alias <- function(x, sources, geometry=NULL){
  if (length(x) != 0) {
    lim_name <- switch(sources,
                       inat = "maxresults", ebird = "max")
    if ("limit" %in% names(x)) {
      names(x)[ which(names(x) == "limit") ] <- lim_name
      x
    } else {
      x
    }
  } else {
    x
  }
}

add_latlong <- function(x, nms) {
  for (i in seq_along(nms)) {
    if (!nms[[i]] %in% names(x)) {
      x[[nms[[i]]]] <- NA
    }
  }
  return(x)
}
