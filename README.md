# Can LLMs Read Reproductive Discourse Historically?

**Human-validated annotation of French texts, 1925–2025. Code, annotations and model outputs of a pilot study**

Vera Gajiu (University of Passau · University of Ferrara)

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24919485.svg)](https://doi.org/10.5281/zenodo.24919485)

This repository documents the pilot presented at the *Emerging Digital Methodologies Conference* (Jesus College, University of Oxford, 18 November 2026). The pilot asks whether a small local language model can annotate French reproductive discourse in a historically informed way, by comparing its labels with those of a human annotator.

## Design

| | |
|---|---|
| Excerpts | 29 (OX01–OX29) |
| Periods | 1925–1966 · 1967–1999 · 2000–2025 |
| Lexical fields | maternité · avortement · grossesse · contraception · procréation |
| Dimensions | cadre (frame) · position (stance) · agentivité (agency) · fonction (discursive function) |
| Human annotation | one annotator (the author) |
| Model | Qwen 2.5, 3B parameters, run locally with Ollama |
| Text processing | R (scripts in `code/`) |

Sources are the Catholic-social periodical *La Femme dans la vie sociale* (1931–1947), the National Assembly debates on the Neuwirth law (1967) and the Veil law (1974), and essays and fiction by Beauvoir, Rochefort, Wittig, Darrieussecq, Halimi, Ernaux, Debré and Coffin. Madeleine Pelletier's texts served as background reading and are outside the sample.

## Results (provisional, descriptive)

| Dimension | Agreement | Comparable answers | % |
|---|---|---|---|
| cadre | 12 | 28 | 42.9 |
| position | 16 | 29 | 55.2 |
| agentivité | 11 | 27 | 40.7 |
| fonction | 9 | 29 | 31.0 |

Model labels outside the annotation grid (OX05 cadre, OX02 and OX24 agentivité) are excluded from the denominator. These are descriptive percentages from a pilot with one annotator, not reliability coefficients. `code/08_accordo.R` recomputes them from `data/annotation/confronto_29_provvisorio.csv`.

## Repository structure

```
code/                         R scripts of the pipeline (02–07), script that recomputes the results (08) and RStudio project
code/preliminare/             estrai_campione.R, an earlier sampling script that was NOT used
data/sample/                  list of source files, term presence per text, number of sources with candidates in each of the 15 cells
data/candidates/              all candidate occurrences and the randomised reading order
data/DATA_DICTIONARY.md       description of every table and column
data/annotation/              the 29 annotation records, the human–Qwen comparison and the annotation codebook (CODEBOOK.md)
data/annotation/schede_preparatorie/   preparatory records for single passages
data/llm/                     Qwen prompts and answers per excerpt
data/calibration/             three calibration trials (Beauvoir, Neuwirth debate, Ernaux)
data/sources/                 bibliographic references of all sources, Gallica identifiers of the 96 issues of La Femme dans la vie sociale
corpus/dibattiti_parlamentari/ full text of the 1967 and 1974 National Assembly debates
presentation/                 slides of the Oxford talk
```

CSV files are UTF-8 with a byte-order mark so that spreadsheet programs display accents correctly. In R, read them with `fileEncoding = "UTF-8-BOM"`.

The columns `percorso` and `file_risposta_qwen` give paths in the original project folder (`testi_originali/`, `lavoro/`, `risultati/`). In this repository the model answers are in `data/llm/`.

## How the sample was built

1. `02_prepara_rivista.R` removes the Gallica header from each issue of the periodical.
2. `03_cerca_termini_rivista.R` and `04_presenze_opere.R` count the lexical forms in the periodical and in the other texts.
3. `05_fonti_campione.R` lists the sources of the sample.
4. `06_costruisci_candidati.R` collects every occurrence with its line, position and context.
5. `07_ordina_candidati.R` puts the candidates in a random reading order with `set.seed(1811)`. Excerpts were then read in that order and accepted or rejected by the annotator.

The scripts expect the original folder layout (`testi_originali/` and `lavoro/` next to the scripts). Those folders contain the texts and are not part of this repository.

`code/preliminare/estrai_campione.R` uses other periods (1925–1959, 1960–1989, 1990–2025), another seed and three excerpts per cell. It is kept only as a record of an earlier plan.

## Known limitations

- The prompts were not identical across excerpts. They were refined after the calibration trials, and the amount of context varies.
- Prompt files. The prompts of OX02 (repetition) to OX07 and of the three calibration trials were saved as files at the time. The prompts of OX01 and of the first OX02 run come from Ollama's history of interactive sessions. The prompts of OX08–OX29 were reconstructed after the conference by re-running, without calling the model, the R functions that built them, as recorded in the RStudio console history, with the target sentences of `scheda_annotazione_29.csv`.
- Answer files. For OX02–OX07 the answer files saved at the time are kept (`OXnn_Qwen_risposta.txt`, `OX02_Qwen_prima_risposta.txt`, `OX02_Qwen_ripetizione_risposta.txt`). The files `OXnn_qwen.txt` for OX01–OX07 and OX09 were written later from a chat transcript. For OX03–OX07 they match the original files apart from terminal line breaks. For OX02 the copy differs from the original first answer in the evidence quote of the cadre line. For OX01 and OX09 the transcript copy is the only record.
- The answers of OX08 and OX10–OX29 were copied from the terminal into R and saved from there. In some files an evidence quote that the model repeated on several lines was re-inserted from a single R variable. Where the terminal copy had lost the beginning of the first line, the file starts with "re =" or "=" instead of "Cadre =", and was left unchanged.
- OX02 was run twice. The comparison in `confronto_29_provvisorio.csv` uses the first answer, while `scheda_annotazione_29.csv` records the repetition. The first prompt contains an incomplete list of agency options.
- OX24 was run twice, and only one answer was saved.
- The model (`qwen2.5:3b`, Ollama model digest `sha256:5ee4f07cdb9beadbbb293e85803c569b01bd37ed059d2715faa7bb405f31caa6`) was run with Ollama's default sampling settings. No temperature or seed was set, so the answers are not deterministic, as the two different answers to OX02 show.
- The periodical and the 1974 debates are OCR text. Facsimiles were checked for OX08, OX19 and OX24. The speaker of OX26 is Alexandre Bolo according to the official record of 26 November 1974, although the OCR text alters the name.
- One annotator only. No inter-annotator agreement is available.

## Copyright and what is not included

The full texts of works still under copyright (Beauvoir, Rochefort, Wittig, Darrieussecq, Halimi, Ernaux, Debré, Coffin) are not included. In the CSV files of this repository the context columns (`contesto`, `contesto_precedente`, `contesto_successivo`) are replaced by `[omesso: opera protetta da diritto d'autore]` for those works. Only the target sentence (a short passage for OX28 and OX29), the short textual clues chosen by the annotators, line numbers and, in the prompt files, the one or two sentences of context given to the model are kept, so that each passage can be found in the printed edition. Author, title, publisher and year of publication of every quoted work are given in `data/sources/bibliografia.csv`.

The issues of *La Femme dans la vie sociale* and the texts of Madeleine Pelletier are not redistributed. They are freely readable on Gallica (BnF), whose terms restrict commercial reuse of its digitisations. `data/sources/lfvs_fascicoli_gallica.csv` gives the Gallica identifier of each issue. The local file of the November 1947 issue (no. 202) has no Gallica header, so its identifier was added by hand.

The parliamentary debates in `corpus/dibattiti_parlamentari/` are official records of the French National Assembly (*Journal officiel de la République française, Débats parlementaires*). They are not covered by the licence of this repository.

## Use of generative AI

The R scripts were written with the assistance of general-purpose AI chat assistants, including Claude (Anthropic), on the basis of the author's specifications. The author ran and checked them. The prompts apply the annotation design defined by the author (dimensions, labels and the object of stance for each excerpt), and were written up with the assistance of the same assistants, as part of the R functions that built them. The README and the metadata files describe the author's work and choices, the annotation codebook describes the criteria defined and applied by the author, and the data dictionary describes the author's tables and columns. All were written up with the assistance of Claude, which also helped prepare the other repository files and removed the copyrighted contexts from the CSV files. All annotation decisions, the human labels and the interpretation of the results are the author's. Qwen 2.5 (3B) is the model under evaluation, not a tool used to produce the analysis.

## Licence

Code in `code/` is released under the MIT licence (`LICENSE`). Annotations, model outputs and presentation materials are released under Creative Commons Attribution 4.0 International, with the exceptions listed in `LICENSE-DATA.md`.

## How to cite

The materials are archived on Zenodo. To cite them, use the DOI [10.5281/zenodo.24919485](https://doi.org/10.5281/zenodo.24919485), which covers all versions and resolves to the latest one. Version 1.0.0 has the DOI [10.5281/zenodo.24919486](https://doi.org/10.5281/zenodo.24919486). Citation metadata are in `CITATION.cff`.
