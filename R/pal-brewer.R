#' Colour Brewer palette (discrete)
#'
#' @param type One of "seq" (sequential), "div" (diverging) or "qual"
#'   (qualitative)
#' @param palette If a string, will use that named palette. If a number, will
#'   index into the list of palettes of appropriate `type`
#' @param direction Sets the order of colours in the scale. If 1, the default,
#'   colours are as output by [RColorBrewer::brewer.pal()]. If -1, the
#'   order of colours is reversed.
#' @references <https://colorbrewer2.org>
#' @export
#' @examples
#' show_col(pal_brewer()(10))
#' show_col(pal_brewer("div")(5))
#' show_col(pal_brewer(palette = "Greens")(5))
#'
#' # Can use with gradient_n to create a continuous gradient
#' cols <- pal_brewer("div")(5)
#' show_col(pal_gradient_n(cols)(seq(0, 1, length.out = 30)))
pal_brewer <- function(type = "seq", palette = 1, direction = 1) {
  pal <- pal_name(palette, type)
  force(direction)
  fun <- function(n) {
    # If <3 colors are requested, brewer.pal will return a 3-color palette and
    # give a warning. This warning isn't useful, so suppress it.
    # If the palette has k colors and >k colors are requested, brewer.pal will
    # return a k-color palette and give a warning. This warning is useful, so
    # don't suppress it.
    if (n < 3) {
      pal <- suppressWarnings(RColorBrewer::brewer.pal(n, pal))
    } else {
      pal <- RColorBrewer::brewer.pal(n, pal)
    }
    # In both cases ensure we have n items
    pal <- pal[seq_len(n)]

    if (direction == -1) {
      pal <- rev(pal)
    }

    pal
  }
  nlevels <- RColorBrewer::brewer.pal.info[pal, "maxcolors"]
  new_discrete_palette(fun, "colour", nlevels)
}

#' @export
#' @rdname pal_brewer
brewer_pal <- pal_brewer

#' Colour Brewer palettes for binned and continuous scales
#'
#' `pal_fermenter()` picks one Brewer colour for each bin. The number of input
#' positions determines how many colours to pick. `pal_distiller()` builds a
#' continuous gradient from seven colours of the selected Brewer palette.
#'
#' @inheritParams pal_brewer
#' @param direction Use `-1` to reverse the Brewer order (the default) or
#'   `1` to keep it.
#' @param values Optional positions between 0 and 1 for the seven Brewer
#'   colours. The colours are evenly spaced by default.
#' @param space Colour space used for interpolation. Only `"Lab"` is supported.
#' @return A function mapping numeric positions to colours.
#' @seealso [pal_brewer()] for discrete palettes.
#' @export
#' @examples
#' show_col(pal_fermenter(palette = "Blues")(seq(0, 1, length.out = 5)))
#' show_col(pal_distiller("div", "RdBu")(seq(0, 1, length.out = 20)))
pal_fermenter <- function(type = "seq", palette = 1, direction = -1) {
  palette <- brewer_gradient_palette(type, palette, direction, "binned")
  new_continuous_palette(function(x) palette(length(x)), "colour", na_safe = TRUE)
}

#' @rdname pal_fermenter
#' @export
pal_distiller <- function(
  type = "seq",
  palette = 1,
  direction = -1,
  values = NULL,
  space = "Lab"
) {
  palette <- brewer_gradient_palette(type, palette, direction, "continuous")
  pal_gradient_n(palette(7), values = values, space = space)
}

brewer_gradient_palette <- function(type, palette, direction, scale) {
  type <- arg_match0(type, c("seq", "div", "qual"))
  if (type == "qual") {
    cli::cli_warn(c(
      "Using a qualitative Brewer palette on a {scale} scale.",
      "i" = "Choose {.code type = \"seq\"} or {.code type = \"div\"} for ordered colours."
    ))
  }
  pal_brewer(type, palette, direction)
}

pal_name <- function(palette, type) {
  if (is.character(palette)) {
    if (!palette %in% unlist(brewer)) {
      cli::cli_warn("Unknown palette: {.val {palette}}")
      palette <- "Greens"
    }
    return(palette)
  }

  type <- match.arg(type, c("div", "qual", "seq"))
  brewer[[type]][palette]
}

brewer <- list(
  div = c(
    "BrBG",
    "PiYG",
    "PRGn",
    "PuOr",
    "RdBu",
    "RdGy",
    "RdYlBu",
    "RdYlGn",
    "Spectral"
  ),
  qual = c(
    "Accent",
    "Dark2",
    "Paired",
    "Pastel1",
    "Pastel2",
    "Set1",
    "Set2",
    "Set3"
  ),
  seq = c(
    "Blues",
    "BuGn",
    "BuPu",
    "GnBu",
    "Greens",
    "Greys",
    "Oranges",
    "OrRd",
    "PuBu",
    "PuBuGn",
    "PuRd",
    "Purples",
    "RdPu",
    "Reds",
    "YlGn",
    "YlGnBu",
    "YlOrBr",
    "YlOrRd"
  )
)
