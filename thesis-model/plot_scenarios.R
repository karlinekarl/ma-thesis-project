# Plots for the fiscal sanity checks (meeting 2026-11-11). Reads all_runs.csv written by run_scenarios.sh.
# Usage: Rscript plot_scenarios.R <output_dir>   (the same directory as OUT in run_scenarios.sh)
library(ggplot2)
out <- commandArgs(trailingOnly = TRUE)[1]
d <- read.csv(file.path(out, "all_runs.csv"))

# scenario labels are in the runid: <run>_<taxrec>_cs<capskew>_<tau or iota>
p <- do.call(rbind, strsplit(d$runid, "_"))
d$run <- p[, 1]; d$rec <- p[, 2]
d$skew <- factor(sub("^cs", "", p[, 3]), levels = c("0", "0.5"),
                 labels = c("capital share = income share", "capital more concentrated (skew 0.5)"))
d$par <- as.numeric(sub("^(tau|iota)", "", p[, 4]))
d$rec <- factor(d$rec, levels = c("neutral", "equal"), labels = c("neutral (back to payer)", "equal per capita"))
ok <- d[d$modelstat == 2, ]       # only optimal runs are plotted; infeasible ones are listed in infeasible_runs.csv
write.csv(d[d$modelstat != 2, c("runid", "modelstat")], file.path(out, "infeasible_runs.csv"), row.names = FALSE)

theme_set(theme_minimal(base_size = 11) + theme(legend.position = "bottom", panel.grid.minor = element_blank()))
cols <- c("neutral (back to payer)" = "#1b6ca8", "equal per capita" = "#d95f02")

## Figure 1: fixed capital tax grid (euler savings): does the tax distort?
a <- ok[ok$run %in% c("A", "Apl") & ok$rec == "neutral (back to payer)" &
        (ok$run == "A" & ok$skew == "capital share = income share" | ok$run == "Apl"), ]
a$savings <- ifelse(a$run == "Apl", "planner chooses savings (control)", "households choose savings (Euler)")
long <- rbind(
  data.frame(a[, c("par", "savings")], measure = "capital-output ratio K/Y in period 75", value = a$KY_75),
  data.frame(a[, c("par", "savings")], measure = "average saving rate", value = a$sav_avg),
  data.frame(a[, c("par", "savings")], measure = "GDP in period 75 (bln $)", value = a$GDP_75))
f1 <- ggplot(long, aes(par, value, colour = savings)) + geom_line() + geom_point() +
  facet_wrap(~measure, scales = "free_y") +
  labs(x = "capital tax rate (fixed)", y = NULL, colour = NULL,
       title = "A: more capital tax lowers capital and growth only if households choose savings",
       subtitle = "no climate policy, neutral redistribution, labour tax 0")
ggsave(file.path(out, "fig1_tax_grid.png"), f1, width = 10, height = 4, dpi = 150)

## Figure 2: tax chosen by the government vs inequality aversion
b <- ok[ok$run %in% c("B", "Bb"), ]
b$borrow <- factor(ifelse(b$run == "Bb", "households may borrow", "no borrowing (savings >= 0)"),
                   levels = c("no borrowing (savings >= 0)", "households may borrow"))
f2 <- ggplot(b, aes(par, tau_k, colour = rec)) + geom_line() + geom_point(size = 1.4) +
  facet_grid(borrow ~ skew) + scale_colour_manual(values = cols) + ylim(0, 1) +
  labs(x = "inequality aversion iota (within a period)", y = "capital tax chosen by the government", colour = "redistribution of tax revenue",
       title = "B/C: chosen capital tax vs inequality aversion",
       subtitle = "each point is one run; no climate policy; intertemporal curvature eta fixed at 1.45")
ggsave(file.path(out, "fig2_tax_vs_iota.png"), f2, width = 10, height = 6.5, dpi = 150)

## Figure 3: consequence of the chosen tax for capital intensity and decile consumption (borrowing allowed, skew 0.5)
c3 <- b[b$run == "Bb" & b$skew == levels(d$skew)[2], ]
long3 <- rbind(
  data.frame(c3[, c("par", "rec")], measure = "K/Y in period 75", value = c3$KY_75),
  data.frame(c3[, c("par", "rec")], measure = "consumption of decile 1, period 75", value = c3$C_d1_75),
  data.frame(c3[, c("par", "rec")], measure = "consumption of decile 3, period 75", value = c3$C_d3_75))
f3 <- ggplot(long3, aes(par, value, colour = rec)) + geom_line() + geom_point(size = 1.4) +
  facet_wrap(~measure, scales = "free_y") + scale_colour_manual(values = cols) +
  labs(x = "inequality aversion iota", y = NULL, colour = "redistribution of tax revenue",
       title = "Effect of the chosen tax (borrowing allowed, capital skew 0.5)")
ggsave(file.path(out, "fig3_effects.png"), f3, width = 10, height = 4, dpi = 150)
cat("figures written to", out, "\n")
