###############################################################################
# PS3, Section 3 (Main Result)
# Replication of Acemoglu, Cantoni, Johnson and Robinson (2011),
# "The Consequences of Radical Reform: The French Revolution", AER 101(7):
#   Table 6 (all five columns, plus the reduced form), Figure 1, Figure 2A,
#   and, as a check, Table 3 column 1.
#
# How to run: set the working directory to the folder containing this script
#   (replication_c) and run   Rscript main_result.R
# Input:  ../20100816_replication_dataset.dta  (authors' dataset, not modified)
# Output: tables/table_main.tex   (body of Table 1 of the report)
#         tables/table_main.csv   (same numbers, machine-readable)
#         figures/figure_main.pdf and figures/figure_main.png (Figure 1 of the report)
#         log_main_result.txt     (every number quoted in the text, and all checks)
# Packages (install once): install.packages(c("haven", "fixest", "ggplot2", "sandwich"))
#
# Correspondence with the authors' Stata do-file (20100816_replication.do):
#   areg ..., absorb(id) cluster(id) and xtivreg2 ..., fe cluster(id)  ->  fixest::feols
#   with polity (id) and year fixed effects; [aweight=totalpop1750] -> weights.
#   Standard errors: clustered by polity with fixest's default finite-sample
#   correction G/(G-1) x (N-1)/(N-K). This is the correction in the paper's
#   Panel A (areg). The paper's 2SLS standard errors (xtivreg2 without the
#   option "small") use no correction; we compute that version too, for comparison.
###############################################################################

suppressPackageStartupMessages({
  library(haven)
  library(fixest)
  library(ggplot2)
  library(sandwich)
})

logfile <- "log_main_result.txt"
sink(logfile, split = TRUE)
cat("Run on", format(Sys.time(), "%Y-%m-%d %H:%M"), "|", R.version.string,
    "| fixest", as.character(packageVersion("fixest")),
    "| haven", as.character(packageVersion("haven")),
    "| ggplot2", as.character(packageVersion("ggplot2")),
    "| sandwich", as.character(packageVersion("sandwich")), "\n\n")

# Standard-error convention used throughout (fixest default, stated explicitly)
SSC_MAIN  <- ssc(adj = TRUE, fixef.K = "nested", cluster.adj = TRUE)   # CR1: G/(G-1)(N-1)/(N-K)
SSC_NONE  <- ssc(adj = FALSE, cluster.adj = FALSE)                      # no correction (xtivreg2 default)

###############################################################################
# 1. Data
###############################################################################
raw <- as.data.frame(read_dta("../20100816_replication_dataset.dta"))
dat <- raw[raw$year %in% c(1700, 1750, 1800, 1850, 1875, 1900), ]   # as in the do-file
dat$napoleon <- as.integer(dat$fpresence > 0)                       # treated polities
west <- dat[dat$westelbe == 1, ]

cat("== 1. Data checks ==\n")
cat("Polity-years kept:", nrow(dat), "| polities:", length(unique(dat$id)),
    "| west of the Elbe:", length(unique(west$id)), "\n")
cat("Missing urbanization rates:", sum(is.na(dat$urbrate)), "(",
    paste(dat$name[is.na(dat$urbrate)], dat$year[is.na(dat$urbrate)], collapse = "; "), ")\n")

# 1a. The instrument is years of French presence x post-1800 dummy x year/1000
z_check <- dat$fpresence * (dat$year > 1800) * dat$year / 1000
cat("Max |fpresenceXpostXtrend - fpresence x 1[t>1800] x t/1000| =",
    signif(max(abs(z_check - dat$fpresenceXpostXtrend)), 3), "(float storage)\n")

