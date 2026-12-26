test_that("OBIS dates do not invent days for imprecise dates and ranges", {
  dates <- c("2001-06", "1902/1912", "2011-05/2011-06",
             "2005-04-13/2005-04-13", "2020-02-29", "2014-02-29", NA)
  expected <- as.Date(c(NA, NA, NA, "2005-04-13", "2020-02-29", NA, NA))
  data <- data.frame(eventDate = dates, stringsAsFactors = FALSE)
  expect_equal(stand_dates(data, "obis")$eventDate, expected)
})

test_that("OBIS timestamps do not depend on the surrounding records", {
  stamps <- c("1960-05-05T12:00:00Z", "1998-06-02T17:30:00+02:00",
              "2012-07-07T00:00:00.000", "2013-05-21T00:01:00")
  expected <- as.Date(c("1960-05-05", "1998-06-02", "2012-07-07", "2013-05-21"))
  dates <- c(rep("2011-05/2011-06", 1000), stamps, rep("2017-09-26", 1000))
  data <- data.frame(eventDate = dates, stringsAsFactors = FALSE)
  out <- stand_dates(data, "obis")
  expect_equal(out$eventDate[1001:1004], expected)
  expect_true(all(is.na(out$eventDate[1:1000])))
  expect_equal(stand_dates(data[1001:1004, , drop = FALSE], "obis")$eventDate,
               expected)
})

test_that("OBIS keeps compact dates, single digit days and UTC offsets", {
  dates <- c("20020202", "2002-1-2", "2002/02/02", "2002-02-02T23:48:39-07:00",
             "2020-02-29T00:15:00+08:00", "2002-02-02T25:00:00")
  expected <- as.Date(c("2002-02-02", "2002-01-02", "2002-02-02",
                        "2002-02-03", "2020-02-28", NA))
  expect_equal(date_obis(dates), expected)
  expect_identical(date_obis(character()), as.Date(character()))
})

test_that("an OBIS time can omit seconds without losing its UTC offset", {
  dates <- c("2020-02-29T00:15+05:30", "2002-02-02T23:48-07",
             "20020202T234839-0700", "2020-02-29T00:15:00.123Z",
             "2020-02-29T15:61", "2020-02-29Tbad")
  expected <- as.Date(c("2020-02-28", "2002-02-03", "2002-02-03",
                        "2020-02-29", NA, NA))
  expect_equal(date_obis(dates), expected)
})
