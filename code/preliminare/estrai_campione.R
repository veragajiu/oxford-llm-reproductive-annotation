# NOTA (dicembre 2026). Versione preliminare, NON usata per il campione del pilota.
# Il campione delle 29 schede deriva da 06_costruisci_candidati.R e 07_ordina_candidati.R
# (periodi 1925-1966, 1967-1999, 2000-2025, set.seed(1811)).

# =====================================================================
#  Pilota Oxford  -  conteggio ed estrazione casuale degli estratti
#  Vera Gajiu, novembre 2026
#
#  Solo R di base, nessun pacchetto da installare.
#  I testi restano sul computer. Lo script non invia nulla in rete.
#
#  USO
#  1. Metti questo file nella cartella "pilota_oxford".
#  2. Metti tutti i .txt nella sottocartella "testi".
#  3. Prima esecuzione con ESTRAI <- FALSE  (solo conteggi).
#  4. Seconda esecuzione con ESTRAI <- TRUE (estratti), a liste chiuse.
# =====================================================================

# ---------------------------- PARAMETRI ------------------------------
ESTRAI        <- FALSE      # FALSE = solo conteggi, TRUE = anche estratti
SEED          <- 20261110   # seme dell'estrazione casuale, da dichiarare
N_PRINCIPALI  <- 3          # estratti per cella
N_RISERVE     <- 5          # riserve per cella, in ordine casuale
MAX_PER_FONTE <- 2          # massimo di estratti principali per fonte e cella
FINESTRA      <- 200        # parole attorno all'occorrenza
DIST_MIN      <- 250        # distanza minima in parole fra due estratti dello stesso file
CARTELLA      <- "testi"
USCITA        <- "risultati"

PERIODI <- c(P1 = "1925-1959", P2 = "1960-1989", P3 = "1990-2025")

# ----------------- PAROLE DI RICERCA PER CAMPO E PERIODO -------------
# Ogni riga = campo, periodi in cui la forma si cerca, espressione.
# Maiuscole e minuscole sono indifferenti, tranne le sigle.
# Le forme segnate (+) non erano nel documento di procedura. Vedi nota.
t <- function(campo, periodi, forma) data.frame(campo, periodi, forma)
TERMINI <- rbind(
  # maternité
  t("maternite", "P1 P2 P3", "maternit[ée]s?(?! volontaire)"),
  t("maternite", "P1 P2 P3", "maternel(?:le)?s?"),
  t("maternite", "P1 P2 P3", "(?<!grand-)(?<!grand )(?<!grand')(?<!grand’)(?<!belle-)(?<!maison )(?<!maison-)m[èe]res?(?![- ]patrie)"),
  t("maternite", "P3",       "parentalit[ée]s?"),
  # avortement
  t("avortement", "P1 P2 P3", "avort\\p{L}+"),
  t("avortement", "P1",       "abortive?s?"),
  t("avortement", "P1",       "faiseuses? d.anges"),
  t("avortement", "P2 P3",    "interruptions? (?:volontaires? )?de (?:la )?grossesse"),
  t("avortement", "P2 P3",    "(?-i:IVG|I\\.V\\.G\\.)"),
  # grossesse
  t("grossesse", "P1 P2 P3", "grossesses?"),
  t("grossesse", "P1 P2 P3", "enceintes?"),
  t("grossesse", "P1",       "[ée]tat int[ée]ressant"),
  t("grossesse", "P1",       "attend\\p{L}* un (?:enfant|b[ée]b[ée])"),
  t("grossesse", "P3",       "gestations?"),
  t("grossesse", "P3",       "grossesse pour autrui"),
  t("grossesse", "P3",       "(?-i:GPA|G\\.P\\.A\\.)"),
  # contraception
  t("contraception", "P1",       "(?:n[ée]o-? ?)?malthusi\\p{L}+"),
  t("contraception", "P1 P2",    "limitation (?:volontaire )?des naissances"),
  t("contraception", "P1",       "anticonceptionnel\\p{L}*"),
  t("contraception", "P1",       "maternit[ée] volontaire"),
  t("contraception", "P1",       "st[ée]rilit[ée] volontaire"),                    # (+)
  t("contraception", "P2 P3",    "contracepti\\p{L}+"),
  t("contraception", "P2 P3",    "pilules?"),
  t("contraception", "P2 P3",    "st[ée]rilets?"),
  t("contraception", "P2 P3",    "planning familial"),
  t("contraception", "P2",       "(?:r[ée]gulation|contr[ôo]le) des naissances"),  # (+)
  # procréation
  t("procreation", "P1 P2 P3", "procr[ée]\\p{L}+"),
  t("procreation", "P1 P2 P3", "natalit[ée]"),
  t("procreation", "P1 P2 P3", "naissances?"),
  t("procreation", "P1",       "d[ée]natalit[ée]"),
  t("procreation", "P1",       "repopulation"),
  t("procreation", "P3",       "(?-i:PMA|P\\.M\\.A\\.|FIV)"),
  t("procreation", "P3",       "f[ée]condations? in vitro")
)
CAMPI <- c("maternite", "avortement", "grossesse", "contraception", "procreation")

