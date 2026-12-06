file_rivista <- list.files("lavoro/rivista", pattern = "\\.txt$",
                           recursive = TRUE, full.names = TRUE)
stopifnot(length(file_rivista) == 96)

testi <- lapply(file_rivista, readLines, encoding = "UTF-8", warn = FALSE)
termini <- c("maternité", "avortement", "grossesse",
             "contraception", "procréation", "limitation des naissances")

conta_fascicoli <- function(termine) {
  forma <- gsub(" ", "[[:space:]]+", termine, fixed = TRUE)
  modello <- paste0("(*UCP)\\b", forma, "s?\\b")
  presente <- vapply(testi, function(righe) {
    any(grepl(modello, righe, ignore.case = TRUE, perl = TRUE))
  }, logical(1))
  sum(presente)
}

risultato <- data.frame(
  termine = termini,
  fascicoli_su_96 = vapply(termini, conta_fascicoli, integer(1))
)

print(risultato, row.names = FALSE)
