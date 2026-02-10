# Ideally, I'd be able to use the local repo as an editable install but
# for whatever reason devtools refuses to install.
# if (!requireNamespace("devtools", quietly = TRUE)) {
#   install.packages("devtools")
# }
# pkg_path = "path to local repo"
# devtools::install(pkg_path)

# remotes::install_github("open-AIMS/ReefPartitionUniversal", ref="package-template")
pkg_path = "../ReefPartitionUniversal"
devtools::install(pkg_path)
# devtools::reload()

library(ReefPartitionAllenAtlas)
library(tidyverse)
library(terra)
library(igraph)
library(sf)
library(h3)

# Note: Assumes current working directory is project root.

# Custom Skater implementation and helper functions
source("src/vh_skater.R")


### Old pixel extraction from VH

data_dir = paste0(getwd(), "/", "data", "/")
hab_fn = paste0(data_dir, "hab_pts.rds")
hab_pts <- readRDS(hab_fn)

pixels_restored <- do.call(rbind, hab_pts) %>%
  mutate(across(where(is.factor), droplevels))

pixels_restored$depth <- pixels_restored$Depth
pixels_restored$depth_standard <- pixels_restored$Depth_standard
cell_data <- pixels_restored
cell_data$UNIQUE_ID <- "23055101104"

# Fill NAs with nearest value
cell_data <- fill_na_nearest(cell_data, names(cell_data))

# Remove columns (filled back in by ReefPartitionAllenAtlas anyway)
cell_data$Depth_standard <- NULL
cell_data$depth_standard <- NULL

##############

skater_wrap <- function(x) {
  clusters <- reef_skater(
    x,
    site_size = 45000,  # 62500,
    hex_resolution = 12,
    additional_variable_cols = c("depth"),
    mst_alpha=1.0,  # increase to place greater weight on variables than geo-positions
    method="euclidean"
  )
  return(clusters)
}

mst_cells <- cluster_reef_pixels(
  cell_data,
  habitat_clustering_function = skater_wrap
)

# Collate pixels from each site/cluster into polygons
mst_sites <- clustered_pixels_to_polygons(mst_cells)
tmp <- mst_cells %>% group_by(site_id) %>% summarise(depth=mean(depth))
mst_sites$depth <- tmp$depth

plot(mst_sites[, c("depth", "geometry")])