# ------------------ RICONOSCIMENTO DELLE FONTI -----------------------
# Dal nome del file si ricavano fonte, anno, genere e statuto dei diritti.
riconosci <- function(percorso) {
  nm <- tolower(basename(percorso))
  nm <- iconv(nm, "UTF-8", "ASCII", sub = "")        # toglie accenti in ogni forma
  f  <- function(fonte, anno, genere, diritti)
    list(fonte = fonte, anno = anno, genere = genere, diritti = diritti)
  if (grepl("pelletier|femme en lutte|droit a l.?avortement", nm)) return("TARATURA")
  if (grepl("femme dans la vie sociale", nm) && grepl("^(19[0-9]{2})", nm))
    return(f("LFVS", as.integer(substr(nm, 1, 4)), "stampa", "pubblico dominio"))
  if (grepl("deuxie?me sexe", nm))   return(f("Beauvoir_DeuxiemeSexe", 1949L, "saggio", "sotto diritti"))
  if (grepl("petits enfants", nm))   return(f("Rochefort_PetitsEnfants", 1961L, "romanzo", "sotto diritti"))
  if (grepl("gue?rille?res", nm))    return(f("Wittig_Guerilleres", 1969L, "romanzo", "sotto diritti"))
  if (grepl("neuwirth", nm))         return(f("AN_Neuwirth", 1967L, "dibattito parlamentare", "atto ufficiale"))
  if (grepl("veil", nm))             return(f("AN_Veil", 1974L, "dibattito parlamentare", "atto ufficiale"))
  if (grepl("truismes", nm))         return(f("Darrieussecq_Truismes", 1996L, "romanzo", "sotto diritti"))
  if (grepl("nouvelle cause", nm))   return(f("Halimi_NouvelleCause", 1997L, "saggio", "sotto diritti"))
  if (grepl("e?ve?nement", nm))      return(f("Ernaux_Evenement", 2000L, "racconto", "sotto diritti"))
  if (grepl("play ?boy", nm))        return(f("Debre_PlayBoy", 2018L, "romanzo", "sotto diritti"))
  if (grepl("ge?nie lesbien", nm))   return(f("Coffin_GenieLesbien", 2020L, "saggio", "sotto diritti"))
  NULL
}
periodo_di <- function(anno) if (anno <= 1959) "P1" else if (anno <= 1989) "P2" else "P3"

