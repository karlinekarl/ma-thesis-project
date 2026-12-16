# Figures and run log for the run matrix (run_matrix.sh). Needs only base R and ggplot2.
# Usage: Rscript plot_matrix.R <results_dir> <ID>            one run: figure + caption + row in run_log.md
#        Rscript plot_matrix.R <results_dir> panel <A|B|C|D|E>   panel figures of a block (the 4 grid points as panels), from the runs that exist
#        Rscript plot_matrix.R <results_dir> matrix <try folder>   the 2x2 matrix (inequality aversion x CDR off/on) of one try folder: prices, emissions, taxes (with and without the carbon tax) until 2100
library(ggplot2)
args <- commandArgs(trailingOnly = TRUE)
res  <- args[1]
what <- args[2]
# panel figures (all runs of a block together) go into results_run_matrix/panels/, the figure of a single run into its own folder results_run_matrix/<ID>/
# folder layout: the data of a run is in results_run_matrix/<block folder>/<try>/<run ID>/. A run folder is found by its name (the run ID), wherever it lies below results_run_matrix/ (old results are in results_run_matrix/old_results/).
# Figures: the figure of a run of the current budget (try folder budget_800gt) and the L and T panels are written into results_run_matrix/figures/<block folder>/;
# the figures of all other runs go into their run folder, the A panels into results_run_matrix/A_both_taxes_no_policy/panels/.
figure_dir <- function(block) { d <- file.path(res, "figures", block_dir(block)); dir.create(d, showWarnings = FALSE, recursive = TRUE); d }
block_dir <- function(b) c(A = "A_both_taxes_no_policy", B = "B_labour_tax_constant", C = "C_capital_tax", D = "D_labour_tax_yearly", E = "E_capital_constant_labour_yearly", F = "F_both_taxes_yearly", G = "G_new_income_both_taxes_yearly", H = "H_new_income_capital_constant_labour_yearly")[[b]]
RUN_OVERRIDE <- NULL     # single-run mode with a third argument: the run folder is given by run_matrix.sh (the same ID can exist in several budget folders)
find_dir <- function(ids) {
  d <- list.dirs(res, recursive = TRUE, full.names = TRUE)
  sapply(ids, function(id) {
    m <- d[basename(d) == id & file.exists(file.path(d, paste0("summary_", id, ".csv")))]
    if (length(m) > 1) m <- m[!grepl("/old_results/", m)]      # a run with the same ID outside old_results is the newer one
    if (length(m) == 1) m else NA_character_ })
}
run_dir <- function(id) {
  if (!is.null(RUN_OVERRIDE) && id == RUN_OVERRIDE$id) return(RUN_OVERRIDE$dir)
  m <- find_dir(id); if (is.na(m)) stop("run folder of ", id, " not found (or not unique) below ", res); unname(m) }
panel_path <- function(f, block) {
  if (block != "A") return(file.path(figure_dir(block), f))
  d <- file.path(res, block_dir(block), "panels"); dir.create(d, showWarnings = FALSE, recursive = TRUE); file.path(d, f)
}
fig_dir <- function(id) {
  d <- run_dir(id); try <- basename(dirname(d))
  if (try == "budget_800gt") return(figure_dir(substr(id, 1, 1)))
  if (grepl("^budget_[0-9]+gt", try)) {                    # other budgets (e.g. budget_320gt_nonetneg): figures/<block folder>/<try>/
    f <- file.path(figure_dir(substr(id, 1, 1)), try); dir.create(f, showWarnings = FALSE, recursive = TRUE); return(f)
  }
  d
}
YEARS <- 100                                 # figures show the first 100 periods (was 50 until B09; 100 shows when CDR starts)

## colour-blind safe colours (Okabe-Ito) and line types, so that colour is never the only cue
pal <- c("#0072B2", "#D55E00", "#009E73", "#CC79A7", "#E69F00", "#56B4E9")
theme_set(theme_minimal(base_size = 10) +
          theme(legend.position = "bottom", panel.grid.minor = element_blank(),
                panel.grid.major = element_line(colour = "grey90", linewidth = 0.3),
                plot.caption = element_text(size = 8, hjust = 0), plot.caption.position = "plot",
                plot.title.position = "plot", strip.text = element_text(face = "bold")))