# 1b. Reform index rebuilt from the coded reform dates (first enactment, suspension,
#     re-enactment; 0 = not applicable): years each reform has been in force, averaged
#     over the four reforms (civil code without the Prussian ALR, abolition of serfdom,
#     agrarian reform, abolition of guilds).
years_in_force <- function(t, first, off, on) {
  a <- ifelse(first > 0 & t > first, pmin(t, ifelse(off > 0, off, t)) - first, 0)
  b <- ifelse(on > 0 & t > on, t - on, 0)
  pmax(a, 0) + b
}
reform_index <- function(p, t) {
  (years_in_force(t, p$ccodenoalr, p$ccodenoalroff, p$ccodenoalron) +
   years_in_force(t, p$agreform1first, p$agreform1off, p$agreform1on) +
   years_in_force(t, p$agreform2first, p$agreform2off, p$agreform2on) +
   years_in_force(t, p$guildsfirst, p$guildsoff, p$guildson)) / 4
}
cat("Max |rebuilt index - yearsref| over all", nrow(raw), "polity-years:",
    max(abs(reform_index(raw, raw$year) - raw$yearsref)), "\n")

w_mean <- function(x, w) { k <- !is.na(x); sum(x[k] * w[k]) / sum(w[k]) }
grp_mean <- function(d, var, yr) w_mean(d[[var]][d$year == yr], d$totalpop1750[d$year == yr])
cat("Table 1 averages (paper: treated 32.41/72.88, control west 16.31/54.46, east 25.1/61.46):\n")
for (g in list(list("treated", dat[dat$napoleon == 1, ]),
               list("control west", dat[dat$napoleon == 0 & dat$westelbe == 1, ]),
               list("control east", dat[dat$westelbe == 0, ]),
               list("control all", dat[dat$napoleon == 0, ])))
  cat(sprintf("  %-13s 1850: %6.2f   1900: %6.2f\n", g[[1]],
              grp_mean(g[[2]], "yearsref", 1850), grp_mean(g[[2]], "yearsref", 1900)))

# 1c. Table 2: weighted mean urbanization by group, west of the Elbe
t2_paper <- rbind(treated = c(6.35, 8.09, 11.75, 14.97, 28.67, 43.55),
                  control = c(5.49, 7.66, 8.45, 12.38, 22.22, 35.60))
yrs <- c(1700, 1750, 1800, 1850, 1875, 1900)
t2_ours <- rbind(treated = sapply(yrs, function(y) grp_mean(west[west$napoleon == 1, ], "urbrate", y)),
                 control = sapply(yrs, function(y) grp_mean(west[west$napoleon == 0, ], "urbrate", y)))
colnames(t2_ours) <- colnames(t2_paper) <- yrs
cat("Table 2 urbanization, west of the Elbe (ours, 3 decimals):\n"); print(round(t2_ours, 3))
cat("Max |ours - paper| (paper rounded to 2 decimals):", round(max(abs(t2_ours - t2_paper)), 3), "\n\n")

###############################################################################
# 2. Table 6: OLS, first stage, reduced form, 2SLS
###############################################################################
cat("== 2. Table 6 ==\n")
paper6 <- data.frame(
  col      = 1:5,
  ols      = c(0.281, 0.281, 0.220, 0.268, 0.191),
  ols_se   = c(0.114, 0.114, 0.122, 0.110, 0.105),
  fs       = c(1.166, NA, 1.116, 1.006, 0.960),
  fs_se    = c(0.107, NA, 0.143, 0.108, 0.145),
  F        = c(119.7, 121.6, 61.85, 87.57, 43.71),
  iv       = c(0.291, 0.321, 0.204, 0.284, 0.193),
  iv_se    = c(0.102, 0.112, 0.124, 0.112, 0.143),
  overid_p = c(NA, 0.328, NA, NA, NA),
  N        = c(74, 74, 69, 109, 109),
  states   = c(13, 13, 12, 19, 19))

Z1 <- "fpresenceXpostXtrend"
Z3 <- c("fpresence1850", "fpresence1875", "fpresence1900")
specs <- list(
  list(col = 1, d = west, weighted = TRUE,  z = Z1),
  list(col = 2, d = west, weighted = TRUE,  z = Z3),
  list(col = 3, d = west, weighted = FALSE, z = Z1),
  list(col = 4, d = dat,  weighted = TRUE,  z = Z1),
  list(col = 5, d = dat,  weighted = FALSE, z = Z1))

ct <- function(m, v, s = SSC_MAIN) {
  x <- coeftable(summary(m, cluster = ~id, ssc = s))
  c(b = unname(x[v, 1]), se = unname(x[v, 2]), p = unname(x[v, 4]))
}