# ------------------------- LETTURA DEI TESTI -------------------------
leggi <- function(percorso) {
  grezzo <- readBin(percorso, "raw", file.size(percorso))
  if (length(grezzo) >= 2 &&
      ((grezzo[1] == 0xff && grezzo[2] == 0xfe) || (grezzo[1] == 0xfe && grezzo[2] == 0xff))) {
    tx <- iconv(list(grezzo), "UTF-16", "UTF-8")
  } else {
    if (length(grezzo) >= 3 && grezzo[1] == 0xef && grezzo[2] == 0xbb && grezzo[3] == 0xbf)
      grezzo <- grezzo[-(1:3)]
    tx <- rawToChar(grezzo[grezzo != 0])
    if (!validUTF8(tx)) tx <- iconv(tx, "windows-1252", "UTF-8", sub = " ")
  }
  Encoding(tx) <- "UTF-8"
  tx <- sub("^﻿", "", tx)
  tx <- gsub("\r\n?", "\n", tx)
  # intestazione di Gallica (in italiano o in francese)
  inizio <- substr(tx, 1, 4000)
  m <- regexpr("(tasso di riconoscimento stimato|taux de reconnaissance estim)[^\n]*\n", inizio, perl = TRUE)
  if (m > 0) tx <- substr(tx, m + attr(m, "match.length"), nchar(tx))
  tx
}

# ------------------------- RICERCA ----------------------------------
cerca <- function(tx, periodo) {
  ris <- list()
  for (k in seq_len(nrow(TERMINI))) {
    if (!grepl(periodo, TERMINI$periodi[k], fixed = TRUE)) next
    espr <- paste0("(?i)(?<![\\p{L}])(?:", TERMINI$forma[k], ")(?![\\p{L}])")
    m <- gregexpr(espr, tx, perl = TRUE)[[1]]
    if (m[1] == -1) next
    ris[[length(ris) + 1]] <- data.frame(
      campo = TERMINI$campo[k], inizio = as.integer(m),
      lung = attr(m, "match.length"),
      forma = tolower(regmatches(tx, list(m))[[1]]))
  }
  if (!length(ris)) return(NULL)
  h <- do.call(rbind, ris)
  h$fine <- h$inizio + h$lung - 1L
  # una forma breve contenuta in una forma lunga viene scartata
  # (es. "grossesse" dentro "interruption de grossesse")
  lunghe <- h[grepl(" ", h$forma), ]
  if (nrow(lunghe)) {
    dentro <- vapply(seq_len(nrow(h)), function(i)
      any(lunghe$inizio <= h$inizio[i] & lunghe$fine >= h$fine[i] & lunghe$lung > h$lung[i]),
      logical(1))
    h <- h[!dentro, ]
  }
  h <- h[!duplicated(h[, c("inizio", "fine")]), ]
  h[order(h$inizio), ]
}

fine_frase <- function(p) grepl("[.!?…][»\"”)]*$", p, perl = TRUE)

finestra <- function(parole, i) {
  n <- length(parole); meta <- FINESTRA %/% 2
  s <- max(1L, i - meta); e <- min(n, i + meta)
  cs <- seq(max(2L, s - 30L), max(2L, min(i - 10L, s + 30L)))
  cs <- cs[fine_frase(parole[cs - 1L])]
  if (length(cs)) s <- cs[which.min(abs(cs - s))]
  ce <- seq(min(n, max(i + 10L, e - 30L)), min(n, e + 30L))
  ce <- ce[fine_frase(parole[ce])]
  if (length(ce)) e <- ce[which.min(abs(ce - e))]
  list(testo = paste(parole[s:e], collapse = " "), n = e - s + 1L)
}

scrivi_csv <- function(df, percorso) {
  tmp <- tempfile()
  write.table(df, tmp, sep = ";", row.names = FALSE, qmethod = "double",
              fileEncoding = "UTF-8", na = "")
  con <- file(percorso, "wb")
  writeBin(as.raw(c(0xef, 0xbb, 0xbf)), con)            # perché Excel legga gli accenti
  writeBin(readBin(tmp, "raw", file.size(tmp)), con)
  close(con)
}

# ============================ ESECUZIONE =============================
if (!isTRUE(l10n_info()[["UTF-8"]]))
  for (loc in c("en_US.UTF-8", "it_IT.UTF-8", "C.UTF-8"))
    if (suppressWarnings(Sys.setlocale("LC_CTYPE", loc)) != "") break
