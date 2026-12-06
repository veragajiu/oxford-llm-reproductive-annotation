# Fascicoli già preparati, senza le intestazioni di download di Gallica
rivista <- list.files("lavoro/rivista", pattern = "[.]txt$",
                      recursive = TRUE, full.names = TRUE, ignore.case = TRUE)

# Opere e dibattiti nella cartella principale
opere <- list.files("testi_originali", pattern = "[.]txt$",
                    recursive = FALSE, full.names = TRUE, ignore.case = TRUE)

# La femme en lutte è del 1908.
# Le droit à l’avortement (1913) è già fuori da questo elenco:
# l’originale è in RTF e la copia convertita è in lavoro.
opere <- opere[!grepl("La femme en lutte", basename(opere), fixed = TRUE)]

stopifnot(length(rivista) == 96, length(opere) == 12)

fonti <- data.frame(
  gruppo = c(rep("Rivista", length(rivista)),
             rep("Opere e dibattiti", length(opere))),
  percorso = c(rivista, opere)
)

write.csv2(fonti, "lavoro/fonti_campione.csv",
           row.names = FALSE, fileEncoding = "UTF-8")

print(table(fonti$gruppo))
cat("Totale:", nrow(fonti), "file\n")