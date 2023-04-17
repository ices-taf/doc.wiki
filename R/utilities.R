library(icesTAF)
#library(icesTAFWeb)

formatCode <- function(x, language = "r") {
  c(
    sprintf("\`\`\`%s", language),
    x,
    "\`\`\`"
  )
}

printDir <- function(path = ".") {
  # make a data.tree and print it
  res <- capture.output(dir.tree(path))
  cat(formatCode(res), sep = "\n")
}

taflink <- function(x) {
  cranlink("icesTAF", x)
}

cranlink <- function(package, FUNC) {
  sprintf(
    "[`%2$s`](https://rdrr.io/cran/%1$s/man/%2$s.html)",
    package,
    FUNC
  )
}