# Hansen J (heteroskedasticity-robust, unclustered), two-step efficient GMM, computed on
# data from which polity and year effects have been partialled out (weighted).
hansen_J <- function(d, z, w) {
  d <- d[!is.na(d$urbrate), ]
  ww <- if (is.null(w)) rep(1, nrow(d)) else d$totalpop1750
  dm <- function(v) demean(as.matrix(v), d[, c("id", "year")], weights = ww) * sqrt(ww)
  Y <- dm(d$urbrate); X <- dm(d$yearsref); Z <- dm(d[, z])
  b1 <- as.numeric(solve(crossprod(Z %*% solve(crossprod(Z), crossprod(Z, X)), X),
                         crossprod(Z %*% solve(crossprod(Z), crossprod(Z, X)), Y)))
  S  <- crossprod(Z * as.numeric(Y - X * b1))
  A  <- t(X) %*% Z %*% solve(S)
  b2 <- as.numeric(solve(A %*% t(Z) %*% X, A %*% t(Z) %*% Y))
  g  <- crossprod(Z, Y - X * b2)
  J  <- as.numeric(t(g) %*% solve(S) %*% g)
  c(J = J, df = length(z) - 1, p = pchisq(J, length(z) - 1, lower.tail = FALSE),
    N = nrow(d), G = length(unique(d$id)))
}

res <- list()
for (s in specs) {
  d  <- s$d
  wf <- if (s$weighted) ~totalpop1750 else NULL
  dd <- d[!is.na(d$urbrate), ]
  zf <- paste(s$z, collapse = " + ")
  ols <- feols(urbrate ~ yearsref | id + year, d, weights = wf)
  fs  <- feols(as.formula(paste("yearsref ~", zf, "| id + year")), dd, weights = wf)
  rf  <- feols(as.formula(paste("urbrate ~", zf, "| id + year")), dd, weights = wf)
  iv  <- feols(as.formula(paste("urbrate ~ 1 | id + year | yearsref ~", zf)), d, weights = wf)
  N <- nobs(iv); G <- length(unique(dd$id))
  # first-stage Wald F for the excluded instrument(s), cluster-robust, same correction
  Fw    <- wald(summary(fs, cluster = ~id, ssc = SSC_MAIN), keep = paste0("^(", paste(s$z, collapse = "|"), ")$"), print = FALSE)
  Fraw  <- wald(summary(fs, cluster = ~id, ssc = SSC_NONE), keep = paste0("^(", paste(s$z, collapse = "|"), ")$"), print = FALSE)$stat
  Fhet  <- wald(summary(fs, vcov = "hetero", ssc = SSC_NONE), keep = paste0("^(", paste(s$z, collapse = "|"), ")$"), print = FALSE)$stat
  r <- list(col = s$col, N = N, G = G,
            ols = ct(ols, "yearsref"),
            fs = if (length(s$z) == 1) ct(fs, s$z) else c(b = NA, se = NA, p = NA),
            fs_se_xtivreg2small = if (length(s$z) == 1) ct(fs, s$z)["se"] * sqrt((N - 7) / (N - 6)) else NA,
            rf = if (length(s$z) == 1) ct(rf, s$z) else c(b = NA, se = NA, p = NA),
            iv = ct(iv, "fit_yearsref"),
            iv_se_nocorr = ct(iv, "fit_yearsref", SSC_NONE)["se"],
            F = Fw$stat, F_p = Fw$p,
            F_statalike = Fraw * (G - 1) / G * (N - 6) / (N - 1),
            F_het_statalike = Fhet * (N - G - (length(s$z) + 5)) / N,
            J = if (length(s$z) > 1) hansen_J(d, s$z, wf) else NULL)
  res[[s$col]] <- r
}