read_settings <- function(id) {
  kv <- strsplit(readLines(file.path(run_dir(id), "settings.txt")), "=", fixed = TRUE)
  s <- setNames(lapply(kv, function(x) paste(x[-1], collapse = "=")), sapply(kv, `[`, 1))
  if (is.null(s$cut) && is.null(s$budget_years)) s$cut <- "50"; s$gov <- as.numeric(s$gov); s$iota <- as.numeric(s$iota); s$cdr <- as.numeric(s$cdr); s
}
# policy strength: years of current emissions (runs with --budget_years) or a percent cut of the BAU emissions (older runs with --budget_cut)
policy_txt   <- function(s) if (!is.null(s$budget_years)) paste0("budget = ", s$budget_years, " years of current emissions, ", s$budget_gt, " Gt") else paste0("budget = ", s$cut, "% cut vs BAU")
policy_short <- function(s) if (!is.null(s$budget_years)) paste0(s$budget_years, " years, ", s$budget_gt, " Gt") else paste0(s$cut, "% cut")
lever_txt <- function(s) paste0(lever_label(s$lever), if (!is.null(s$ktax_max) && as.numeric(s$ktax_max) < 1) paste0(", capital tax capped at ", 100 * as.numeric(s$ktax_max), "%") else "",
                                if (!is.null(s$ktax_first) && as.numeric(s$ktax_first) >= 0) paste0(", capital tax in 2026 fixed at ", 100 * as.numeric(s$ktax_first), "%") else "")
lever_label <- function(l) c(both = "capital + labour tax free", lab = "labour tax free (capital tax 0)",
                             cap = "capital tax free (labour tax 0)",
                             labpath = "labour tax free by year (capital tax 0)",
                             kconst_lpath = "capital tax free (one constant rate) + labour tax free by year",
                             kpath_lpath = "capital tax free by year + labour tax free by year")[[l]]
caption_of <- function(s)
  paste0("Run ", s$id, " | gov. expenditure ", s$gov, "% of GDP | inequality aversion ", s$iota,
         " | climate policy ", if (s$policy == "on") paste0("ON (", policy_txt(s), ")") else "OFF (no budget, carbon tax available)",
         " | tax lever: ", lever_txt(s), " | CDR ", if (s$cdr == 1) "on" else "off")
short_desc <- function(s)
  paste0(c(both = "capital-labour", lab = "labour", cap = "capital", labpath = "labourpath", kconst_lpath = "capconst-labourpath", kpath_lpath = "bothyearly")[[s$lever]], "_gov", s$gov, "_iota", s$iota,
         "_policy", s$policy, if (s$policy == "on") (if (!is.null(s$budget_years)) paste0(s$budget_gt, "gt") else s$cut) else "", "_cdr", if (s$cdr == 1) "on" else "off")
status_text <- function(sm) sprintf("modelstat %g (%s), solvestat %g", sm$modelstat,
  switch(as.character(sm$modelstat), "1" = "optimal", "2" = "locally optimal", "4" = "infeasible", "5" = "locally infeasible",
         "6" = "infeasible (intermediate)", "7" = "feasible, not optimal", "other"), sm$solvestat)
is_ok <- function(sm) sm$modelstat %in% c(1, 2) && sm$solvestat == 1

load_run <- function(id) {
  s  <- read_settings(id)
  sm <- read.csv(file.path(run_dir(id), paste0("summary_", id, ".csv")))
  ts <- NULL
  f <- file.path(run_dir(id), paste0("ts_", id, ".csv"))
  if (file.exists(f)) {
    ts <- read.csv(f)
    # GAMS keeps the spelling of names that already exist in the model (TAX_REV, G, HOURS, K): restore the names used here
    canon <- c("year", "GDP", "Y_PROD", "K", "MIU", "P_EMI", "E_RES", "E_CDR", "P_CDR", "carbon_rev", "cdr_pay", "tax_rev",
               "tau_k", "tau_l", "g_noncash", "G", "hours", "gdp_ref")
    names(ts) <- canon[match(tolower(names(ts)), tolower(canon))]
  }
  if (!is.null(ts)) { ts$t <- seq_len(nrow(ts)); ts <- ts[ts$t <= YEARS, ] }
  list(s = s, sm = sm, ts = ts)
}

