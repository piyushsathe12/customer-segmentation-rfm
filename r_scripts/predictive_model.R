# Group similar customers (K-Means). Click "Source" to run the whole file.
library(tidyverse)
library(cluster)
dir.create("assets/r_model_plots", recursive = TRUE, showWarnings = FALSE)
df <- read_csv("data/abt_customers.csv")

# Log and scale so that very big spenders do not dominate
x <- scale(cbind(log1p(df$recency_days), log(df$frequency), log(df$monetary)))

# Compare 2 to 8 groups
set.seed(123)
d <- dist(x)
results <- map_dfr(2:8, function(k) {
  km <- kmeans(x, centers = k, nstart = 25, iter.max = 50)
  tibble(k = k, within_ss = km$tot.withinss,
         silhouette = mean(silhouette(km$cluster, d)[, 3]))
})
print(results)

p <- ggplot(results, aes(k, within_ss)) + geom_line() + geom_point() +
  labs(title = "Elbow chart", x = "Number of groups", y = "Within-group spread")
ggsave("assets/r_model_plots/elbow.png", p, width = 7, height = 5)

# Final model
best_k <- 4
set.seed(123)
km <- kmeans(x, centers = best_k, nstart = 25, iter.max = 50)
df$cluster <- km$cluster

# Segment 1 has the highest typical spend
ranking <- df |> group_by(cluster) |> summarise(m = median(monetary)) |>
  arrange(desc(m)) |> pull(cluster)
df$segment <- paste("Segment", match(df$cluster, ranking))

profile <- df |> group_by(segment) |>
  summarise(customers = n(), recency = median(recency_days),
            frequency = median(frequency), total_revenue = sum(monetary),
            monetary = median(monetary))
print(profile)

p2 <- ggplot(df, aes(recency_days, monetary, colour = segment)) +
  geom_point(alpha = 0.4) + scale_y_log10() +
  labs(title = "Customer segments", x = "Days since last purchase", y = "Total spend")
ggsave("assets/r_model_plots/segments.png", p2, width = 8, height = 5)

write_csv(df, "data/scored_customers.csv")
