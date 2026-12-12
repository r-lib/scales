test_that("pal_fermenter maps bins to reversed Brewer colours by default", {
  pal <- pal_fermenter(palette = "Blues")
  expect_true(is_continuous_pal(pal))
  expect_equal(
    pal(c(0.2, 0.4, 0.9)),
    rev(RColorBrewer::brewer.pal(3, "Blues"))
  )
  expect_equal(pal(numeric()), character())
  expect_equal(
    pal_fermenter("div", "RdBu", direction = 1)(rep(0.1, 5)),
    RColorBrewer::brewer.pal(5, "RdBu")
  )
})

test_that("pal_distiller places the seven Brewer colours at gradient knots", {
  knots <- seq(0, 1, length.out = 7)
  colours <- RColorBrewer::brewer.pal(7, "RdBu")
  expect_equal(pal_distiller("div", "RdBu", direction = 1)(knots), colours)
  expect_equal(
    pal_distiller("div", "RdBu", values = knots^2)(knots^2),
    rev(colours)
  )
})

test_that("Brewer gradients warn when asked for a qualitative palette", {
  expect_warning(pal_fermenter("qual", "Set1"), "qualitative Brewer")
  expect_warning(pal_distiller("qual", "Set1"), "qualitative Brewer")
})
