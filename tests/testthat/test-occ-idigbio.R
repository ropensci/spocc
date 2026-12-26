test_that("a failed iDigBio request keeps the other sources", {
  local_mocked_bindings(
    occ_data = function(...) list(meta = list(count = 1),
      data = data.frame(name = "Crocuta crocuta", key = "1")),
    idig_search_records = function(...) {
      stop(errorCondition("service unavailable", class = "http_503"))
    }
  )
  x <- occ("Crocuta crocuta", from = c("gbif", "idigbio"),
           limit = 1, throw_warnings = FALSE)
  expect_equal(x$gbif$meta$returned, 1)
  expect_equal(x$idigbio$meta$returned, 0)
  expect_equal(unname(x$idigbio$meta$errors), "service unavailable")
})

test_that("iDigBio passes HTTP options to the active client and keeps keys", {
  options_seen <- NULL
  local_mocked_bindings(
    idig_search_records = function(rq, limit, fields, ...) {
      options_seen <<- list(...)
      out <- data.frame(uuid = c("6446439308", "6446432307"),
                        scientificname = rq$scientificname)
      attr(out, "itemCount") <- 503L
      out
    },
    idig_view_records = function(uuid, ...) {
      list(uuid = uuid, data = list("dwc:scientificName" = "Crocuta crocuta"))
    }
  )
  x <- occ("Crocuta crocuta", from = "idigbio", limit = 2,
           callopts = list(timeout = 10))
  opt <- if (utils::packageVersion("ridigbio") >= "0.5.0") "curlopts" else "config"
  expect_identical(names(options_seen), opt)
  expect_equal(options_seen[[opt]]$timeout, 10)
  expect_equal(x$idigbio$meta$found, 503L)
  expect_equal(x$idigbio$meta$returned, 2L)
  records <- as.idigbio(x)
  expect_named(records, c("6446439308", "6446432307"))
  expect_s3_class(records[[1]], "idigbiokey")
  expect_identical(records[[2]]$uuid, "6446432307")
  expect_identical(records[[1]]$data[["dwc:scientificName"]], "Crocuta crocuta")
})

test_that("an empty iDigBio response keeps the count", {
  local_mocked_bindings(idig_search_records = function(...) {
    structure(data.frame(), itemCount = 2L)
  })
  result <- occ("Crocuta crocuta", from = "idigbio", start = 2)$idigbio
  expect_equal(result$meta$found, 2L)
  expect_equal(result$meta$returned, 0L)
})
