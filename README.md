# DA II Capstone — Shakiru Muraina (MMBA 8, LBS)

**Course:** Data Analytics II (Prof Bongo Adi · April 2026)
**Assessment:** Capstone Case Study (final exam, 100 marks + 5 GitHub bonus)
**Case Study chosen:** CS1 — Exploratory & Inferential Analytics
**Data source:** Bvndle Loyalty Limited (VFD Group portfolio company), user-level extract
**Tooling:** R only, Quarto in RStudio, rendered to self-contained HTML
**Published artefact:** https://rpubs.com/Shakor_/bvndle-habit-loop

## Important — data exclusion notice

Bvndle is a commercially sensitive Nigerian fintech, and the underlying user-level data is shared with this submission under a project-scoped academic-use arrangement that does **not** permit public distribution of row-level records.

This repository is therefore public for source-code review and academic-integrity audit, but the row-level CSV files are **excluded** from the commit:

- `data/raw/user_details_2.csv`, `data/raw/user_coins_dets_2.csv` — gitignored
- `data/clean/bvndle_users_anon.csv` — gitignored

What is included in this repo: every line of source code (`DA2-Capstone.qmd`, `R/00-clean.R`, `styles.css`), the fully rendered HTML artefact (`DA2-Capstone.html` — every figure, table, and coefficient is visible there), all narrative documentation (briefs, viva sheet), and this README.

For methodology review without the data, **read the rendered analysis at the RPubs URL above**. For an audit-level reproduction from raw data, the cleaned CSV is available on request to the author (`murainashakiru@gmail.com`), subject to Bvndle's data-sharing terms. Section 3.6 of the submission document records the data-sharing arrangement in full.

## Folder layout

```
Exam/
├── DA2-Capstone.Rproj            ← open in RStudio
├── DA2-Capstone.qmd              ← the submission source document
├── DA2-Capstone.html             ← the rendered artefact
├── styles.css                    ← Bvndle palette + Quarto overrides
├── R/
│   └── 00-clean.R                ← canonical raw → clean pipeline
├── 01-data-request-brief.md      ← brief delivered to Bvndle's data team
├── Bvndle_Data_Request_Brief.docx/.pdf  ← formatted versions of the brief
├── 02-viva-voce-cheat-sheet.md   ← defence preparation notes
├── DA2_Tutorial_Guide.pdf        ← Prof Adi's tutorial
├── RPubs - MMBA-8-DA-II.pdf      ← assessment brief
├── data/
│   ├── raw/                      ← (gitignored — see exclusion notice)
│   └── clean/                    ← (gitignored — see exclusion notice)
└── output/                       ← (gitignored — local renders)
```

## How to open the project

1. Double-click `DA2-Capstone.Rproj` — RStudio opens with the working directory set to this folder.
2. In the Files pane, open `DA2-Capstone.qmd`.
3. To render: click **Render** (top of editor). Requires the cleaned data file at `data/clean/bvndle_users_anon.csv` — see the exclusion notice above.

## Required R packages

```r
install.packages(c(
  "tidyverse","skimr","janitor","scales","patchwork",
  "ggcorrplot","corrplot","broom","car","effectsize",
  "rstatix","gtsummary","knitr","kableExtra","here"
))
```

## Submission checklist

- [x] Section 1: Executive Summary
- [x] Section 2: Professional Disclosure
- [x] Section 3: Data Collection & Sampling
- [x] Section 4: Data Description
- [x] Section 5: EDA — 2+ data-quality issues handled
- [x] Section 6: Visualisation — 5 plots + composite, single story
- [x] Section 7: Hypothesis Testing — 2 hypotheses with effect sizes
- [x] Section 8: Correlation matrix + heatmap
- [x] Section 9: Logistic regression + diagnostics
- [x] Section 10: Integrated Findings
- [x] Section 11: Limitations & Further Work
- [x] References (APA 7)
- [x] AI Usage Statement
- [x] Rendered to self-contained HTML
- [x] Published to RPubs: https://rpubs.com/Shakor_/bvndle-habit-loop
- [ ] Pushed to public GitHub: __________________
- [x] Viva voce cheat sheet prepared (`02-viva-voce-cheat-sheet.md`)
