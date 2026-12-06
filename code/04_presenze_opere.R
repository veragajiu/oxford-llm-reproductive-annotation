file_opere <- list.files("testi_originali", pattern = "\\.txt$",
                         full.names = TRUE, recursive = FALSE,
                         ignore.case = TRUE)
stopifnot(length(file_opere) == 13)

termini <- c("maternité", "avortement", "grossesse",
             "contraception", "procréation")

presenze <- data.frame(file = basename(file_opere))

for (termine in termini) {
  modello <- paste0("(*UCP)\\b", termine, "s?\\b")
  presenze[[termine]] <- vapply(file_opere, function(file) {
    righe <- readLines(file, encoding = "UTF-8", warn = FALSE)
    any(grepl(modello, righe, ignore.case = TRUE, perl = TRUE))
  }, logical(1))
}

write.csv2(presenze, "risultati/presenze_13_testi.csv",
           row.names = FALSE, fileEncoding = "UTF-8")

print(presenze, row.names = FALSE)