## ---------------------------------------------------------------- one run
plot_run <- function(id) {
  r <- load_run(id); s <- r$s; sm <- r$sm; ts <- r$ts
  cap <- caption_of(s); fig <- NA_character_
  if (is_ok(sm) && !is.null(ts)) {
    ts$pct <- 100 / ts$gdp_ref                               # % of the fixed GDP path
    mk <- function(panel, series, y) data.frame(year = ts$year, panel = panel, series = series, value = y)
    d <- rbind(
      if (s$lever %in% c("both", "cap", "kconst_lpath", "kpath_lpath")) mk("Tax rates (%)", if (s$lever == "kpath_lpath") "capital tax (chosen every year)" else "capital tax (constant rate)", 100 * ts$tau_k),
      if (s$lever %in% c("both", "lab", "labpath", "kconst_lpath", "kpath_lpath")) mk("Tax rates (%)", "labour tax", 100 * ts$tau_l),
      mk("Carbon price (US$/tCO2)", "carbon price (residual emissions)", ts$P_EMI),
      if (s$cdr == 1) mk("Carbon price (US$/tCO2)", "price of removal (CDR)", ts$P_CDR),
      mk("Revenue and use (% of GDP path)", "carbon revenue", ts$pct * ts$carbon_rev),
      mk("Revenue and use (% of GDP path)", "capital + labour tax revenue", ts$pct * ts$tax_rev),
      mk("Revenue and use (% of GDP path)", "non-cash spending", ts$pct * ts$g_noncash),
      mk("Revenue and use (% of GDP path)", "cash transfers (lump sum)", ts$pct * ts$G),
      if (s$cdr == 1) mk("Revenue and use (% of GDP path)", "payments for CDR", ts$pct * ts$cdr_pay),
      mk("Emissions and removal (GtCO2/yr)", "residual emissions", ts$E_RES),
      if (s$cdr == 1) mk("Emissions and removal (GtCO2/yr)", "CDR", ts$E_CDR))
    d$panel <- factor(d$panel, levels = unique(d$panel)); d$series <- factor(d$series, levels = unique(d$series))
    zero <- data.frame(year = min(d$year), panel = factor("Tax rates (%)", levels = levels(d$panel)), series = d$series[1], value = 0)
    p <- ggplot(d, aes(year, value, colour = series, linetype = series)) + geom_line(linewidth = 0.6) +
      geom_blank(data = zero) +        # the tax-rate lines are constant: start that axis at 0
      facet_wrap(~panel, scales = "free_y", ncol = 2) +
      scale_colour_manual(values = rep(pal, length.out = nlevels(d$series))) +
      scale_linetype_manual(values = rep(c("solid", "dashed", "dotdash", "dotted"), length.out = nlevels(d$series))) +
      labs(x = NULL, y = NULL, colour = NULL, linetype = NULL, title = paste0("Run ", id, ": main outcomes, first ", YEARS, " years"),
           subtitle = status_text(sm), caption = cap) +
      guides(colour = guide_legend(nrow = 3))
    if (Sys.getenv("NO_RUN_FIGURE") != "1") {      # NO_RUN_FIGURE=1 (set by run_matrix.sh for block H): no single-run figure, only the matrix figures
      fig <- paste0("run_", id, "_", short_desc(s), ".png")
      ggsave(file.path(fig_dir(id), fig), p, width = 10, height = 7, dpi = 150, bg = "white")
    }
  }
  writeLines(cap, file.path(run_dir(id), "caption.txt"))

  ## key numbers for the log: chosen tax rates, highest carbon price, carbon revenue and CDR (first 100 periods)
  tl <- if (!is.null(sm$tau_l_max) && sm$tau_l_max - sm$tau_l_min > 1e-4) sprintf("%.1f-%.1f%%", 100 * sm$tau_l_min, 100 * sm$tau_l_max) else sprintf("%.1f%%", 100 * sm$tau_l)
  key <- sprintf("tau_k %.1f%%, tau_l %s; max carbon price %.0f; carbon rev. %.0f bln; CDR %.1f Gt; transfers min %.0f",
                 100 * sm$tau_k, tl, sm$PEMI_max, sm$carbrev_sum, sm$Ecdr_sum, sm$G_min)
  ## one log row per RUN FOLDER (the same ID can exist in several budget folders): columns Run (folder name) and Folder (path below results_run_matrix/)
  rd <- normalizePath(run_dir(id)); res_n <- normalizePath(res)
  rel <- sub(paste0("^", res_n, "/"), "", rd); run_name <- basename(rd); folder <- dirname(rel)
  netneg <- if (s$policy != "on") "-" else if (is.null(s$netneg)) "yes (made before the switch)" else if (s$netneg == "0") "no" else "yes"
  fig_rel <- if (is.na(fig)) "none (run not optimal)" else sub(paste0("^", res_n, "/"), "", normalizePath(file.path(fig_dir(id), fig)))
  log <- file.path(res, "run_log.md")
  if (!file.exists(log))
    writeLines(c("# Run log (one row per finished run folder; money in bln$, carbon price in US$/tCO2)", "",
                 "| Run | Folder | Gov. exp. (% GDP) | iota | Climate policy | Tax lever | CDR | Net-negative emissions | Solver status | Welfare | Key numbers | Figure |",
                 "|---|---|---|---|---|---|---|---|---|---|---|---|"), log)
  lines <- readLines(log)
  lines <- lines[!startsWith(lines, paste0("| ", run_name, " | ", folder, " |"))]     # only if this run folder is rerun on purpose (RERUN=1)
  row <- sprintf("| %s | %s | %g | %g | %s | %s | %s | %s | %s | %.4f | %s | %s |", run_name, folder, s$gov, s$iota,
                 if (s$policy == "on") paste0("on (", policy_short(s), ")") else "off", lever_txt(s), if (s$cdr == 1) "on" else "off",
                 netneg, status_text(sm), sm$welfare, key, fig_rel)
  writeLines(c(lines, row), log)
  cat("status:", status_text(sm), "| welfare", sm$welfare, "\n")
  cat("figure:", if (is.na(fig)) "none" else file.path(fig_dir(id), fig), "\n")
  cat("caption:", cap, "\n")
  cat("key:", key, "\n")
}

