# Generic structural adaptation of a local R workflow, with AI assistance.
# No original inputs, labels, research settings, or outputs are included.

parse_number <- function(value, grouping_mark = NULL) {
  text <- trimws(as.character(value))
  if (length(text) != 1L || is.na(text) || !nzchar(text)) {
    return(NA_real_)
  }
  if (!is.null(grouping_mark) && nzchar(grouping_mark)) {
    text <- gsub(grouping_mark, "", text, fixed = TRUE)
  }
  suppressWarnings(as.numeric(text))
}

find_column <- function(headers, prefix) {
  matches <- headers[startsWith(headers, prefix)]
  if (length(matches) != 1L) {
    stop("Expected exactly one matching column")
  }
  matches[[1L]]
}