for (r in res) {
  p <- paper6[r$col, ]
  cat(sprintf("\nColumn (%d): N = %d, polities = %d   [paper: N = %d, %d]\n", r$col, r$N, r$G, p$N, p$states))
  cat(sprintf("  OLS          %.4f (%.4f) p=%.3f     [paper %.3f (%.3f)]\n", r$ols["b"], r$ols["se"], r$ols["p"], p$ols, p$ols_se))
  if (!is.na(r$fs["b"]))
    cat(sprintf("  First stage  %.4f (%.4f) p=%.4f   [paper %.3f (%.3f)]; SE with K=6: %.4f\n", r$fs["b"], r$fs["se"], r$fs["p"], p$fs, p$fs_se, r$fs_se_xtivreg2small))
  if (!is.na(r$rf["b"]))
    cat(sprintf("  Reduced form %.4f (%.4f) p=%.3f     [not in paper]; RF/FS = %.4f\n", r$rf["b"], r$rf["se"], r$rf["p"], r$rf["b"] / r$fs["b"]))
  cat(sprintf("  2SLS         %.4f (%.4f) p=%.3f     [paper %.3f (%.3f)]; SE without correction: %.4f\n", r$iv["b"], r$iv["se"], r$iv["p"], p$iv, p$iv_se, r$iv_se_nocorr))
  cat(sprintf("  First-stage F (cluster-robust, CR1): %.2f   [paper %.2f]; Stata-like F: %.2f; robust unclustered Stata-like F: %.2f\n",
              r$F, p$F, r$F_statalike, r$F_het_statalike))
  if (!is.null(r$J))
    cat(sprintf("  Hansen J (robust, unclustered, two-step GMM): J = %.3f, df = %d, p = %.3f   [paper p = %.3f]; J x (N-G)/N gives p = %.3f\n",
                r$J["J"], r$J["df"], r$J["p"], p$overid_p, pchisq(r$J["J"] * (r$J["N"] - r$J["G"]) / r$J["N"], r$J["df"], lower.tail = FALSE)))
}

###############################################################################
# 3. Table body for LaTeX and CSV
###############################################################################
stars <- function(p) if (is.na(p)) "" else if (p < 0.01) "$^{***}$" else if (p < 0.05) "$^{**}$" else if (p < 0.10) "$^{*}$" else ""
f3 <- function(x) ifelse(is.na(x), "", sprintf("%.3f", x))
cell_b  <- function(v) sapply(v, function(x) if (is.na(x["b"])) "" else paste0(f3(x["b"]), stars(x["p"])))
cell_se <- function(v) sapply(v, function(x) if (is.na(x["se"])) "" else paste0("(", f3(x["se"]), ")"))
row <- function(label, cells) paste0(label, " & ", paste(cells, collapse = " & "), " \\\\")
pb  <- function(x, fmt = "%.3f") ifelse(is.na(x), "", paste0("[", sprintf(fmt, x), "]"))

body <- c(
  "\\multicolumn{6}{@{}l}{\\textit{Panel A. OLS}} \\\\",
  row("Reform index", cell_b(lapply(res, `[[`, "ols"))),
  row("", cell_se(lapply(res, `[[`, "ols"))),
  "\\addlinespace",
  "\\multicolumn{6}{@{}l}{\\textit{Panel B. First stage (dependent variable: reform index)}} \\\\",
  row("Instrument $Z_{jt}$", cell_b(lapply(res, `[[`, "fs"))),
  row("", cell_se(lapply(res, `[[`, "fs"))),
  row("$F$-statistic, excluded instrument(s)", sprintf("%.1f", sapply(res, `[[`, "F"))),
  row("\\quad ACJR (2011)", c(pb(paper6$F[1], "%.1f"), pb(paper6$F[2], "%.1f"), pb(paper6$F[3], "%.2f"), pb(paper6$F[4], "%.2f"), pb(paper6$F[5], "%.2f"))),
  "\\addlinespace",
  "\\multicolumn{6}{@{}l}{\\textit{Panel C. Reduced form (dependent variable: urbanization rate; not in ACJR)}} \\\\",
  row("Instrument $Z_{jt}$", cell_b(lapply(res, `[[`, "rf"))),
  row("", cell_se(lapply(res, `[[`, "rf"))),
  "\\addlinespace",
  "\\multicolumn{6}{@{}l}{\\textit{Panel D. 2SLS}} \\\\",
  row("Reform index", cell_b(lapply(res, `[[`, "iv"))),
  row("", cell_se(lapply(res, `[[`, "iv"))),
  row("\\quad ACJR (2011)", f3(paper6$iv)),
  row("", pb(paper6$iv_se)),
  row("Overidentification test, $p$-value", c("", sprintf("%.3f %s", res[[2]]$J["p"], pb(paper6$overid_p[2])), "", "", "")),
  "\\midrule",
  row("Observations", sapply(res, `[[`, "N")),
  row("Polities", sapply(res, `[[`, "G")))
