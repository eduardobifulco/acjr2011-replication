###############################################################################
# PS4 website: data for the interactive table and for the map's reform view
#
# Input:  ../20100816_replication_dataset.dta  (authors' dataset, not modified)
# Output: ../docs/site-data.js       (numbers read by docs/index.html and docs/french-rule-map.html)
#         site_data_log.txt           (every number shown on the website, and the checks)
# Run:    set the working directory to website/ and run  Rscript build_site_data.R
###############################################################################
suppressPackageStartupMessages({
  library(haven)
  library(fixest)
})
sink("site_data_log.txt", split = TRUE)
cat("Run on", format(Sys.time(), "%Y-%m-%d %H:%M"), "|", R.version.string,
    "| fixest", as.character(packageVersion("fixest")),
    "| haven", as.character(packageVersion("haven")), "\n\n")

raw <- as.data.frame(read_dta("../20100816_replication_dataset.dta"))
dat <- raw[raw$year %in% c(1700, 1750, 1800, 1850, 1875, 1900), ]   # as in the authors' do-file
SSC <- ssc(adj = TRUE, fixef.K = "nested", cluster.adj = TRUE)       # same convention as the PS3 report

###############################################################################
# 1. Table 3 of ACJR (2011): urbanization on years of French presence x year,
#    polity and year fixed effects, standard errors clustered by polity
###############################################################################
cat("== 1. Table 3 (urbanization in Germany), four columns ==\n")
terms <- paste0("fpresence", c(1750, 1800, 1850, 1875, 1900))
fml <- as.formula(paste("urbrate ~", paste(terms, collapse = " + "), "| id + year"))
specs <- list(
  list(key = "west_w", sample = "west", weighted = TRUE),
  list(key = "west_u", sample = "west", weighted = FALSE),
  list(key = "all_w",  sample = "all",  weighted = TRUE),
  list(key = "all_u",  sample = "all",  weighted = FALSE))
# Published values (ACJR 2011, Table 3), for the check
paper <- list(
  west_w = list(b = c(-0.491, -0.247, -0.160, 0.402, 0.634), se = c(0.249, 0.225, 0.250, 0.326, 0.408), p = 0.0532),
  west_u = list(b = c(-0.252, -0.0425, 0.0332, 0.354, 0.529), se = c(0.172, 0.153, 0.153, 0.295, 0.401), p = 0.463),
  all_w  = list(b = c(-0.488, -0.268, -0.221, 0.266, 0.503), se = c(0.235, 0.227, 0.249, 0.303, 0.376), p = 0.0205),
  all_u  = list(b = c(-0.197, -0.0471, -0.0235, 0.252, 0.506), se = c(0.164, 0.178, 0.181, 0.299, 0.423), p = 0.214))
t3 <- list()
for (s in specs) {
  d <- if (s$sample == "west") dat[dat$westelbe == 1, ] else dat
  m <- if (s$weighted) feols(fml, d, weights = ~totalpop1750) else feols(fml, d)
  sm <- summary(m, cluster = ~id, ssc = SSC)
  ct <- coeftable(sm)
  jt <- wald(sm, keep = "^fpresence1(850|875|900)$", print = FALSE)
  t3[[s$key]] <- list(sample = s$sample, weighted = s$weighted,
                      b = unname(round(ct[terms, 1], 5)), se = unname(round(ct[terms, 2], 5)),
                      p = unname(round(ct[terms, 4], 4)),
                      n = nobs(m), polities = length(unique(d$id[!is.na(d$urbrate)])),
                      p_joint = round(jt$p, 4),
                      tcrit = round(qt(0.975, length(unique(d$id[!is.na(d$urbrate)])) - 1), 3),
                      paper_b = paper[[s$key]]$b, paper_se = paper[[s$key]]$se, paper_p = paper[[s$key]]$p)
  pp <- paper[[s$key]]
  cat(sprintf("\n%s: N = %d, polities = %d, joint p after 1800 = %.4f [paper %.4f]\n",
              s$key, nobs(m), t3[[s$key]]$polities, jt$p, pp$p))
  print(data.frame(term = terms, b = round(ct[terms, 1], 4), se = round(ct[terms, 2], 4),
                   paper_b = pp$b, paper_se = pp$se), row.names = FALSE)
  cat(sprintf("Max |b - paper| = %.4f; max |se - paper| = %.4f\n",
              max(abs(ct[terms, 1] - pp$b)), max(abs(ct[terms, 2] - pp$se))))
}

