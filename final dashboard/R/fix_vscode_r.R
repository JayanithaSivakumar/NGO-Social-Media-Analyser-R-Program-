# VS Code R Configuration Fix

# First, let's verify the correct R installation path
r_path <- "C:/Program Files/R/R-4.5.2/bin/R.exe"
rscript_path <- "C:/Program Files/R/R-4.5.2/bin/Rscript.exe"

cat("Recommended R paths for VS Code configuration:\n")
cat("R executable:", r_path, "\n")
cat("Rscript executable:", rscript_path, "\n")

# Verify these paths exist
if(file.exists(r_path)) {
  cat("✓ R executable found\n")
} else {
  cat("✗ R executable not found\n")
}

if(file.exists(rscript_path)) {
  cat("✓ Rscript executable found\n")
} else {
  cat("✗ Rscript executable not found\n")
}

# Test that the app can load successfully
cat("\n=== Testing App Loading ===\n")
tryCatch({
  source("app.R")
  cat("✓ App.R loads successfully without errors\n")
}, error = function(e) {
  cat("✗ App.R loading failed:", e$message, "\n")
})

cat("\nVS Code R Extension Settings to update:\n")
cat('In VS Code settings.json, ensure these paths are set:\n')
cat('{\n')
cat('  "r.rterm.windows": "', gsub("/", "\\\\", r_path), '",\n', sep = "")
cat('  "r.rpath.windows": "', gsub("/", "\\\\", r_path), '",\n', sep = "")
cat('  "r.rscript.path": "', gsub("/", "\\\\", rscript_path), '"\n', sep = "")
cat('}\n')
