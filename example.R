# Entirely fictional values; no research measurements or statistical results.
source("table_validation.R")
example <- data.frame(record_id = c("demo_1", "demo_2", "demo_3"),
                      value_raw = c("1,200.5", "850", "unavailable"))
column <- find_column(names(example), "value_")
example$value_clean <- vapply(example[[column]], parse_number, numeric(1),
                              USE.NAMES = FALSE, grouping_mark = ",")
stopifnot(identical(example$value_clean, c(1200.5, 850, NA_real_)))

png_type <- if (capabilities("aqua")) "quartz" else "cairo"
set.seed(71)
groups <- rep(c("A", "B"), each = 10)
matrix_demo <- matrix(rnorm(20 * 8), nrow = 20)
matrix_demo[groups == "B", 1:3] <- matrix_demo[groups == "B", 1:3] + 2
colnames(matrix_demo) <- paste0("feature_", seq_len(ncol(matrix_demo)))
stopifnot(find_column(colnames(matrix_demo), "feature_1") == "feature_1")
pca <- prcomp(matrix_demo, center = TRUE, scale. = TRUE)
variance <- 100 * pca$sdev^2 / sum(pca$sdev^2)
palette <- c(A = "#287C8E", B = "#D78435")
png("synthetic_pca.png", width = 1260, height = 900, res = 180, type = png_type)
par(mar = c(4.4, 4.4, 4.3, 1.1), bty = "l", las = 1)
plot(pca$x[, 1], pca$x[, 2], pch = 19, cex = 1.4, col = palette[groups],
     xlab = sprintf("PC1 (%.1f%%)", variance[1]),
     ylab = sprintf("PC2 (%.1f%%)", variance[2]),
     main = "Synthetic PCA")
mtext("FICTIONAL DATA | illustrative group labels", side = 3, line = .55, col = "#596773", cex = .85)
legend("top", legend = c("Group A", "Group B"), col = palette, pch = 19, bty = "n")
dev.off()

# Invented display coordinates only; the p-values are not calculated from tests.
effect <- rnorm(130, sd = 1.3)
illustrative_p <- 10^(-pmax(.05, abs(effect) * 1.05 + rnorm(130, .35, .5)))
png("synthetic_volcano.png", width = 1260, height = 900, res = 180, type = png_type)
par(mar = c(4.4, 4.4, 4.3, 1.1), bty = "l", las = 1)
plot(effect, -log10(illustrative_p), pch = 19, col = "#287C8E99",
     xlab = "Fictional effect (log2 scale)", ylab = "-log10(fictional p-value)",
     main = "Synthetic volcano illustration")
mtext("FICTIONAL COORDINATES | not statistical test results", side = 3, line = .55, col = "#596773", cex = .85)
dev.off()
print("Synthetic examples passed")