## ---------------------------------------------------------------- panels of a block (L or K: the 2x2 grid with 3 scenarios)
plot_panel <- function(block) {
  ids <- sprintf("%s%02d", block, 1:12)
  ids <- ids[!is.na(find_dir(ids))]
  runs <- lapply(ids, load_run); runs <- runs[sapply(runs, function(r) is_ok(r$sm) && !is.null(r$ts))]
  if (length(runs) == 0) stop("no finished optimal runs for block ", block)
  scen <- function(s) if (s$policy == "off") "no climate policy" else if (s$cdr == 0) "climate policy, no CDR" else "climate policy + CDR"
  lev <- runs[[1]]$s$lever
  cutpct <- unique(sapply(runs[sapply(runs, function(r) r$s$policy == "on")], function(r) policy_txt(r$s)))      # policy strength of the policy-on runs (no-policy runs have none)
  if (length(cutpct) != 1) stop("runs of this block use different carbon budgets: ", paste(cutpct, collapse = ", "))
  rows <- do.call(rbind, lapply(runs, function(r) {
    ts <- r$ts; pct <- 100 / ts$gdp_ref
    data.frame(id = r$s$id, iota = paste("inequality aversion", r$s$iota), gov = paste0("gov. exp. ", r$s$gov, "% of GDP"),
               scenario = scen(r$s), year = ts$year, tau = 100 * (if (lev == "cap") ts$tau_k else ts$tau_l),
               P_EMI = ts$P_EMI, carbon_rev = pct * ts$carbon_rev, transfers = pct * ts$G, E_CDR = ts$E_CDR)
  }))
  rows$scenario <- factor(rows$scenario, levels = c("no climate policy", "climate policy, no CDR", "climate policy + CDR"))
  note <- paste0("Block ", block, " | tax lever: ", lever_label(lev), " | climate policy: ", cutpct, " | runs: ", paste(ids, collapse = ", "),
                 " | first ", YEARS, " years")
  note <- paste(strwrap(note, 105), collapse = "\n")
  scols <- c("#0072B2", "#D55E00", "#009E73"); names(scols) <- levels(rows$scenario)
  base <- function(p, ylab, title) p + facet_grid(iota ~ gov) + scale_colour_manual(values = scols, drop = FALSE) +
    scale_linetype_manual(values = c("solid", "dashed", "dotdash"), drop = FALSE) +
    labs(x = NULL, y = ylab, colour = NULL, linetype = NULL, title = title, caption = note)
  g1 <- base(ggplot(rows, aes(year, tau, colour = scenario, linetype = scenario)) + geom_line(linewidth = 0.7),
             "chosen tax rate (%)", if (lev == "labpath") "Chosen labour tax by year" else "Chosen tax rate of the lever (constant rate, by model design)")
  g2 <- base(ggplot(rows, aes(year, P_EMI, colour = scenario, linetype = scenario)) + geom_line(linewidth = 0.7),
             "US$/tCO2", "Carbon price")
  g3 <- base(ggplot(rows, aes(year, carbon_rev, colour = scenario, linetype = scenario)) + geom_line(linewidth = 0.7),
             "% of GDP path", "Carbon revenue")
  g4 <- base(ggplot(rows, aes(year, transfers, colour = scenario, linetype = scenario)) + geom_line(linewidth = 0.7),
             "% of GDP path", "Cash transfers (lump sum, equal per person)")
  g5 <- base(ggplot(rows[rows$scenario == "climate policy + CDR", ], aes(year, E_CDR, colour = scenario, linetype = scenario)) + geom_line(linewidth = 0.7),
             "GtCO2/yr", "CDR deployment")
  # bar chart of the chosen tax rate (constant over time): one bar per run, grouped by spending level, panels by inequality aversion
  bars <- if (lev == "labpath") aggregate(tau ~ id + iota + gov + scenario, rows, mean) else rows[!duplicated(rows$id), ]
  bars$lab <- sprintf("%.1f", bars$tau)
  g6 <- ggplot(bars, aes(gov, tau, fill = scenario)) + geom_col(position = position_dodge(width = 0.8), width = 0.7) +
    geom_text(aes(label = lab), position = position_dodge(width = 0.8), vjust = -0.4, size = 3) +
    facet_wrap(~iota) + scale_fill_manual(values = scols, drop = FALSE) +
    scale_y_continuous(expand = expansion(mult = c(0, 0.12))) +
    labs(x = NULL, y = paste0("chosen ", if (lev == "cap") "capital" else "labour", " tax rate (%)"), fill = NULL,
         title = if (lev == "labpath") paste0("Chosen labour tax by scenario (average over the first ", YEARS, " years)") else "Chosen labour tax by scenario (constant rate over time)", caption = note)
  ggsave(panel_path(paste0("panel_", block, "_tax_bars.png"), block), g6, width = 9, height = 5, dpi = 150, bg = "white")
  for (nm in c("tax_rate", "carbon_price", "carbon_revenue", "transfers", "cdr"))
    if (nm != "cdr" || any(rows$scenario == "climate policy + CDR"))
      ggsave(panel_path(paste0("panel_", block, "_", nm, ".png"), block), get(c(tax_rate = "g1", carbon_price = "g2", carbon_revenue = "g3",
             transfers = "g4", cdr = "g5")[[nm]]), width = 9, height = 6, dpi = 150, bg = "white")
  cat("panel figures written to", figure_dir(block), "(panel_", block, "_*.png)\n", sep = "")
  cat("caption:", note, "\n")
}

