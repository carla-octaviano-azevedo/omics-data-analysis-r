# Independent illustrative input-validation example; uses base R only.
source("table_validation.R")
example <- data.frame(record_id = c("demo_1", "demo_2", "demo_3"),
                      value_raw = c("1,200.5", "850", "unavailable"))
column <- find_column(names(example), "value_")
example$value_clean <- vapply(example[[column]], parse_number, numeric(1),
                              USE.NAMES = FALSE, grouping_mark = ",")
stopifnot(identical(example$value_clean, c(1200.5, 850, NA_real_)))
print(example)
