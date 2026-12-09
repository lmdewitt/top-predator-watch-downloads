library(jsonlite)

types <- list(
  list(name = "latest", desc = "Latest week images", has_subdirs = FALSE),
  list(name = "flyers", desc = "Flyers", has_subdirs = TRUE),
  list(name = "spp_img", desc = "Species Images", has_subdirs = TRUE),
  list(name = "spp_rasters", desc = "Species Rasters", has_subdirs = TRUE),
  list(name = "rasters", desc = "Rasters", has_subdirs = TRUE)
)

upper_dir <- "products"
allfiles <- list()

for (dirs in types) {
  dir_path <- file.path(upper_dir, dirs$name)
  if (!dir.exists(dir_path)) next

  if (!isTRUE(dirs$has_subdirs)) {
    files <- list.files(dir_path, all.files = FALSE, full.names = FALSE)
    valid_files <- files[!dir.exists(file.path(dir_path, files))]

    if (length(valid_files) > 0) {
      allfiles[[dirs$name]] <- list(
        label = dirs$desc,
        has_subdirs = FALSE,
        dir = dir_path,
        items = as.list(valid_files)
      )
    }
  } else {
    all_subdirs <- list.dirs(dir_path, full.names = FALSE, recursive = TRUE)
    all_subdirs <- sort(all_subdirs[nzchar(all_subdirs)], decreasing = TRUE) # Newest first
    
    year_list <- list()
    for (rel_sub in all_subdirs) {
      sub_dir_path <- file.path(dir_path, rel_sub)
      files <- list.files(sub_dir_path, all.files = FALSE, full.names = FALSE)
      valid_files <- files[!dir.exists(file.path(sub_dir_path, files))]

      if (length(valid_files) > 0) {
        # Split "2026/12" into year = "2026" and month = "12"
        parts <- strsplit(rel_sub, "/")[[1]]
        yr <- parts[1]
        mo <- if (length(parts) > 1) parts[2] else "all"

        if (is.null(year_list[[yr]])) {
          year_list[[yr]] <- list(months = list())
        }

        year_list[[yr]]$months[[mo]] <- list(
          dir = sub_dir_path,
          items = as.list(valid_files)
        )
      }
    }

    if (length(year_list) > 0) {
      allfiles[[dirs$name]] <- list(
        label = dirs$desc,
        has_subdirs = TRUE,
        years = year_list
      )
    }
  }
}

json_output <- toJSON(allfiles, auto_unbox = TRUE, pretty = TRUE)
writeLines(json_output, "product_files_github.json")