## ---------------------------------------------------------------- panels of the A block (no climate policy, both taxes free)
plot_panel_A <- function() {
  ids <- sprintf("A%02d", 1:10)
  ids <- ids[!is.na(find_dir(ids))]
  runs <- lapply(ids, load_run)
  info <- do.call(rbind, lapply(runs, function(r) data.frame(id = r$s$id, gov = r$s$gov, iota = r$s$iota, ok = is_ok(r$sm),
                 tau_k = 100 * r$sm$tau_k, tau_l = 100 * r$sm$tau_l)))
  info$iota_lab <- paste("inequality aversion", info$iota)
  ok <- info[info$ok, ]
  bad <- info[!info$ok, ]
  notrun <- setdiff(sprintf("A%02d", 1:10), ids)
  note <- paste0("Block A | no climate policy (carbon tax available), CDR off | capital and labour tax both free | feasible: ",
                 paste(ok$id, collapse = ", "), "; infeasible (no solution): ", paste(bad$id, collapse = ", "),
                 if (length(notrun)) paste0("; not run: ", paste(notrun, collapse = ", ")) else "", " | first ", YEARS, " years")
  note <- paste(strwrap(note, 105), collapse = "\n")
  # chosen tax rates by spending level; infeasible levels are marked with a cross at 0
  tx <- rbind(data.frame(ok[, c("gov", "iota_lab")], tax = "capital tax", rate = ok$tau_k),
              data.frame(ok[, c("gov", "iota_lab")], tax = "labour tax", rate = ok$tau_l))
  g1 <- ggplot(tx, aes(gov, rate, colour = tax, shape = tax)) + geom_line(linewidth = 0.7) + geom_point(size = 2.5) +
    geom_point(data = transform(bad, tax = "no solution (infeasible)", rate = 0), aes(gov, rate, colour = tax, shape = tax), size = 3, stroke = 1.1) +
    facet_wrap(~iota_lab) + scale_shape_manual(values = c("capital tax" = 16, "labour tax" = 17, "no solution (infeasible)" = 4)) +
    scale_colour_manual(values = c("capital tax" = pal[1], "labour tax" = pal[2], "no solution (infeasible)" = "grey30")) +
    scale_x_continuous(breaks = c(10, 20, 30, 40, 50), limits = c(8, 52)) +
    labs(x = "government expenditure (% of GDP)", y = "chosen tax rate (%, constant over time)", colour = NULL, shape = NULL,
         title = "Chosen capital and labour tax by spending level", caption = note)
  # paths over time for the feasible runs
  pa <- do.call(rbind, lapply(runs[info$ok], function(r) {
    ts <- r$ts; pct <- 100 / ts$gdp_ref
    data.frame(id = r$s$id, gov = factor(paste0(r$s$gov, "% spending"), levels = paste0(sort(unique(ok$gov)), "% spending")),
               iota_lab = paste("inequality aversion", r$s$iota), year = ts$year, P_EMI = ts$P_EMI, carbon_rev = pct * ts$carbon_rev,
               transfers = pct * ts$G, E_RES = ts$E_RES)
  }))
  line <- function(y, ylab, title) ggplot(pa, aes(year, .data[[y]], colour = gov, linetype = gov)) + geom_line(linewidth = 0.7) +
    facet_wrap(~iota_lab) + scale_colour_manual(values = pal[c(1, 2, 3, 4)[seq_along(levels(pa$gov))]]) +
    labs(x = NULL, y = ylab, colour = NULL, linetype = NULL, title = title, caption = note)
  g2 <- line("P_EMI", "US$/tCO2", "Carbon price without climate policy: does the model use it to raise revenue?")
  g3 <- line("carbon_rev", "% of GDP path", "Carbon revenue without climate policy")
  g4 <- line("transfers", "% of GDP path", "Cash transfers (lump sum, equal per person)")
  g5 <- line("E_RES", "GtCO2/yr", "Residual emissions without climate policy")
  for (nm in c("tax_rate", "carbon_price", "carbon_revenue", "transfers", "emissions"))
    ggsave(panel_path(paste0("panel_A_", nm, ".png"), "A"), get(c(tax_rate = "g1", carbon_price = "g2", carbon_revenue = "g3",
           transfers = "g4", emissions = "g5")[[nm]]), width = 9, height = 5, dpi = 150, bg = "white")
  cat("panel figures written to", file.path(res, block_dir("A"), "panels"), "(panel_A_*.png)\n")
  cat("caption:", note, "\n")
}

