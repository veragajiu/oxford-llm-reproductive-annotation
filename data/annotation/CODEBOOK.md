# Annotation codebook

This codebook describes the four dimensions and the labels used in the pilot. The definitions were written after the annotation, from the labels and evidence recorded in `scheda_annotazione_29.csv`. They describe how the labels were applied in the 29 excerpts. The number in brackets is how many of the 29 human annotations use each label.

## General rules

- **Voice.** The annotation concerns the voice of the text, that is the author, narrator or speaker of the target sentence. When the sentence reports the opinion of someone else (for example the Church in OX27), that opinion is kept apart from the voice of the text.
- **Object of stance.** For each excerpt the object of the stance question is fixed in advance and recorded in the column `oggetto_posizione` (for example "les pratiques anti-conceptionnelles" for OX08). The stance is always stance towards that object, not towards the topic in general.
- **Evidence.** Each label is supported by a short exact quotation (`indizio_…`). It is taken from the target sentence. When it comes from the surrounding text, this is marked as "(contexte)", "(phrase précédente)" or "(phrase suivante)".
- **One label per dimension.** When a case does not fit the grid, "autre" is used. The frame or function is then specified in the column `precisazione_…` or, in brackets, in the evidence column.
- **Inferred stance.** When the stance is inferred from the context rather than stated in the sentence, the column `nota_position_umana` says so (OX05, OX06).
- **Object of contestation.** When the function is "contester", the column `oggetto_contestazione_umana` can record what is contested (OX03).

## Cadre (frame)

The main frame in which the voice of the text presents the object.

| Label | Used when the object is presented in terms of… | Examples |
|---|---|---|
| médical (2) | medicine, medical procedures, medical documents | OX18, OX28 |
| juridique (10) | law, legislation, penalties, crime, legal procedure | OX01, OX03, OX06 |
| moral (5) | moral duty, norm and exception, sacrifice, what is right | OX04, OX15, OX20, OX23 |
| démographique (3) | population, the family as social unit, social "scourges" | OX02, OX08, OX24 |
| droits (4) | individual rights and freedoms, entitlements | OX11, OX12, OX13, OX27 |
| autre (5) | another frame, such as society, economic and social conditions, bodily or sensory experience | OX05, OX14, OX16, OX21, OX26 |
| indéterminé (0) | no frame can be identified | not used |

## Position (stance)

The stance of the voice of the text towards the object recorded in `oggetto_posizione`.

| Label | Used when… | Examples |
|---|---|---|
| favorable (10) | the voice approves of the object or argues for it | OX10, OX11, OX12 |
| défavorable (11) | the voice disapproves of the object or argues against it | OX01, OX02, OX04 |
| ambivalente (0) | the voice expresses both approval and disapproval | not used |
| non exprimée (8) | the target sentence contains no explicit judgement on the object | OX07, OX18, OX21, OX22 |
| indéterminée (0) | the stance cannot be decided | not used |

## Agentivité (agency)

Who or what performs the action named in the agency question. The column `agente_preciso_umana` names the agent and says whether it is named in the sentence or inferred.

| Label | Agent | Examples |
|---|---|---|
| personne concernée (5) | the woman or person directly concerned, including a first-person narrator | OX03, OX04, OX15, OX18 |
| corps médical (1) | physicians, medical research | OX10 |
| État ou institution (9) | the state, the law, public bodies, organisations and associations | OX02, OX09, OX11, OX13 |
| famille ou partenaire (2) | the family or a partner | OX24, OX26 |
| collectif (4) | society or a group that is not an institution, such as feminists or activists | OX01, OX05, OX06, OX12 |
| autre (5) | any other agent, including non-human ones (a bodily process, a desire, a practice) or an individual outside the categories above | OX16, OX20, OX23, OX27 |
| non attribuée (3) | no agent can be identified in the sentence | OX07, OX08, OX25 |

## Fonction (discursive function)

What the voice of the text mainly does in the target sentence.

| Label | The voice… | Examples |
|---|---|---|
| décrire (14) | reports facts or a state of affairs without explicit evaluation | OX02, OX06, OX08, OX09 |
| témoigner (7) | gives an account of lived experience or bears witness, often in the first person | OX07, OX10, OX12, OX16 |
| prescrire (1) | says what should or should not be done | OX04 |
| justifier (3) | gives reasons in support of a practice or a position | OX20, OX24, OX27 |
| contester (3) | criticises or opposes a law, a practice or a state of affairs | OX01, OX03, OX25 |
| autre (1) | another function, specified in `precisazione_fonction_umana` ("informer" in OX05) | OX05 |
| indéterminée (0) | the function cannot be decided | not used |
