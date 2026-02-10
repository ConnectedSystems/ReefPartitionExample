# Ideally, I'd be able to use the local repo as an editable install but
# for whatever reason devtools refuses to install.
# if (!requireNamespace("devtools", quietly = TRUE)) {
#   install.packages("devtools")
# }
# pkg_path = "path to local repo"
# devtools::install(pkg_path)

remotes::install_github("open-AIMS/ReefPartitionUniversal", ref="package-template")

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
pixel_data <- pixels_restored
pixel_data$UNIQUE_ID <- "23055101104"

# Fill NAs with nearest value
pixel_data <- fill_na_nearest(pixel_data, names(pixel_data))

# Remove columns (filled back in by ReefPartitionAllenAtlas anyway)
pixel_data$Depth_standard <- NULL
pixel_data$depth_standard <- NULL

##############

skater_wrap <- function(x) {
  clusters <- reef_skater(x, site_size=62500, hex_resolution = 11)
  return(clusters)
}

mst_pixels <- cluster_reef_pixels(
  pixel_data,
  habitat_clustering_function = skater_wrap,
  additional_variable_cols = c("depth")
)

# Collate pixels from each site/cluster into polygons
mst_sites <- clustered_pixels_to_polygons(mst_pixels)
plot(mst_sites[, c("site_id", "geometry")])
