# Plots for the fiscal sanity checks (meeting 2026-11-11). Reads all_runs.csv written by run_scenarios.sh.
# Usage: Rscript plot_scenarios.R <output_dir> [<compare_dir> [<label_main> [<label_cmp>]]]   (output_dir = OUT in run_scenarios.sh)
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

has_ab <- any(d$run %in% c("A", "Apl", "B"))      # capital tax runs (run_scenarios.sh A / B)
has_l  <- any(d$run %in% c("C", "Cc", "D"))        # labour tax runs (run_scenarios.sh L)

## Figure L1 / L2: labour tax runs (hours are the labour supply response, 1 = baseline)
if (has_l) {
  phi <- unique(d$labor_phi[d$run %in% c("C", "D")])[1]
  g <- ok[ok$run %in% c("C", "Cc") & (ok$rec == "neutral (back to payer)" | ok$run == "Cc"), ]
  g$series <- ifelse(g$run == "Cc", "no labour supply (lump sum, control)",
                     "households choose hours (neutral refund)")
  g2 <- ok[ok$run == "C" & ok$rec == "equal per capita", ]
  g2$series <- "households choose hours (equal per capita refund)"
  g <- rbind(g, g2)
  long <- rbind(
    data.frame(g[, c("par", "series")], measure = "hours worked in period 75 (1 = no labour tax)", value = g$Hbar_75),
    data.frame(g[, c("par", "series")], measure = "GDP in period 75 (bln $)", value = g$GDP_75),
    data.frame(g[, c("par", "series")], measure = "capital-output ratio K/Y in period 75", value = g$KY_75))
  fl1 <- ggplot(long, aes(par, value, colour = series)) + geom_line() + geom_point() +
    facet_wrap(~measure, scales = "free_y") +
    labs(x = "labour tax rate (fixed)", y = NULL, colour = NULL,
         title = "C: a labour tax lowers hours and GDP only if households choose their hours",
         subtitle = paste0("elasticity of hours phi = ", phi, "; no climate policy, capital tax 0"))
  ggsave(file.path(out, "fig4_labour_tax_grid.png"), fl1, width = 10, height = 4, dpi = 150)

  dd <- ok[ok$run == "D", ]
  fl2 <- ggplot(dd, aes(par, tau_l, colour = rec)) + geom_line() + geom_point(size = 1.4) +
    facet_wrap(~skew) + scale_colour_manual(values = cols) + ylim(0, 1) +
    labs(x = "inequality aversion iota (within a period)", y = "labour tax chosen by the government", colour = "redistribution of tax revenue",
         title = "D: chosen labour tax vs inequality aversion",
         subtitle = paste0("each point is one run; elasticity of hours phi = ", phi, "; no climate policy, capital tax 0"))
  ggsave(file.path(out, "fig5_labour_tax_vs_iota.png"), fl2, width = 10, height = 4, dpi = 150)
}

if (has_ab) {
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
b <- ok[ok$run == "B", ]       # households cannot borrow (savings >= 0); the borrowing diagnostic Bb is not plotted
f2 <- ggplot(b, aes(par, tau_k, colour = rec)) + geom_line() + geom_point(size = 1.4) +
  facet_wrap(~skew) + scale_colour_manual(values = cols) + ylim(0, 1) +
  labs(x = "inequality aversion iota (within a period)", y = "capital tax chosen by the government", colour = "redistribution of tax revenue",
       title = "B/C: chosen capital tax vs inequality aversion (no borrowing)",
       subtitle = "each point is one run; no climate policy; intertemporal curvature eta fixed at 1.45")
# optional 2nd argument: results of an earlier run with a shorter model horizon, drawn as dashed lines for comparison
cmp_dir <- commandArgs(trailingOnly = TRUE)[2]
# optional 3rd and 4th argument: legend text for the main results and for the comparison (defaults: the horizon comparison)
label_main <- ifelse(is.na(commandArgs(trailingOnly = TRUE)[3]), "model horizon 200 periods", commandArgs(trailingOnly = TRUE)[3])
label_cmp  <- ifelse(is.na(commandArgs(trailingOnly = TRUE)[4]), "horizon 100 (end-of-horizon effect)", commandArgs(trailingOnly = TRUE)[4])
if (!is.na(cmp_dir)) {
  o <- read.csv(file.path(cmp_dir, "all_runs.csv")); po <- do.call(rbind, strsplit(o$runid, "_"))
  o$run <- po[, 1]; o$rec <- factor(po[, 2], levels = c("neutral", "equal"), labels = levels(d$rec))
  o$skew <- factor(sub("^cs", "", po[, 3]), levels = c("0", "0.5"), labels = levels(d$skew)); o$par <- as.numeric(sub("^iota", "", po[, 4]))
  o <- o[o$run == "B" & o$modelstat == 2, ]
  f2 <- f2 + geom_line(data = o, linetype = "dashed", alpha = 0.55) +
    labs(subtitle = paste0("solid: ", label_main, "; dashed: ", label_cmp, ". Each point is one run; eta fixed at 1.45"))
}
ggsave(file.path(out, "fig2_tax_vs_iota.png"), f2, width = 10, height = 4, dpi = 150)

## Figure 3: consequence of the chosen tax for capital intensity and decile consumption (no borrowing, skew 0.5)
c3 <- b[b$skew == levels(d$skew)[2], ]
long3 <- rbind(
  data.frame(c3[, c("par", "rec")], measure = "K/Y in period 75", value = c3$KY_75),
  data.frame(c3[, c("par", "rec")], measure = "consumption of decile 1, period 75", value = c3$C_d1_75),
  data.frame(c3[, c("par", "rec")], measure = "consumption of decile 3, period 75", value = c3$C_d3_75))
f3 <- ggplot(long3, aes(par, value, colour = rec)) + geom_line() + geom_point(size = 1.4) +
  facet_wrap(~measure, scales = "free_y") + scale_colour_manual(values = cols) +
  labs(x = "inequality aversion iota", y = NULL, colour = "redistribution of tax revenue",
       title = "Effect of the chosen tax (no borrowing, capital skew 0.5)")
ggsave(file.path(out, "fig3_effects.png"), f3, width = 10, height = 4, dpi = 150)
}
cat("figures written to", out, "\n")