head <- c("\\begin{tabular}{@{}l*{5}{c}@{}}",
          "\\toprule",
          " & \\multicolumn{3}{c}{West of the Elbe} & \\multicolumn{2}{c}{All polities} \\\\",
          "\\cmidrule(lr){2-4}\\cmidrule(l){5-6}",
          " & Weighted & Weighted, & Unweighted & Weighted & Unweighted \\\\",
          " &  & overid. &  &  &  \\\\",
          " & (1) & (2) & (3) & (4) & (5) \\\\",
          "\\midrule")
writeLines(c(head, body, "\\bottomrule", "\\end{tabular}"), "tables/table_main.tex")

csv <- do.call(rbind, lapply(res, function(r) data.frame(
  column = r$col, N = r$N, polities = r$G,
  ols = r$ols["b"], ols_se = r$ols["se"], ols_p = r$ols["p"],
  fs = r$fs["b"], fs_se = r$fs["se"], fs_p = r$fs["p"], F = r$F,
  rf = r$rf["b"], rf_se = r$rf["se"], rf_p = r$rf["p"],
  iv = r$iv["b"], iv_se = r$iv["se"], iv_p = r$iv["p"], iv_se_nocorrection = r$iv_se_nocorr,
  overid_p = if (is.null(r$J)) NA else r$J["p"],
  paper_F = paper6$F[r$col], paper_iv = paper6$iv[r$col], paper_iv_se = paper6$iv_se[r$col],
  paper_overid_p = paper6$overid_p[r$col], row.names = NULL)))
write.csv(csv, "tables/table_main.csv", row.names = FALSE)

###############################################################################
# 4. Numbers used in the interpretation (Section 3.2)
###############################################################################
cat("\n== 4. Interpretation ==\n")
r1 <- res[[1]]
trend_post <- mean(c(1850, 1875, 1900)) / 1000
cat(sprintf("Mean of t/1000 over post-1800 dates: %.3f (range 1.850-1.900)\n", trend_post))
cat(sprintf("First stage per year of French presence after 1800: %.3f x %.3f = %.2f index points; x 19 years = %.1f; x 6 years = %.1f\n",
            r1$fs["b"], trend_post, r1$fs["b"] * trend_post, 19 * r1$fs["b"] * trend_post, 6 * r1$fs["b"] * trend_post))
cat(sprintf("Reduced form per year of French presence after 1800: %.3f x %.3f = %.3f pp; x 19 years = %.1f pp\n",
            r1$rf["b"], trend_post, r1$rf["b"] * trend_post, 19 * r1$rf["b"] * trend_post))
cat(sprintf("Wald ratio RF/FS = %.4f = 2SLS %.4f\n", r1$rf["b"] / r1$fs["b"], r1$iv["b"]))
gap_R_1900 <- grp_mean(west[west$napoleon == 1, ], "yearsref", 1900) - grp_mean(west[west$napoleon == 0, ], "yearsref", 1900)
gap_u <- t2_ours["treated", ] - t2_ours["control", ]
cat(sprintf("Reform-index gap 1900, treated vs control west: %.2f points; x 2SLS = %.2f pp\n", gap_R_1900, gap_R_1900 * r1$iv["b"]))
cat(sprintf("Urbanization gap (treated - control west): 1750 %.2f, 1800 %.2f, 1900 %.2f; change 1750-1900 = %.2f pp; share explained = %.2f\n",
            gap_u["1750"], gap_u["1800"], gap_u["1900"], gap_u["1900"] - gap_u["1750"], gap_R_1900 * r1$iv["b"] / (gap_u["1900"] - gap_u["1750"])))
