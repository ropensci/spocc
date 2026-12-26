test_that("OBIS pages from the requested cursor and reports the total once", {
  cursors <- sizes <- NULL
  local_mocked_bindings(obis_search = function(scientificName, size, after,
                                                fields, ...) {
    cursors <<- c(cursors, after)
    sizes <<- c(sizes, size)
    expect_true("id" %in% fields)
    ids <- as.integer(after) + seq_len(size)
    records <- data.frame(id = as.character(ids), scientificName = scientificName)
    if (after == "10003") records$depth <- 25
    list(total = 20000, results = records)
  })

  result <- occ("Phaxas adriaticus", from = "obis", limit = 10002,
    obisopts = list(after = "3", fields = c("scientificName", "depth")))$obis
  expect_equal(sizes, c(10000, 2))
  expect_equal(cursors, c("3", "10003"))
  expect_equal(result$meta$found, 20000)
  expect_equal(result$meta$returned, 10002)
  expect_false("id" %in% names(result$data[[1]]))
  expect_equal(result$data[[1]]$depth[c(1, 10001)], c(NA, 25))
})

test_that("an empty OBIS page keeps the count without creating records", {
  local_mocked_bindings(obis_search = function(...) list(total = 42, results = list()))
  result <- occ("Phaxas adriaticus", from = "obis", limit = 0)$obis
  expect_equal(result$meta$found, 42)
  expect_equal(result$meta$returned, 0)
  expect_s3_class(result$data[[1]], "data.frame")
})

test_that("OBIS stops at a short page and keeps requested IDs", {
  n <- 0L
  local_mocked_bindings(obis_search = function(size, ...) {
    n <<- n + 1L
    list(total = 3L, results = data.frame(id = c("a", "b", "c")))
  })
  x <- obis_pages(list(size = 30000, fields = "id"))
  expect_equal(n, 1L)
  expect_identical(x$results$id, c("a", "b", "c"))
  expect_equal(x$total, 3L)
})

test_that("OBIS reports a stalled cursor instead of repeating a page", {
  local_mocked_bindings(obis_search = function(size, ...) {
    list(total = 30000, results = data.frame(id = as.character(seq_len(size))))
  })
  expect_error(obis_pages(list(size = 30000)), "new occurrence ID")
})

test_that("a NULL limit leaves the page size to obis_search", {
  local_mocked_bindings(obis_search = function(scientificName, size = 500, ...) {
    expect_equal(size, 500)
    list(total = 1L, results = data.frame(scientificName = scientificName))
  })
  result <- occ("Phaxas adriaticus", from = "obis", limit = NULL)$obis
  expect_equal(result$meta$returned, 1)
})
