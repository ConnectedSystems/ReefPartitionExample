# ReefPartitionExample

Development repository for Reef Partioning.

Assumes working directory is the project root and project structure is as shown in directory
tree below.

The `vh_reefpartition.R` file is the main development file.

```shell
PROJECT_ROOT
│   LICENSE.md
│   README.md  # This file
│
├───data
│   │   GBR10 GBRMP Geomorphic.tif
│   │   hab_pts.rds
│   │   HeronClusterBathy.tif
│   │
│   └───gbr_features
│           GBR_FEATURES.dbf
│           GBR_FEATURES.prj
│           GBR_FEATURES.sbn
│           GBR_FEATURES.sbx
│           GBR_FEATURES.shp
│           GBR_FEATURES.shp.xml
│           GBR_FEATURES.shx
│
└───src
        vh_reefpartition.R  # Main development script
        vh_skater.R         # Helper methods/functions
```
