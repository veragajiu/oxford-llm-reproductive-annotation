origine <- "testi_originali/rivista"
destinazione <- "lavoro/rivista"
avviso <- "Il testo visualizzato può comportare"
novembre_1947 <- "45-47/1947-11-01_La Femme dans la vie sociale.txt"

file_rivista <- list.files(origine, pattern = "\\.txt$", recursive = TRUE,
                           ignore.case = TRUE)
stopifnot(length(file_rivista) == 96, novembre_1947 %in% file_rivista)

for (nome in file_rivista) {
  righe <- readLines(file.path(origine, nome), encoding = "UTF-8",
                     warn = FALSE)
  
  if (nome == novembre_1947) {
    testo <- righe
  } else {
    posizione <- which(startsWith(trimws(head(righe, 80)), avviso))
    if (length(posizione) != 1) {
      stop("Controllare l'intestazione di: ", nome)
    }
    testo <- righe[seq_along(righe) > posizione]
  }
  
  if (!any(nzchar(trimws(testo)))) stop("Testo vuoto: ", nome)
  
  uscita <- file.path(destinazione, nome)
  dir.create(dirname(uscita), recursive = TRUE, showWarnings = FALSE)
  writeLines(enc2utf8(testo), uscita, useBytes = TRUE)
}

copie <- list.files(destinazione, pattern = "\\.txt$", recursive = TRUE,
                    ignore.case = TRUE)
stopifnot(setequal(copie, file_rivista))
print(table(dirname(copie)))