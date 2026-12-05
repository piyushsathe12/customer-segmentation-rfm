# Explore the data. Click "Source" to run the whole file.
library(tidyverse)
dir.create("assets/r_model_plots", recursive = TRUE, showWarnings = FALSE)
df <- read_csv("data/abt_customers.csv")
print(summary(df))

long <- df |> pivot_longer(c(recency_days, frequency, monetary))

# Chart 1: how the three measures are spread
p1 <- ggplot(long, aes(value)) + geom_histogram(bins = 40) +
  facet_wrap(~name, scales = "free") + labs(title = "How R, F and M are spread")
ggsave("assets/r_model_plots/rfm_distributions.png", p1, width = 10, height = 4)

# Chart 2: unusual values
p2 <- ggplot(long, aes(name, value + 1)) + geom_boxplot() + scale_y_log10() +
  labs(title = "Outliers in R, F and M (log scale)", x = "", y = "Value + 1")
ggsave("assets/r_model_plots/rfm_outliers.png", p2, width = 8, height = 5)

# How the three measures move together
print(round(cor(select(df, recency_days, frequency, monetary)), 2))