if (!isTRUE(l10n_info()[["UTF-8"]])) stop("R non lavora in UTF-8. Scrivimi questo messaggio.")
if (!dir.exists(CARTELLA)) stop("Non trovo la cartella '", CARTELLA,
  "'. Imposta la cartella di lavoro su quella che contiene questo script.")
dir.create(USCITA, showWarnings = FALSE)
file_txt <- sort(list.files(CARTELLA, pattern = "\\.txt$", recursive = TRUE,
                            full.names = TRUE, ignore.case = TRUE))
if (!length(file_txt)) stop("Nessun file .txt nella cartella '", CARTELLA, "'.")

registro <- list(); occorrenze <- list(); testi <- list()
ignoti <- character(); taratura <- character()
for (p in file_txt) {
  md <- riconosci(p)
  if (is.null(md))               { ignoti   <- c(ignoti, basename(p));   next }
  if (identical(md, "TARATURA")) { taratura <- c(taratura, basename(p)); next }
  tx <- leggi(p)
  per <- periodo_di(md$anno)
  wm <- gregexpr("\\S+", tx, perl = TRUE)[[1]]
  parole <- regmatches(tx, list(wm))[[1]]
  registro[[length(registro) + 1]] <- data.frame(
    file = basename(p), fonte = md$fonte, anno = md$anno, periodo = per,
    genere = md$genere, diritti = md$diritti, n_parole = length(parole))
  h <- cerca(tx, per)
  if (is.null(h)) next
  h$pos_parola <- findInterval(h$inizio, as.integer(wm))
  h$file <- basename(p); h$fonte <- md$fonte; h$anno <- md$anno
  h$periodo <- per; h$genere <- md$genere; h$diritti <- md$diritti
  occorrenze[[length(occorrenze) + 1]] <- h
  if (ESTRAI) testi[[basename(p)]] <- parole
}
registro <- do.call(rbind, registro)
occ <- do.call(rbind, occorrenze)
occ$campo <- factor(occ$campo, levels = CAMPI)
occ$periodo <- factor(occ$periodo, levels = names(PERIODI))

# ---- conteggi (nessun testo, si possono condividere) ----
celle <- expand.grid(campo = CAMPI, periodo = names(PERIODI), stringsAsFactors = FALSE)
celle$anni <- PERIODI[celle$periodo]
celle$n_occorrenze <- 0L; celle$n_fonti <- 0L; celle$dettaglio <- ""
for (r in seq_len(nrow(celle))) {
  x <- occ[occ$periodo == celle$periodo[r] & occ$campo == celle$campo[r], ]
  tb <- sort(table(x$fonte), decreasing = TRUE)
  celle$n_occorrenze[r] <- nrow(x); celle$n_fonti[r] <- length(tb)
  celle$dettaglio[r] <- paste0(names(tb), "=", tb, collapse = "  ")
}
celle <- celle[, c("periodo", "anni", "campo", "n_occorrenze", "n_fonti", "dettaglio")]
forme <- as.data.frame(table(periodo = occ$periodo, campo = occ$campo, forma = occ$forma),
                       stringsAsFactors = FALSE)
forme <- forme[forme$Freq > 0, ]
forme <- forme[order(forme$periodo, forme$campo, -forme$Freq), ]
names(forme)[4] <- "n"
scrivi_csv(celle,    file.path(USCITA, "conteggio_celle.csv"))
scrivi_csv(forme,    file.path(USCITA, "conteggio_forme.csv"))
scrivi_csv(registro, file.path(USCITA, "registro_file.csv"))

