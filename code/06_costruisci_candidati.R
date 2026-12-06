# Oxford 2026 — Ricerca dei passaggi candidati

fonti <- read.csv2("lavoro/fonti_campione.csv",
                   fileEncoding = "UTF-8", stringsAsFactors = FALSE)
stopifnot(nrow(fonti) == 108, all(file.exists(fonti$percorso)))

# Anno della fonte. Per la rivista si legge dal nome del fascicolo.
nomi <- basename(fonti$percorso)
rivista <- fonti$gruppo == "Rivista"
fonti$anno <- NA_integer_
fonti$anno[rivista] <- as.integer(substr(nomi[rivista], 1, 4))

anni <- c(Beauvoir = 1949, Rochefort = 1961, Neuwirth = 1967,
          Wittig = 1969, Veil = 1974, Darrieussecq = 1996,
          Halimi = 1997, Ernaux = 2000, Debré = 2018, Coffin = 2020)

# Questo confronto riconosce anche gli accenti nei nomi dei file del Mac.
for (autore in names(anni)) {
  # "Debr" riconosce Debré anche se il Mac memorizza l'accento separatamente.
  chiave <- if (autore == "Debré") "Debr" else autore
  trovato <- grepl(chiave, nomi, fixed = TRUE)
  fonti$anno[!rivista & trovato] <- anni[[autore]]
}
if (anyNA(fonti$anno)) {
  stop("Anno da controllare per: ",
       paste(nomi[is.na(fonti$anno)], collapse = ", "))
}

periodi <- c("1925–1966", "1967–1999", "2000–2025")
fonti$periodo <- cut(fonti$anno, breaks = c(1924, 1966, 1999, 2025),
                     labels = periodi)
stopifnot(!anyNA(fonti$periodo))

# Per la contraccezione includiamo anche le due forme storiche già
# incontrate nella rivista. La pertinenza si verifica leggendo il passo.
forme <- c(
  maternité = "maternités?",
  avortement = "avortements?",
  grossesse = "grossesses?",
  contraception = paste0(
    "(?:contraceptions?|anti[-‐‑\\s]*conceptionnel(?:le)?s?",
    "|néo[-‐‑\\s]*malthusianisme)"
  ),
  procréation = "procréations?"
)

blocchi <- list()

for (i in seq_len(nrow(fonti))) {
  righe <- readLines(fonti$percorso[i], encoding = "UTF-8", warn = FALSE)
  numeri <- seq_along(righe)
  
  # Per entrambi i tomi di Beauvoir iniziamo dall'INTRODUCTION.
  # Conserviamo i numeri di riga del TXT originale.
  if (grepl("Beauvoir", nomi[i], fixed = TRUE)) {
    inizio <- which(trimws(righe) == "INTRODUCTION")
    stopifnot(length(inizio) == 1)
    numeri <- numeri[numeri >= inizio]
  }
  
  # Togliamo per intero le tre righe usate nelle prove di calibrazione.
  # È una scelta prudenziale: una riga può contenere anche altre frasi.
  if (grepl("tome 1", nomi[i], fixed = TRUE)) numeri <- setdiff(numeri, 267)
  if (grepl("Neuwirth", nomi[i], fixed = TRUE)) numeri <- setdiff(numeri, 167)
  if (grepl("Ernaux", nomi[i], fixed = TRUE)) numeri <- setdiff(numeri, 179)
  
  for (campo in names(forme)) {
    motivo <- paste0("(*UCP)\\b", forme[[campo]], "\\b")
    posizioni <- gregexpr(motivo, righe[numeri],
                          ignore.case = TRUE, perl = TRUE)
    trovate <- which(vapply(posizioni, function(x) x[1] > 0, logical(1)))
    
    for (j in trovate) {
      riga <- numeri[j]
      pos <- posizioni[[j]]
      fine <- pos + attr(pos, "match.length") - 1
      testo <- righe[riga]
      
      blocchi[[length(blocchi) + 1L]] <- data.frame(
        periodo = as.character(fonti$periodo[i]),
        anno = fonti$anno[i],
        fonte = nomi[i],
        percorso = fonti$percorso[i],
        campo = campo,
        riga = riga,
        posizione = as.integer(pos),
        forma_attestata = substring(testo, pos, fine),
        contesto = substring(testo, pmax(1, pos - 150), fine + 150),
        stringsAsFactors = FALSE
      )
    }
  }
}

stopifnot(length(blocchi) > 0)
candidati <- do.call(rbind, blocchi)
write.csv2(candidati, "lavoro/candidati_occorrenze.csv",
           row.names = FALSE, fileEncoding = "UTF-8")

# Una fonte conta una sola volta per ciascun campo e periodo.
fonti_distinte <- unique(candidati[c("periodo", "campo", "percorso")])
copertura <- with(fonti_distinte, table(
  periodo = factor(periodo, levels = periodi),
  campo = factor(campo, levels = names(forme))
))

write.csv2(as.data.frame.matrix(copertura),
           "risultati/copertura_15_celle.csv", fileEncoding = "UTF-8")
print(copertura)