stata_sd <- function(x, w) { w <- w * length(x) / sum(w); m <- sum(w * x) / length(x)
                             sqrt(sum(w * (x - m)^2) / (length(x) - 1)) }   # Stata summarize, aweights
sd1900 <- stata_sd(west$urbrate[west$year == 1900], west$totalpop1750[west$year == 1900])
cat(sprintf("Weighted SD of urbanization 1900, west (Stata aweights): %.2f (paper Table 2: 13.92); effect/SD = %.2f\n",
            sd1900, gap_R_1900 * r1$iv["b"] / sd1900))
cat(sprintf("Ten more years of all four reforms (10 index points): %.1f pp\n", 10 * r1$iv["b"]))

# Durbin-Wu-Hausman test (control function, Topic 2c): add the first-stage residual
dwh <- function(d, weighted) {
  d <- d[!is.na(d$urbrate), ]
  wf <- if (weighted) ~totalpop1750 else NULL
  d$vhat <- resid(feols(yearsref ~ fpresenceXpostXtrend | id + year, d, weights = wf))
  ct(feols(urbrate ~ yearsref + vhat | id + year, d, weights = wf), "vhat")
}
for (k in list(list(1, west, TRUE), list(3, west, FALSE), list(4, dat, TRUE), list(5, dat, FALSE))) {
  x <- dwh(k[[2]], k[[3]])
  cat(sprintf("DWH column (%d): coefficient on first-stage residual %.3f (%.3f), p = %.2f\n", k[[1]], x["b"], x["se"], x["p"]))
}
cat("Lee, McCrary, Moreira and Porter (2022) threshold for a valid 5% t-test: F > 104.7\n")

###############################################################################
# 5. Check: Table 3, column 1 (reduced form by year)
###############################################################################
cat("\n== 5. Table 3, column 1 ==\n")
t3 <- feols(urbrate ~ fpresence1750 + fpresence1800 + fpresence1850 + fpresence1875 + fpresence1900 | id + year,
            west, weights = ~totalpop1750)
t3c <- coeftable(summary(t3, cluster = ~id, ssc = SSC_MAIN))
print(round(t3c[, 1:2], 4))
cat("Paper: -0.491 [0.249], -0.247 [0.225], -0.160 [0.250], 0.402 [0.326], 0.634 [0.408]\n")
jt <- wald(summary(t3, cluster = ~id, ssc = SSC_MAIN), keep = "^fpresence1(850|875|900)$", print = FALSE)
cat(sprintf("Joint test 1850-1900: F = %.3f, p = %.4f [paper 0.0532]\n", jt$stat, jt$p))

###############################################################################
# 6. Figure 1 of the report: (a) reform index (paper Fig. 1), (b) urbanization (paper Fig. 2A)
###############################################################################
cat("\n== 6. Figure ==\n")
pol <- raw[raw$year == 1750, ]                       # one row per polity: dates, weights, status
annual <- do.call(rbind, lapply(1700:1900, function(t)
  data.frame(year = t, id = pol$id, index = reform_index(pol, t), w = pol$totalpop1750,
             treated = pol$fpresence > 0, westelbe = pol$westelbe == 1)))
gm <- function(s) aggregate(cbind(iw = index * w, w) ~ year, data = annual[s, ], FUN = sum)
fa <- rbind(
  transform(gm(annual$treated), group = "Treatment"),
  transform(gm(!annual$treated), group = "Control (whole sample)"),
  transform(gm(!annual$treated & annual$westelbe), group = "Control (west of the Elbe)"))
fa$value <- fa$iw / fa$w
fa$group <- factor(fa$group, levels = c("Treatment", "Control (whole sample)", "Control (west of the Elbe)"))
cat("Panel (a) values in 1800, 1815, 1850, 1900:\n")
print(reshape(transform(fa[fa$year %in% c(1800, 1815, 1850, 1900), c("year", "group", "value")],
                        value = round(value, 2)),
              idvar = "group", timevar = "year", direction = "wide"), row.names = FALSE)