# ---- estrazione casuale ----
if (ESTRAI) {
  set.seed(SEED)
  occ <- occ[order(occ$file, occ$inizio), ]            # ordine fisso prima del sorteggio
  occ <- occ[sample(nrow(occ)), ]
  chiave <- paste(occ$periodo, occ$campo)
  n_princ <- list(); n_ris <- list(); presi <- list(); scelti <- list()
  lontano <- function(f, pos) is.null(presi[[f]]) || all(abs(presi[[f]] - pos) >= DIST_MIN)
  for (i in seq_len(nrow(occ))) {
    k <- chiave[i]; o <- occ[i, ]
    pk <- if (is.null(n_princ[[k]])) data.frame(fonte = character(), anno = integer()) else n_princ[[k]]
    rk <- if (is.null(n_ris[[k]])) character() else n_ris[[k]]
    if (nrow(pk) >= N_PRINCIPALI && length(rk) >= N_RISERVE) next
    if (!lontano(o$file, o$pos_parola)) next
    ruolo <- NA
    if (nrow(pk) < N_PRINCIPALI) {
      ok <- sum(pk$fonte == o$fonte) < MAX_PER_FONTE
      if (o$fonte == "LFVS" && any(pk$fonte == "LFVS" & pk$anno == o$anno)) ok <- FALSE
      if (ok) { ruolo <- "principale"
                n_princ[[k]] <- rbind(pk, data.frame(fonte = o$fonte, anno = o$anno)) }
    }
    if (is.na(ruolo) && length(rk) < N_RISERVE && sum(rk == o$fonte) < 3) {
      ruolo <- "riserva"; n_ris[[k]] <- c(rk, o$fonte)
    }
    if (is.na(ruolo)) next
    presi[[o$file]] <- c(presi[[o$file]], o$pos_parola)
    fin <- finestra(testi[[o$file]], o$pos_parola)
    scelti[[length(scelti) + 1]] <- data.frame(
      ruolo = ruolo, periodo = as.character(o$periodo), campo = as.character(o$campo),
      parola_chiave = o$forma, anno = o$anno, fonte = o$fonte, genere = o$genere,
      diritti = o$diritti, file = o$file, posizione_parola = o$pos_parola,
      n_parole = fin$n, testo = fin$testo, valido = "", motivo_scarto = "",
      ordine_sorteggio = i)
  }
  est <- do.call(rbind, scelti)
  est <- est[order(match(est$periodo, names(PERIODI)), match(est$campo, CAMPI),
                   est$ruolo, est$ordine_sorteggio), ]
  sigla <- toupper(substr(est$campo, 1, 3))
  est$id <- paste0(est$periodo, "_", sigla, "_",
                   ifelse(est$ruolo == "principale", "", "R"),
                   ave(seq_len(nrow(est)), est$periodo, est$campo, est$ruolo, FUN = seq_along))
  est <- est[, c("id", setdiff(names(est), "id"))]
  scrivi_csv(est, file.path(USCITA, "estratti.csv"))
}

# ---- verbale dell'esecuzione ----
verb <- c(
  paste("Data:", format(Sys.time(), "%Y-%m-%d %H:%M")),
  paste("R:", R.version.string),
  paste("Estrazione:", if (ESTRAI) "SI" else "NO (solo conteggi)"),
  paste("Seed:", SEED),
  paste("Estratti per cella:", N_PRINCIPALI, " Riserve:", N_RISERVE,
        " Max per fonte:", MAX_PER_FONTE, " Finestra:", FINESTRA,
        " Distanza minima:", DIST_MIN),
  "", paste("File letti:", nrow(registro)),
  paste("File di taratura esclusi dal campione:", length(taratura)), paste("  ", taratura),
  paste("File NON riconosciuti (ignorati):", length(ignoti)), paste("  ", ignoti),
  "", "Parole di ricerca (campo | periodi | espressione):",
  paste("  ", TERMINI$campo, "|", TERMINI$periodi, "|", TERMINI$forma))
writeLines(enc2utf8(verb), file.path(USCITA, "verbale.txt"), useBytes = TRUE)

cat("\nFatto. File letti:", nrow(registro), " Occorrenze:", nrow(occ), "\n")
if (length(ignoti)) cat("ATTENZIONE, file non riconosciuti:\n", paste("  ", ignoti, collapse = "\n"), "\n")
print(reshape(celle[, c("periodo", "campo", "n_occorrenze")], idvar = "campo",
              timevar = "periodo", direction = "wide"), row.names = FALSE)
cat("\nRisultati nella cartella '", USCITA, "'.\n", sep = "")
