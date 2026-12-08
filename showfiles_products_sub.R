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
    # Single directory: capture files directly under parent
    files <- list.files(dir_path, all.files = FALSE, full.names = FALSE)
    file_full_paths <- file.path(dir_path, files)
    valid_files <- files[!dir.exists(file_full_paths)]
    
    if (length(valid_files) > 0) {
      allfiles[[length(allfiles) + 1]] <- list(
        dirname = dirs$name,
        dir = dir_path,
        desc = dirs$desc,
        items = as.list(valid_files)
      )
    }
  } else {
    # Nested directories: scan recursively
    # recursive = TRUE finds all subfolders (e.g., "2026" and "2026/11")
    all_subdirs <- list.dirs(dir_path, full.names = FALSE, recursive = TRUE)
    
    # Exclude root (empty string)
    all_subdirs <- all_subdirs[nzchar(all_subdirs)]
    
    for (rel_sub in all_subdirs) {
      sub_dir_path <- file.path(dir_path, rel_sub)
      
      # List only direct files in this leaf directory
      files <- list.files(sub_dir_path, all.files = FALSE, full.names = FALSE)
      file_full_paths <- file.path(sub_dir_path, files)
      valid_files <- files[!dir.exists(file_full_paths)]
      
      # Only record if the folder actually contains files
      if (length(valid_files) > 0) {
        allfiles[[length(allfiles) + 1]] <- list(
          dirname = rel_sub,                    # e.g., "2026/11"
          items = as.list(valid_files),
          desc = paste(dirs$desc, "-", rel_sub), # e.g., "Mean - 2026/11"
          dir = sub_dir_path
        )
      }
    }
  }
}

# Convert to JSON and save
json_output <- toJSON(allfiles, auto_unbox = TRUE, pretty = TRUE)
writeLines(json_output, "product_files.json")
