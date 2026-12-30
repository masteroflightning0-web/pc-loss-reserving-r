# P&C Loss Reserving in R: Chain-Ladder and Bootstrap

Independent learning project (July 2026) by Zach Nguyen, a UC Riverside Statistics BS/MS student who has passed SOA Exams P, FM, and SRM. The analysis applies standard actuarial reserving methods to the public RAA triangle from the ChainLadder package. RAA is a public teaching dataset, not client data.

## Data

The Reinsurance Association of America (RAA) triangle is a 10×10 cumulative claims triangle included with ChainLadder. Rows are accident years 1981–1990 and columns are development years 1–10. Amounts are in thousands of dollars ($000s).

## Methods

**Mack chain-ladder.** Volume-weighted age-to-age factors are estimated from the cumulative triangle and used to project unpaid losses to ultimate. The Mack model (`MackChainLadder`, `est.sigma = "Mack"`) reports ultimates and IBNR by accident year, together with the Mack standard error of the total reserve.

**Over-dispersed Poisson bootstrap.** `BootChainLadder` with `process.distr = "od.pois"` and `R = 999` resamples residuals from the chain-ladder fit and rebuilds a predictive distribution of total IBNR. The random seed is set to 42 so the 999 replications are reproducible.

## Results

Mack chain-ladder totals, with the coefficient of variation of IBNR equal to about 51.6%:

| Metric | $000s | $M |
| --- | ---: | ---: |
| Latest diagonal | 160,987 | 160.987 |
| Ultimate losses | 213,122 | 213.122 |
| IBNR reserve | 52,135 | 52.135 |
| Mack standard error | 26,909 | 26.909 |

Bootstrap distribution of total IBNR (`R = 999`, seed 42):

| Metric | $000s | $M |
| --- | ---: | ---: |
| Mean IBNR | 53,448 | 53.448 |
| Standard deviation | 19,320 | 19.320 |
| 75th percentile | 64,873 | 64.873 |
| 95th percentile | 90,900 | 90.900 |
| 95% interval (2.5%–97.5%) | 22,261 – 98,451 | 22.261 – 98.451 |

The bootstrap mean (53,448) sits close to the Mack chain-ladder IBNR (52,135). The bootstrap median is 50,810. The Mack standard error (26,909) is larger than the bootstrap standard deviation (19,320) on this triangle.

### Cumulative development by accident year

![RAA triangle cumulative loss development by accident year](plots/raa_cumulative_development.png)

### Mack chain-ladder diagnostics

![Mack chain-ladder results and residual diagnostics](plots/mack_chain_ladder.png)

### Bootstrap reserve distribution

![Bootstrap distribution of total IBNR with mean, median, and 95% interval](plots/bootstrap_reserve_distribution.png)

## How to run

Install R, then install the required packages and run the script from the repository root:

```r
install.packages(c("ChainLadder", "tidyverse"))
```

```bash
Rscript pc_reserving.R
```

The script prints the triangle, age-to-age factors, Mack summary, and bootstrap quantiles, and writes the three figures in `plots/`.

## Limitations and next steps

This project uses a single public triangle and does not apply a tail factor beyond development year 10. Planned follow-up work is a Bornhuetter-Ferguson comparison and a tail-factor sensitivity check.

## Contact

LinkedIn: [https://www.linkedin.com/in/zach-nguyen-928343294](https://www.linkedin.com/in/zach-nguyen-928343294)

## License

MIT License. Copyright 2026 Zach Nguyen.
