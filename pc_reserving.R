# ============================================================
# P&C Loss Reserving: Chain-Ladder Method
# Dataset: RAA (Reinsurance Association of America) triangle
#          - classic public dataset from the ChainLadder package,
#            widely used in CAS Exam 5/6 and industry teaching examples
# ============================================================
library(ChainLadder)
library(tidyverse)

# 1. Load the triangle
# RAA is a 10x10 cumulative loss triangle: accident years
# 1981-1990 (rows) x development years 1-10 (columns), values in $000s.
data(RAA)
raa <- RAA
raa |> print()

# 2. Age-to-age (loss development) factors
ata(raa) |> print()

# 3. Fit the chain-ladder model and project ultimates
cl_model <- MackChainLadder(raa, est.sigma = "Mack")
cl_model |> summary()
cl_model$f |> print()

# 4. Total reserve (IBNR) across all accident years
cl_summary <- summary(cl_model)$ByOrigin
cl_summary |> print()
total_ibnr <- cl_summary |> pull(IBNR) |> sum()
total_ultimate <- cl_summary |> pull(Ultimate) |> sum()
total_reserve_se <- cl_model$Total.Mack.S.E
cat("Total projected ultimate losses: ", round(total_ultimate, 0), "\n")
cat("Total IBNR reserve needed:       ", round(total_ibnr, 0), "\n")
cat("Mack standard error on reserve:  ", round(total_reserve_se, 0), "\n")

# 5. Visualize development pattern
dir.create("plots", showWarnings = FALSE)

png("plots/mack_chain_ladder.png", width = 10, height = 8, units = "in", res = 150)
plot(cl_model)
dev.off()

raa_df <- as.data.frame(raa) |>
  rename(acc_year = origin, dev_year = dev, cum_loss = value)
p_dev <- raa_df |>
  ggplot(aes(x = dev_year, y = cum_loss, color = factor(acc_year))) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 1.5) +
  labs(title = "RAA Triangle: Cumulative Loss Development by Accident Year",
       x = "Development Year", y = "Cumulative Losses ($000s)", color = "Accident Year") +
  theme_minimal()
ggsave("plots/raa_cumulative_development.png", plot = p_dev,
       width = 10, height = 6, dpi = 150)

# 6. Bootstrap the reserve estimate
set.seed(42)
boot_model <- BootChainLadder(raa, R = 999, process.distr = "od.pois")
boot_model |> summary()
pdf(NULL)
plot(boot_model)
dev.off()
quantile(boot_model$IBNR.Totals, c(0.025, 0.5, 0.975)) |> print()

ibnr_boot <- boot_model$IBNR.Totals
boot_mean <- mean(ibnr_boot)
boot_median <- median(ibnr_boot)
boot_q <- quantile(ibnr_boot, c(0.025, 0.975))

png("plots/bootstrap_reserve_distribution.png", width = 10, height = 6, units = "in", res = 150)
hist(ibnr_boot,
     breaks = 30,
     col = "steelblue",
     border = "white",
     main = "Bootstrap Distribution of Total IBNR (R = 999)",
     xlab = "Total IBNR ($000s)",
     ylab = "Frequency")
abline(v = boot_mean, col = "firebrick", lwd = 2)
abline(v = boot_median, col = "darkorange", lwd = 2, lty = 2)
abline(v = boot_q[1], col = "gray30", lwd = 2, lty = 3)
abline(v = boot_q[2], col = "gray30", lwd = 2, lty = 3)
legend("topright",
       legend = c(
         paste0("Mean: ", format(round(boot_mean, 0), big.mark = ",")),
         paste0("Median: ", format(round(boot_median, 0), big.mark = ",")),
         paste0("2.5%: ", format(round(boot_q[1], 0), big.mark = ",")),
         paste0("97.5%: ", format(round(boot_q[2], 0), big.mark = ","))
       ),
       col = c("firebrick", "darkorange", "gray30", "gray30"),
       lty = c(1, 2, 3, 3),
       lwd = 2,
       bty = "n")
dev.off()
