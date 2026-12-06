# Data dictionary

All CSV files use semicolons as separators and are UTF-8 with a byte-order mark. Column names are in Italian, labels are in French. Paths in the columns `percorso` and `file_risposta_qwen` refer to the original project folder (`testi_originali/`, `lavoro/`, `risultati/`).

## data/annotation/scheda_annotazione_29.csv

One row per annotated excerpt (29 rows). Label definitions are in `CODEBOOK.md`.

| Column | Content |
|---|---|
| `id` | Excerpt identifier, OX01–OX29 |
| `periodo` | Period (1925–1966, 1967–1999, 2000–2025) |
| `anno` | Year of the source |
| `fonte` | Source file name, linked to `data/sources/bibliografia.csv` |
| `percorso` | Path of the source file in the original project folder |
| `campo` | Lexical field (maternité, avortement, grossesse, contraception, procréation) |
| `riga`, `posizione` | Line in the source file and character position of the matched form |
| `forma_attestata` | Form found by the search (for example "grossesse", "anti-conceptionnelles") |
| `contesto` | About 300 characters around the form. Omitted for works under copyright |
| `turno`, `ordine_fonte`, `ordine_lettura` | Position in the random reading order (see `07_ordina_candidati.R`) |
| `frase_bersaglio` | Target sentence or short passage that was annotated |
| `oggetto_posizione` | Object of the stance question, fixed for each excerpt |
| `cadre_umana`, `position_umana`, `agentivite_umana`, `fonction_umana` | Human labels |
| `indizio_…_umana` | Evidence quoted by the human annotator for each label |
| `agente_preciso_umana` | Agent identified by the human annotator, often noting whether it is inferred |
| `cadre_qwen`, `position_qwen`, `agentivite_qwen`, `fonction_qwen` | Qwen labels |
| `indizio_…_qwen`, `agente_preciso_qwen` | Evidence and agent given by Qwen |
| `file_risposta_qwen` | Answer file in the original project folder, when recorded |
| `oggetto_contestazione_umana` | What is contested, when the function is "contester" |
| `precisazione_cadre_umana`, `precisazione_fonction_umana` | Specification when the label is "autre" |
| `precisazione_cadre_qwen`, `precisazione_fonction_qwen` | Same, for Qwen |
| `nota_position_umana` | Note on the stance, for example when it is inferred from context |

For OX02 this table records the repeated run of Qwen. The comparison file uses the first run.

## data/annotation/confronto_29_provvisorio.csv

One row per excerpt (29 rows): `id`, `periodo`, `campo`, `fonte`, the human and Qwen label for each dimension (`…_umana`, `…_qwen`), and the agreement for each dimension (`…_accordo`). Agreement is "sì" when the labels are identical, "no" when they differ and "fuori griglia" when the Qwen label is not one of the options. `code/08_accordo.R` recomputes the figures in the README from this file.

## data/annotation/schede_preparatorie/

Working records for single passages, made before the final table. They contain the target sentence and, for public sources, the surrounding sentences.

## data/candidates/

| File | Content |
|---|---|
| `candidati_occorrenze.csv` | Every occurrence of the search forms in the 108 sources (1319 rows): `periodo`, `anno`, `fonte`, `percorso`, `campo`, `riga`, `posizione`, `forma_attestata`, `contesto` |
| `ordine_lettura_candidati.csv` | One row per source line and cell (1144 rows), in the random reading order, with the columns above plus `turno`, `ordine_fonte`, `ordine_lettura` |
| `proposte_1925_1966.csv`, `proposte_1967_1999.csv`, `proposte_2000_2025.csv` | The 29 selected passages before annotation, one file per period (10, 10 and 9 rows), same columns |

## data/llm/

| File | Content |
|---|---|
| `OXnn_qwen.txt` | Qwen answer used for each excerpt, four lines (cadre, position, agentivité, fonction) |
| `OXnn_Qwen_prompt.txt` | Prompt sent to Qwen. See the README for how each prompt was preserved |
| `OXnn_Qwen_risposta.txt` | Answer file saved at the time, for OX03–OX07 |
| `OX02_Qwen_prima_prompt.txt`, `OX02_Qwen_prima_risposta.txt` | First run of OX02 |
| `OX02_Qwen_ripetizione_prompt.txt`, `OX02_Qwen_ripetizione_risposta.txt`, `OX02_qwen_seconda_prova.txt` | Repeated run of OX02 |

## data/calibration/

Three calibration trials, each with the passage (`PROVA_….csv`, Beauvoir only), the prompt (`_prompt.txt`), the Qwen answer (`_Qwen.txt`), the human annotation (`_annotation.csv`) and the comparison (`_confronto.csv`).

## data/sample/

| File | Content |
|---|---|
| `fonti_campione.csv` | The 108 source files: `gruppo` (Rivista, Opere e dibattiti) and `percorso` |
| `presenze_13_testi.csv` | For each of the 13 books and debates, whether each lexical field occurs (TRUE or FALSE) |
| `copertura_15_celle.csv` | Number of sources with at least one candidate in each period and lexical field |

## data/sources/

| File | Content |
|---|---|
| `bibliografia.csv` | `file_nei_dati`, `autore`, `titolo`, `editore`, `luogo`, `anno`, `statuto` (rights status) for every source |
| `lfvs_fascicoli_gallica.csv` | For each of the 96 issues of *La Femme dans la vie sociale*: file name, date, description, Gallica identifier and URL, rights statement of the BnF |