## ---------------------------------------------------------------- labour tax path vs carbon price over time (block T), full horizon
plot_tax_vs_price <- function(block) {
  ids <- sprintf("%s%02d", block, 1:12)
  ids <- ids[!is.na(find_dir(ids))]
  scen <- function(s) if (s$policy == "off") "no climate policy" else if (s$cdr == 0) "climate policy, no CDR" else "climate policy + CDR"
  cols <- c("iota 0 | 10% spending", "iota 0 | 25% spending", "iota 2 | 10% spending", "iota 2 | 25% spending")
  rows <- do.call(rbind, lapply(ids, function(id) {
    s <- read_settings(id); sm <- read.csv(file.path(run_dir(id), paste0("summary_", id, ".csv")))
    if (!is_ok(sm)) return(NULL)
    d <- read.csv(file.path(run_dir(id), paste0("ts_", id, ".csv")))
    names(d) <- c("year", "GDP", "Y_PROD", "K", "MIU", "P_EMI", "E_RES", "E_CDR", "P_CDR", "carbon_rev", "cdr_pay", "tax_rev",
                  "tau_k", "tau_l", "g_noncash", "G", "hours", "gdp_ref")[match(tolower(names(d)),
                  tolower(c("year", "GDP", "Y_PROD", "K", "MIU", "P_EMI", "E_RES", "E_CDR", "P_CDR", "carbon_rev", "cdr_pay", "tax_rev",
                            "tau_k", "tau_l", "g_noncash", "G", "hours", "gdp_ref")))]
    lab <- paste0("iota ", s$iota, " | ", s$gov, "% spending")
    rbind(data.frame(id = id, col = lab, scenario = scen(s), year = d$year, measure = "Labour tax (%)", value = 100 * d$tau_l),
          data.frame(id = id, col = lab, scenario = scen(s), year = d$year, measure = "Carbon price (US$/tCO2)", value = d$P_EMI))
  }))
  rows$col <- factor(rows$col, levels = cols)
  rows$measure <- factor(rows$measure, levels = c("Labour tax (%)", "Carbon price (US$/tCO2)"))
  rows$scenario <- factor(rows$scenario, levels = c("no climate policy", "climate policy, no CDR", "climate policy + CDR"))
  scols <- c("#0072B2", "#D55E00", "#009E73"); names(scols) <- levels(rows$scenario)
  ptxt <- unique(sapply(ids[ids %in% unique(rows$id)], function(i) { s <- read_settings(i); if (s$policy == "on") policy_txt(s) else NA }))
  ptxt <- paste(ptxt[!is.na(ptxt)], collapse = " / ")
  yrs <- range(rows$year)
  end_start <- yrs[2] - 25 + 1       # the last 25 years: savings follow a fixed rule instead of the Euler equation (euler_end)
  note <- paste0("Block ", block, " | labour tax chosen separately for every year (capital tax 0) | climate policy: ", ptxt, " | runs: ",
                 paste(unique(rows$id), collapse = ", "), " | shaded: last 25 years of the horizon (end-of-horizon rule for savings)")
  note <- paste(strwrap(note, 120), collapse = "\n")
  p <- ggplot(rows, aes(year, value, colour = scenario, linetype = scenario)) +
    annotate("rect", xmin = end_start, xmax = yrs[2], ymin = -Inf, ymax = Inf, fill = "grey85", alpha = 0.6) +
    geom_line(linewidth = 0.6) + facet_grid(measure ~ col, scales = "free_y") +
    scale_colour_manual(values = scols, drop = FALSE) + scale_linetype_manual(values = c("solid", "dashed", "dotdash"), drop = FALSE) +
    scale_x_continuous(breaks = c(2050, 2100, 2150, 2200)) +
    labs(x = NULL, y = NULL, colour = NULL, linetype = NULL, caption = note,
         title = "Labour tax by year against the carbon price, over the full 200 years")
  f <- paste0("panel_", block, "_labour_tax_vs_carbon_price.png")
  ggsave(panel_path(f, block), p, width = 12, height = 6, dpi = 150, bg = "white")
  cat("figure:", panel_path(f, block), "\n"); cat("caption:", note, "\n")
}

