skip_on_cran()

test_that("as.idigbio uses the record keys returned by the active client", {
  if (utils::packageVersion("ridigbio") >= "0.5.0") {
    old <- options(ridigbio.attribution = FALSE)
    on.exit(options(old), add = TRUE)
    vcr::use_cassette("as_idigbio_gbif", {
      out <- occ("Crocuta crocuta", from = "idigbio", limit = 1)
      tt <- as.idigbio(out)
    }, record = "none")
    expect_equal(out$idigbio$meta$found, 503)
    expect_named(tt, "6446439308")
  } else {
    vcr::use_cassette("as_idigbio_prep", {
      spnames <- c("Accipiter striatus", "Setophaga caerulescens",
                   "Spinus tristis")
      out <- occ(query = spnames, from = "idigbio", limit = 2)
    }, preserve_exact_body_bytes = TRUE, match_requests_on = c("method", "uri"))

    vcr::use_cassette("as_idigbio", {
      tt <- as.idigbio(out)
    }, preserve_exact_body_bytes = TRUE)
    expect_length(tt, 6)
    expect_match(names(tt),
      "[0-9A-Za-z]+-[0-9A-Za-z]+-[0-9A-Za-z]+-[0-9A-Za-z]+-[0-9A-Za-z]+")
  }

  expect_is(tt, "list")
  expect_is(tt[[1]], "idigbiokey")
  expect_is(unclass(tt[[1]]), "list")
  expect_is(tt[[1]]$data, "list")
  expect_is(tt[[1]]$data$`dwc:scientificName`, "character")
})