# Numbers used in the answer to question 1 (column 1, year 1875)
b75 <- t3$west_w$b[4]; se75 <- t3$west_w$se[4]
cat(sprintf("\nQuestion 1: b(1875) = %.4f, se = %.4f, t = %.3f; x 19 years = %.2f pp; x 6 years = %.2f pp; t(12) critical value = %.3f\n",
            b75, se75, b75 / se75, 19 * b75, 6 * b75, qt(0.975, 12)))

###############################################################################
# 2. Reforms in force, year by year, for the map (same coding as the reform index)
#    In force in year t if enacted in or before t and not suspended, or re-enacted in or before t.
#    Civil code: excluding the Prussian ALR, as in the authors' index; 1900 = the German Civil Code (BGB).
###############################################################################
cat("\n== 2. Reforms in force ==\n")
pol <- raw[raw$year == 1750, ]
reforms <- list(code   = c("ccodenoalr", "ccodenoalroff", "ccodenoalron"),
                serf   = c("agreform1first", "agreform1off", "agreform1on"),
                dues   = c("agreform2first", "agreform2off", "agreform2on"),
                guilds = c("guildsfirst", "guildsoff", "guildson"))
in_force <- function(t, first, off, on)
  (first > 0 & t >= first & (off == 0 | t < off)) | (on > 0 & t >= on)
dates <- lapply(seq_len(nrow(pol)), function(i)
  c(list(name = pol$name[i], fp = pol$fpresence[i], west = pol$westelbe[i]),
    lapply(reforms, function(v) unname(unlist(pol[i, v])))))
yrs <- c(1790, 1800, 1810, 1815, 1820, 1830, 1850, 1870, 1900)
cnt <- sapply(yrs, function(t) rowSums(sapply(reforms, function(v) in_force(t, pol[[v[1]]], pol[[v[2]]], pol[[v[3]]]))))
colnames(cnt) <- yrs; rownames(cnt) <- pol$name
print(cnt)
# Consistency with the reform index used in the regressions
years_in_force <- function(t, first, off, on) {
  a <- ifelse(first > 0 & t > first, pmin(t, ifelse(off > 0, off, t)) - first, 0)
  b <- ifelse(on > 0 & t > on, t - on, 0)
  pmax(a, 0) + b
}
idx <- (years_in_force(raw$year, raw$ccodenoalr, raw$ccodenoalroff, raw$ccodenoalron) +
        years_in_force(raw$year, raw$agreform1first, raw$agreform1off, raw$agreform1on) +
        years_in_force(raw$year, raw$agreform2first, raw$agreform2off, raw$agreform2on) +
        years_in_force(raw$year, raw$guildsfirst, raw$guildsoff, raw$guildson)) / 4
cat("Check: max |index rebuilt from these dates - yearsref| =", max(abs(idx - raw$yearsref)), "\n")
lost <- pol$name[apply(sapply(1790:1900, function(t) rowSums(sapply(reforms, function(v)
          in_force(t, pol[[v[1]]], pol[[v[2]]], pol[[v[3]]])))), 1, function(x) any(diff(x) < 0))]
cat("Polities that lose at least one reform at some point:", paste(lost, collapse = "; "), "\n")

###############################################################################
# 3. Write docs/site-data.js
###############################################################################
js <- function(x) {
  if (is.list(x)) {
    if (!is.null(names(x)) && all(names(x) != ""))
      return(paste0("{", paste0('"', names(x), '":', vapply(x, js, ""), collapse = ","), "}"))
    return(paste0("[", paste(vapply(x, js, ""), collapse = ","), "]"))
  }
  if (is.character(x)) { v <- paste0('"', gsub('"', '\\\\"', x), '"') }
  else if (is.logical(x)) { v <- ifelse(x, "true", "false") }
  else { v <- format(x, scientific = FALSE, trim = TRUE, drop0trailing = TRUE) }
  if (length(x) == 1) v else paste0("[", paste(v, collapse = ","), "]")
}
out <- list(table3 = t3, years = c(1750, 1800, 1850, 1875, 1900), reforms = dates)
writeLines(c("// Generated by website/build_site_data.R from the authors' dataset. Do not edit by hand.",
             paste0("window.SITE_DATA = ", js(out), ";")), "../docs/site-data.js")
cat("\nWrote ../docs/site-data.js\n")
sink()