## ---------------------------------------------------------------- 2x2 matrix of ONE try folder (inequality aversion x CDR off/on), cut at 2100
## Usage: Rscript plot_matrix.R <results_dir> matrix <try folder>   e.g. results_run_matrix/E_capital_constant_labour_yearly/budget_320gt_nonetneg
## Writes three figures into figures/<block folder>/<try>/:  matrix_prices.png, matrix_emissions.png, matrix_taxes.png
END_YEAR <- 2100                  # the three matrix figures stop in this year (the single-run figures show YEARS periods)
SIGMA <- 4e-4                     # carbon intensity of GDP (tCO2 per $) of the model: baseline emissions in Gt = SIGMA * GDP in bln$
plot_matrix <- function(try_dir) {
  try_dir <- normalizePath(try_dir)
  dirs <- list.dirs(try_dir, recursive = FALSE, full.names = TRUE)
  dirs <- dirs[file.exists(file.path(dirs, "settings.txt"))]
  if (length(dirs) == 0) stop("no run folders in ", try_dir)
  runs <- lapply(dirs, function(d) {
    id <- sub("^id=", "", grep("^id=", readLines(file.path(d, "settings.txt")), value = TRUE))
    RUN_OVERRIDE <<- list(id = id, dir = d)
    r <- load_run(id); r$dir <- d; r })
  RUN_OVERRIDE <<- NULL
  ok <- sapply(runs, function(r) is_ok(r$sm) && !is.null(r$ts))
  if (!all(ok)) message("runs left out (not optimal): ", paste(sapply(runs[!ok], function(r) r$s$id), collapse = ", "))
  runs <- runs[ok]
  if (length(runs) == 0) stop("no optimal runs in ", try_dir)
  iotas <- sort(unique(sapply(runs, function(r) r$s$iota)))
  ilab <- function(i) factor(paste("inequality aversion", i), levels = paste("inequality aversion", iotas))
  clab <- function(c) factor(ifelse(c == 1, "CDR on", "CDR off"), levels = c("CDR off", "CDR on"))
  rows <- do.call(rbind, lapply(runs, function(r) {
    ts <- r$ts[r$ts$year <= END_YEAR, ]; s <- r$s
    data.frame(id = s$id, iota = ilab(s$iota), cdr = clab(s$cdr), year = ts$year, P_EMI = ts$P_EMI, P_CDR = ts$P_CDR,
               abated = SIGMA * ts$GDP * ts$MIU, E_CDR = ts$E_CDR, E_net = ts$E_RES - ts$E_CDR,
               tau_l = 100 * ts$tau_l, tau_k = 100 * ts$tau_k)
  }))
  ## net-zero year of every run: first year with net emissions <= 0.1 Gt (NA if not reached by END_YEAR)
  nz <- do.call(rbind, lapply(split(rows, rows$id), function(d) data.frame(iota = d$iota[1], cdr = d$cdr[1], id = d$id[1],
          year = { y <- d$year[d$E_net <= 0.1]; if (length(y)) min(y) else NA })))
  nz <- nz[!is.na(nz$year), ]
  s1 <- runs[[1]]$s
  note <- paste(strwrap(paste0("Runs ", paste(sort(sapply(runs, function(r) r$s$id)), collapse = ", "), " | gov. expenditure ", s1$gov, "% of GDP | ",
                 "climate policy ", policy_txt(s1), " | tax lever: ", lever_label(s1$lever), " | net-negative emissions ",
                 if (!is.null(s1$netneg) && s1$netneg == "1") "allowed" else "not allowed", " | until ", END_YEAR), 110), collapse = "\n")
  block <- substr(basename(dirname(try_dir)), 1, 1)
  out <- file.path(figure_dir(block), basename(try_dir)); dir.create(out, showWarnings = FALSE, recursive = TRUE)
  xs <- scale_x_continuous(limits = c(min(rows$year), END_YEAR), breaks = seq(2025, END_YEAR, 25))
  long <- function(sel, series, col) data.frame(iota = rows$iota[sel], cdr = rows$cdr[sel], year = rows$year[sel], series = series, value = rows[[col]][sel])

  ## 1. carbon price (price of emission reduction) against the price of removal (CDR)
  on <- rows$cdr == "CDR on"
  d1 <- rbind(long(!on, "carbon price, CDR off", "P_EMI"), long(on, "carbon price, CDR on", "P_EMI"), long(on, "price of removal (CDR)", "P_CDR"))
  d1$series <- factor(d1$series, levels = c("carbon price, CDR off", "carbon price, CDR on", "price of removal (CDR)"))
  c1 <- c(pal[1], pal[3], pal[2]); names(c1) <- levels(d1$series)
  g1 <- ggplot(d1, aes(year, value, colour = series, linetype = series)) + geom_line(linewidth = 0.8) + facet_wrap(~iota) + xs +
    scale_colour_manual(values = c1, drop = FALSE) + scale_linetype_manual(values = c("dashed", "solid", "solid"), drop = FALSE) +
    labs(x = NULL, y = "US$/tCO2", colour = NULL, linetype = NULL, caption = note,
         title = "Carbon price (emission reduction) and price of carbon removal (CDR)")
  ggsave(file.path(out, "matrix_prices.png"), g1, width = 10, height = 4.8, dpi = 150, bg = "white")

  ## 2. abatement, CDR and total (net) emissions, with the net-zero year marked
  d2 <- rbind(long(rep(TRUE, nrow(rows)), "abatement (abated emissions)", "abated"), long(on, "CDR (removal)", "E_CDR"),
              long(rep(TRUE, nrow(rows)), "net emissions (residual - CDR)", "E_net"))
  d2$series <- factor(d2$series, levels = c("abatement (abated emissions)", "CDR (removal)", "net emissions (residual - CDR)"))
  c2 <- c(pal[1], pal[2], "grey20"); names(c2) <- levels(d2$series)
  g2 <- ggplot(d2, aes(year, value, colour = series, linetype = series)) + geom_line(linewidth = 0.8) + xs +
    geom_vline(data = nz, aes(xintercept = year), colour = "grey50", linetype = "dotted", linewidth = 0.5, inherit.aes = FALSE) +
    geom_text(data = nz, aes(x = year, y = Inf, label = paste("net zero", year)), colour = "grey30", size = 3, hjust = 1.08, vjust = 1.6, inherit.aes = FALSE) +
    facet_grid(cdr ~ iota) +
    scale_colour_manual(values = c2, drop = FALSE) + scale_linetype_manual(values = c("solid", "dashed", "solid"), drop = FALSE) +
    labs(x = NULL, y = "GtCO2/yr", colour = NULL, linetype = NULL, caption = note,
         title = "Abatement, carbon removal (CDR) and total emissions")
  ggsave(file.path(out, "matrix_emissions.png"), g2, width = 10, height = 7, dpi = 150, bg = "white")

  ## 3a. labour tax (chosen every year) and capital tax (one constant rate in block E, chosen every year in block F)
  all <- rep(TRUE, nrow(rows))
  klab <- if (s1$lever == "kpath_lpath") paste0("capital tax (chosen every year", if (!is.null(s1$ktax_max) && as.numeric(s1$ktax_max) < 1) paste0(", cap ", 100 * as.numeric(s1$ktax_max), "%") else "", if (!is.null(s1$ktax_first) && as.numeric(s1$ktax_first) >= 0) paste0(", 2026 fixed at ", 100 * as.numeric(s1$ktax_first), "%") else "", ")") else "capital tax (one constant rate)"      # block F: capital tax by year, block E: one constant rate
  d3 <- rbind(long(all, "labour tax (chosen every year)", "tau_l"), long(all, klab, "tau_k"))
  d3$series <- factor(d3$series, levels = c("labour tax (chosen every year)", klab))
  c3 <- c(pal[2], pal[1]); names(c3) <- levels(d3$series)
  g3 <- ggplot(d3, aes(year, value, colour = series, linetype = series)) + geom_line(linewidth = 0.8) + xs + expand_limits(y = 0) +
    facet_grid(cdr ~ iota) +
    scale_colour_manual(values = c3, drop = FALSE) + scale_linetype_manual(values = c("solid", "dashed"), drop = FALSE) +
    labs(x = NULL, y = "tax rate (%)", colour = NULL, linetype = NULL, caption = note, title = "Labour and capital tax rates")
  ggsave(file.path(out, "matrix_taxes.png"), g3, width = 10, height = 7, dpi = 150, bg = "white")

  ## 3b. the same with the carbon tax (= carbon price on residual emissions) added on a right axis in US$/tCO2
  k <- 10^round(log10(max(rows$P_EMI) / max(c(rows$tau_l, rows$tau_k))))      # US$/tCO2 per percentage point: the carbon price is drawn as price / k on the % axis
  d3c <- rbind(d3, transform(long(all, "carbon tax (right axis)", "P_EMI"), value = value / k))
  d3c$series <- factor(d3c$series, levels = c(levels(d3$series), "carbon tax (right axis)"))
  c3c <- c(pal[2], pal[1], pal[3]); names(c3c) <- levels(d3c$series)
  g3c <- ggplot(d3c, aes(year, value, colour = series, linetype = series)) + geom_line(linewidth = 0.8) + xs + expand_limits(y = 0) +
    scale_y_continuous(name = "tax rate (%)", sec.axis = sec_axis(~ . * k, name = "carbon tax = carbon price (US$/tCO2)")) +
    facet_grid(cdr ~ iota) +
    scale_colour_manual(values = c3c, drop = FALSE) + scale_linetype_manual(values = c("solid", "dashed", "dotdash"), drop = FALSE) +
    labs(x = NULL, colour = NULL, linetype = NULL, caption = note, title = "Labour tax, capital tax and carbon tax")
  ggsave(file.path(out, "matrix_taxes_with_carbon_tax.png"), g3c, width = 10, height = 7, dpi = 150, bg = "white")

  cat("figures written to", out, "(matrix_prices.png, matrix_emissions.png, matrix_taxes.png, matrix_taxes_with_carbon_tax.png)\n")
  cat("net-zero year:", paste0(nz$id, " ", nz$year, collapse = ", "), "\n")
}

if (!(what %in% c("tax_vs_price", "panel", "matrix")) && length(args) >= 3) RUN_OVERRIDE <- list(id = what, dir = normalizePath(args[3]))
if (what == "matrix") plot_matrix(args[3]) else if (what == "tax_vs_price") plot_tax_vs_price(args[3]) else if (what == "panel" && args[3] == "A") plot_panel_A() else if (what == "panel") plot_panel(args[3]) else plot_run(what)
