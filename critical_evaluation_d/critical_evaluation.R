#install.packages(c("haven", "fixest"))
library(haven)
library(fixest)

dat <- read_dta("20100816_replication_dataset.dta")
# Prepare the baseline sample
dat <- as.data.frame(dat)

d <- subset(dat,
            year %in% c(1700, 1750, 1800, 1850, 1875, 1900) &
              westelbe == 1)

d <- d[complete.cases(d[, c("urbrate", "yearsref",
                            "fpresenceXpostXtrend",
                            "totalpop1750", "id", "year")]), ]

# First-stage regression
first_stage <- feols(
  yearsref ~ fpresenceXpostXtrend | id + year,
  data = d,
  weights = ~totalpop1750,
  cluster = ~id
)

# 2SLS regression
iv_model <- feols(
  urbrate ~ 1 | id + year |
    yearsref ~ fpresenceXpostXtrend,
  data = d,
  weights = ~totalpop1750,
  cluster = ~id
)

# Display coefficients
coef(first_stage)
coef(iv_model)
nobs(iv_model)
# Sensitivity analysis - Part D

psi <- as.numeric(coef(first_stage))
phi <- as.numeric(coef(iv_model))

theta <- c(-0.2, -0.1, 0, 0.1, 0.2, 0.339)

sensitivity <- data.frame(
  Direct_effect = theta,
  IV_bias = theta / psi,
  Adjusted_IV = phi - theta / psi,
  Change_percent = -100 * theta / (psi * phi)
)

print(round(sensitivity, 3))
# Sensitivity analysis plot

plot(
  sensitivity$Direct_effect,
  sensitivity$Adjusted_IV,
  type = "b",
  pch = 19,
  col = "steelblue",
  lwd = 2,
  xlab = "Direct effect of the instrument",
  ylab = "Adjusted IV estimate",
  main = "Sensitivity to Exclusion Restriction"
)

abline(h = 0, col = "red", lty = 2)
abline(h = phi, col = "gray50", lty = 3)
abline(v = 0, col = "gray50", lty = 3)
# Save output files

output <- "."

dir.create(output, showWarnings = FALSE)

write.csv(
  sensitivity,
  file.path(output, "sensitivity_analysis.csv"),
  row.names = FALSE
)

pdf(
  file.path(output, "sensitivity_plot.pdf"),
  width = 7,
  height = 5
)

plot(
  sensitivity$Direct_effect,
  sensitivity$Adjusted_IV,
  type = "b",
  pch = 19,
  col = "steelblue",
  lwd = 2,
  xlab = "Direct effect of the instrument",
  ylab = "Adjusted IV estimate",
  main = "Sensitivity to Exclusion Restriction"
)

abline(h = 0, col = "red", lty = 2)
abline(h = phi, col = "gray50", lty = 3)
abline(v = 0, col = "gray50", lty = 3)

dev.off()