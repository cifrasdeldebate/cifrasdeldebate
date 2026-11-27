# setup.R
# Copies the graphs of each block into graphs/graficos_web/<block>
# and into the website folder, and the party logos into the website.
# Run once before rendering, and again whenever the graphs change.

source("R/helpers.R", encoding = "UTF-8")

graphs_dir <- file.path(root_dir, "graphs")
web_graphs <- file.path(graphs_dir, "graficos_web")
web_dir    <- file.path(root_dir, "web")

for (b in names(block_graphs)) {
  dir.create(file.path(web_graphs, b), recursive = TRUE, showWarnings = FALSE)
  dir.create(file.path(web_dir, "graficos", b), recursive = TRUE, showWarnings = FALSE)

  for (g in block_graphs[[b]]) {
    svg <- file.path(graphs_dir, paste0(g, ".svg"))
    png <- file.path(graphs_dir, paste0(g, ".png"))
    if (!file.exists(svg)) {
      message("Missing graph: ", svg)
      next
    }
    file.copy(c(svg, png[file.exists(png)]), file.path(web_graphs, b), overwrite = TRUE)
    file.copy(svg, file.path(web_dir, "graficos", b), overwrite = TRUE)
  }
}

dir.create(file.path(web_dir, "logos"), showWarnings = FALSE)
logos <- list.files(file.path(root_dir, "logos"), full.names = TRUE)
file.copy(logos, file.path(web_dir, "logos"), overwrite = TRUE)

message("Done.")
