# Reproducible volcano-style visualization using invented display coordinates only.
# Adapted from generic ggplot2 volcano formatting and independently generated data.
# No experimental measurements, statistical tests, actual feature IDs or research results.

library(ggplot2)
library(ggrepel)

set.seed(814)
n <- 480
# This artificial distribution is selected for demonstration, not simulation of biology.
effect <- c(rnorm(360, 0, 0.95), rnorm(60, -2.7, 0.85), rnorm(60, 2.7, 0.85))
display_score <- pmax(0.05, 0.35 + abs(effect) * 1.5 + rgamma(n, 2.2, rate = 1.1))
# These are invented coordinates in p-value notation, not calculated p-values.
demo <- data.frame(
  feature = sprintf("DEMO_%03d", seq_len(n)),
  fictional_effect = effect,
  fictional_p = 10^(-display_score),
  comparison = "Group A versus Group B (synthetic)"
)
stopifnot(nrow(demo) == n, all(is.finite(demo$fictional_effect)),
          all(demo$fictional_p > 0 & demo$fictional_p <= 1),
          !anyDuplicated(demo$feature))

# Illustrative plot boundaries only, not a statistical analysis criterion.
effect_line <- 1.2
p_line <- 0.02
demo$display_score <- -log10(demo$fictional_p)
demo$display_category <- "Within demo boundaries"
demo$display_category[demo$fictional_effect < -effect_line &
                      demo$fictional_p < p_line] <- "Lower in Group A (demo)"
demo$display_category[demo$fictional_effect > effect_line &
                      demo$fictional_p < p_line] <- "Higher in Group A (demo)"
levels_demo <- c("Higher in Group A (demo)", "Lower in Group A (demo)",
                 "Within demo boundaries")
demo$display_category <- factor(demo$display_category, levels = levels_demo)
palette <- c("Higher in Group A (demo)" = "#902D35",
             "Lower in Group A (demo)" = "#2A337C",
             "Within demo boundaries" = "#BFBFC1")

# A few fictional tail points are chosen strictly for the visual demonstration.
lower <- subset(demo, display_category == "Lower in Group A (demo)")
higher <- subset(demo, display_category == "Higher in Group A (demo)")
labels <- rbind(head(lower[order(lower$fictional_effect), ], 4),
                head(higher[order(higher$fictional_effect, decreasing = TRUE), ], 4))
stopifnot(nrow(labels) == 8)

xmax <- ceiling(max(abs(demo$fictional_effect)) + 1.0)
ymax <- ceiling(max(demo$display_score) + 1.8)
counts <- data.frame(
  x = c(-xmax + 1.15, xmax - 1.15),
  y = rep(-log10(p_line) + 0.48, 2),
  label = c(paste0("demo n=", nrow(lower)), paste0("demo n=", nrow(higher))),
  display_category = factor(c("Lower in Group A (demo)",
                              "Higher in Group A (demo)"), levels = levels_demo)
)
write.csv(demo, "synthetic_volcano_data.csv", row.names = FALSE)

p <- ggplot(demo, aes(x = fictional_effect, y = display_score,
                      fill = display_category)) +
  geom_point(shape = 21, color = "#333333", size = 2.5, stroke = 0.35,
             alpha = 0.80) +
  geom_vline(xintercept = c(-effect_line, effect_line),
             linetype = "dashed", color = "#333333", linewidth = 0.55) +
  geom_hline(yintercept = -log10(p_line), linetype = "dashed",
             color = "#333333", linewidth = 0.55) +
  geom_label_repel(
    data = labels, aes(label = feature), fill = "#F0E48A", color = "#161616",
    size = 3.0, min.segment.length = 0, segment.color = "#333333",
    box.padding = 0.45, point.padding = 0.25, max.overlaps = Inf,
    seed = 814, show.legend = FALSE,
    arrow = grid::arrow(length = grid::unit(0.08, "inches"), type = "closed")
  ) +
  geom_text(data = counts, aes(x = x, y = y, label = label, color = display_category),
            inherit.aes = FALSE, size = 4.0, fontface = "bold", show.legend = FALSE) +
  scale_fill_manual(values = palette, drop = FALSE) +
  scale_color_manual(values = palette, drop = FALSE) +
  scale_x_continuous(breaks = seq(-xmax, xmax, by = 2),
                     expand = expansion(mult = 0)) +
  scale_y_continuous(breaks = seq(0, ymax, by = 2), expand = expansion(mult = 0)) +
  coord_cartesian(xlim = c(-xmax, xmax), ylim = c(0, ymax), clip = "on") +
  facet_wrap(~comparison) +
  labs(x = expression(Log[2]~"fictional fold change"),
       y = expression(-Log[10]~"(fictional p-value)"),
       fill = NULL,
       caption = "Invented display coordinates only. Dashed boundaries are illustrative, not significance criteria.") +
  guides(fill = guide_legend(override.aes = list(alpha = 1, size = 3.6))) +
  theme_classic(base_size = 13) +
  theme(
    axis.text = element_text(color = "black"),
    axis.title = element_text(face = "bold"),
    axis.line = element_blank(),
    panel.border = element_rect(color = "#171717", fill = NA, linewidth = 1),
    strip.background = element_rect(fill = "#E7D879", color = "#171717", linewidth = 1),
    strip.text = element_text(size = 15, face = "bold", color = "#171717"),
    legend.background = element_rect(fill = "white", color = "#333333", linewidth = 0.5),
    legend.key = element_rect(fill = "white", color = NA),
    legend.position = "inside",
    legend.position.inside = c(0.5, 0.88),
    legend.text = element_text(size = 10),
    plot.caption = element_text(size = 9, hjust = 0, color = "#444444"),
    plot.margin = margin(10, 12, 10, 12)
  )

# PNG with the native Mac device; base PNG fallback for other systems.
if (capabilities("aqua")) {
  quartz(type = "png", file = "synthetic_volcano.png", width = 7.5, height = 8.1, dpi = 200)
} else {
  png("synthetic_volcano.png", width = 1500, height = 1620, res = 200)
}
print(p)
invisible(dev.off())
cat("Synthetic volcano generated:", nrow(demo), "invented points\n")
