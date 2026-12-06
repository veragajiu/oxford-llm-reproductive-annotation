# Oxford 2026 — Ordine di lettura dei candidati
candidati <- read.csv2("lavoro/candidati_occorrenze.csv",
                       fileEncoding = "UTF-8", stringsAsFactors = FALSE)

# Se il termine ricorre più volte nella stessa riga, conserviamo
# la prima concordanza come punto di accesso a quella riga.
candidati <- candidati[order(candidati$percorso, candidati$riga,
                             candidati$posizione), ]
chiave <- c("periodo", "campo", "percorso", "riga")
righe <- candidati[!duplicated(candidati[chiave]), ]

set.seed(1811)
celle <- split(righe, list(righe$periodo, righe$campo), drop = TRUE)
stopifnot(length(celle) == 15)

ordina_cella <- function(cella) {
  fonti <- sort(unique(cella$percorso))
  fonti <- fonti[sample.int(length(fonti))]
  
  gruppi <- lapply(seq_along(fonti), function(i) {
    gruppo <- cella[cella$percorso == fonti[i], , drop = FALSE]
    gruppo <- gruppo[sample.int(nrow(gruppo)), , drop = FALSE]
    gruppo$turno <- seq_len(nrow(gruppo))
    gruppo$ordine_fonte <- i
    gruppo
  })
  
  ordinate <- do.call(rbind, gruppi)
  ordinate <- ordinate[order(ordinate$turno, ordinate$ordine_fonte), ]
  ordinate$ordine_lettura <- seq_len(nrow(ordinate))
  ordinate
}

lista <- do.call(rbind, lapply(celle, ordina_cella))
rownames(lista) <- NULL

# Salva l’intero ordine, comprese le riserve.
write.csv2(lista, "lavoro/ordine_lettura_candidati.csv",
           row.names = FALSE, fileEncoding = "UTF-8")

# Quante righe distinte possiamo proporre per ogni cella, fino a due?
prime <- lista[lista$ordine_lettura <= 2, ]
print(with(prime, table(periodo, campo)))
cat("\nTotale delle proposte iniziali:", nrow(prime), "\n")

# Mostra per prima la cella contemporanea di procréation.
prima_cella <- prime[prime$periodo == "2000–2025" &
                       prime$campo == "procréation", ]

for (i in seq_len(nrow(prima_cella))) {
  cat("\nProposta", i, "|", prima_cella$fonte[i],
      "| riga", prima_cella$riga[i], "\n",
      prima_cella$contesto[i], "\n")
}