# Panel (b): weighted means by group and the difference with 95% confidence intervals
# (weighted regression of urbanization on the treatment dummy, one per year,
#  heteroskedasticity-robust HC1 standard errors, t critical values)
fb <- do.call(rbind, lapply(yrs, function(y) {
  s <- west[west$year == y & !is.na(west$urbrate), ]
  m <- lm(urbrate ~ napoleon, data = s, weights = totalpop1750)
  se <- sqrt(vcovHC(m, type = "HC1")[2, 2]); tc <- qt(0.975, df = nrow(s) - 2)
  data.frame(year = y, n = nrow(s), treated = t2_ours["treated", as.character(y)],
             control = t2_ours["control", as.character(y)], diff = unname(coef(m)[2]),
             lo = unname(coef(m)[2]) - tc * se, hi = unname(coef(m)[2]) + tc * se)
}))
print(round(fb, 2))

lt <- c("solid", "dashed", "dotted")
pa <- ggplot(fa, aes(year, value, linetype = group, colour = group)) +
  geom_line(linewidth = 0.6) +
  scale_colour_manual(values = c("black", "grey45", "grey25")) +
  scale_linetype_manual(values = lt) +
  scale_x_continuous(breaks = seq(1700, 1900, 50)) +
  scale_y_continuous(limits = c(0, 80), breaks = seq(0, 80, 20)) +
  labs(title = "(a) Reform index", x = "Year", y = "Reform index", linetype = NULL, colour = NULL) +
  theme_classic(base_size = 9) +
  theme(legend.position = c(0.34, 0.84), legend.background = element_rect(colour = "grey60", linewidth = 0.3),
        legend.key.width = unit(1.6, "lines"), legend.key.height = unit(0.7, "lines"),
        legend.text = element_text(size = 7), legend.margin = margin(1, 4, 2, 2),
        plot.title = element_text(size = 9, face = "plain"))

lb <- rbind(data.frame(year = fb$year, value = fb$treated, group = "Treatment"),
            data.frame(year = fb$year, value = fb$control, group = "Control (west of the Elbe)"),
            data.frame(year = fb$year, value = fb$diff, group = "Difference"))
lb$group <- factor(lb$group, levels = c("Treatment", "Control (west of the Elbe)", "Difference"))
pb_ <- ggplot(lb, aes(year, value, linetype = group, colour = group)) +
  geom_hline(yintercept = 0, linewidth = 0.3, colour = "grey30") +
  geom_errorbar(data = fb, aes(x = year, ymin = lo, ymax = hi), inherit.aes = FALSE,
                width = 4, linewidth = 0.4, colour = "grey30") +
  geom_line(linewidth = 0.6) +
  scale_colour_manual(values = c("black", "grey45", "grey25")) +
  scale_linetype_manual(values = c("solid", "dashed", "longdash")) +
  scale_x_continuous(breaks = seq(1700, 1900, 50)) +
  scale_y_continuous(breaks = seq(-10, 40, 10)) +
  labs(title = "(b) Urbanization rate, west of the Elbe", x = "Year", y = "Urbanization rate (percent)",
       linetype = NULL, colour = NULL) +
  theme_classic(base_size = 9) +
  theme(legend.position = c(0.36, 0.86), legend.background = element_rect(colour = "grey60", linewidth = 0.3),
        legend.key.width = unit(1.6, "lines"), legend.key.height = unit(0.7, "lines"),
        legend.text = element_text(size = 7), legend.margin = margin(1, 4, 2, 2),
        plot.title = element_text(size = 9, face = "plain"))

draw <- function() {
  grid::grid.newpage()
  grid::pushViewport(grid::viewport(layout = grid::grid.layout(1, 2)))
  print(pa,  vp = grid::viewport(layout.pos.row = 1, layout.pos.col = 1))
  print(pb_, vp = grid::viewport(layout.pos.row = 1, layout.pos.col = 2))
}
pdf("figures/figure_main.pdf", width = 6.3, height = 2.9); draw(); invisible(dev.off())
png("figures/figure_main.png", width = 6.3, height = 2.9, units = "in", res = 300); draw(); invisible(dev.off())
cat("\nFigures written. Done.\n")
sink()
