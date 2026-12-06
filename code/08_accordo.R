# Recomputes the human–Qwen agreement figures reported in the README
# from data/annotation/confronto_29_provvisorio.csv.
# Run from the repository root:  Rscript code/08_accordo.R

confronto <- read.csv2("data/annotation/confronto_29_provvisorio.csv",
                       fileEncoding = "UTF-8-BOM", colClasses = "character",
                       check.names = FALSE)
stopifnot(nrow(confronto) == 29)

dimensioni <- c("cadre", "position", "agentivite", "fonction")
risultati <- data.frame(
  dimensione = dimensioni,
  accordo = sapply(dimensioni, function(d)
    sum(confronto[[paste0(d, "_accordo")]] == "sì")),
  confrontabili = sapply(dimensioni, function(d)
    sum(confronto[[paste0(d, "_accordo")]] != "fuori griglia")),
  fuori_griglia = sapply(dimensioni, function(d)
    paste(confronto$id[confronto[[paste0(d, "_accordo")]] == "fuori griglia"],
          collapse = " ")),
  row.names = NULL
)
risultati$percentuale <- round(100 * risultati$accordo / risultati$confrontabili, 1)
print(risultati, row.names = FALSE)
