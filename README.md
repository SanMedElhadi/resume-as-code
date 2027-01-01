# resume-as-code

One `resume.json` is the single source of truth for **four** CVs — professional in English, French and German, plus an academic one. A GitHub Action validates the data, renders each with [Typst](https://typst.app), and attaches a PDF to a release on every tag.

No more hunting for which of seven `.docx` files was the current one, and no more updating a certification in one document and forgetting the other.

---

## How it works

```
resume.json ──┬─────────────────────────► merge ─► resume.typ   ─► resume.pdf
              │                              ▲
variants/academic.json ──────────────────────┤  ─► academic.typ ─► academic-cv.pdf
              │                              │
resume.private.json (gitignored, optional) ──┘
```

Three layers, each deep-merged over the one before: the shared core, an optional variant, then private contact details. `scripts/validate.py` checks the result against the schemas before anything renders.

## Four documents, one dataset

Name, education, employment, certifications and languages are identical in both documents, so they live once in `resume.json`. `variants/academic.json` adds what only the academic CV needs — publications, research posts, referees — and overrides what it says differently.

**Arrays replace, they do not concatenate.** A variant that lists `work` is supplying the complete academic version of that section. Anything identical across both belongs in the core and is never repeated.

The academic template also reads flags rather than duplicating data: certificates marked `x_academic: true` are listed individually and the remainder are counted ("Plus 6 further professional certifications"), so that figure can never drift from the real list.

```bash
make cv          # English   -> build/resume.pdf
make fr          # French    -> build/resume-fr.pdf
make de          # German    -> build/resume-de.pdf
make academic    # academic  -> build/academic-cv.pdf
make all         # all four
```

### Translations

`variants/fr.json` and `variants/de.json` translate the professional CV. They carry no new facts — dates, certifications and employers come from `resume.json`, so a new certification is added once and appears in all four documents.

Two things make a translated CV a data change rather than a template fork:

- **`x_lang`** sets the document language, so Typst hyphenates and quotes correctly.
- **`x_labels`** holds every word the *template itself* contributes — section headings, month abbreviations, "Present". Anything a variant omits falls back to the English defaults in `templates/lib.typ`.

Adding a language means one file in `variants/` and one line in the Makefile. No template is copied.

**On photos and dates of birth:** a German `Lebenslauf` traditionally carries a photo, date of birth and marital status, and some smaller employers still expect them. None are included here. They are unnecessary for remote and international applications, several countries' employers actively avoid receiving them, and leaving them out keeps one document usable everywhere. Add them per-variant if a specific employer asks.

Typst's `json()` function reads the merged data at compile time, so there is no code generating the document — the template *is* the layout and the JSON *is* the content. Editing the data is editing the CV.

## Contact details stay out of the repository

This repo is public; a phone number and email address sitting in a JSON file are easy pickings for scrapers. So `resume.json` carries no contact fields. They live in `resume.private.json`, which is gitignored and deep-merged over the public file at build time.

```bash
cp resume.private.example.json resume.private.json   # then fill it in
```

For CI, paste that same file into a repository secret named `RESUME_PRIVATE_JSON` (Settings → Secrets and variables → Actions). The workflow writes it back before building, so released PDFs carry the contact line. Without the secret the build still succeeds — the PDF just has no contact details.

### Other people's contact details are a separate matter

A repository secret keeps data out of the **source**. It does not keep it out of the **output**: a tagged build attaches its PDF to a public GitHub release, which anyone can download. The secret is therefore the right place for my own phone number — I have decided to publish that — and the wrong place for a referee's address, which is not mine to publish.

So referee names appear on the academic CV, their addresses do not. `scripts/validate.py` enforces it: an `x_email` under `references[]` is a warning on a local build and a **hard failure on a release tag**. If a specific application needs full referee details, put them in `resume.private.json`, run `make academic` locally, and send that PDF directly — never tag it.

Ask a referee before listing them at all.

## Data format

[JSON Resume](https://jsonresume.org) — an open standard with a published schema, so the same file works with other tooling and themes.

What the standard does not model is added in an `x_` namespace:

| Extension | Where | Why |
|---|---|---|
| `x_engagements` | inside `work[]` | Named engagements within one role, each with its own highlights — JSON Resume allows only a flat `highlights` list |
| `x_group` | inside `certificates[]` | The heading a certificate is listed under, e.g. "Salesforce" |
| `x_credentialId`, `x_expires` | inside `certificates[]` | Verification numbers and expiry dates |
| `x_note` | inside `education[]` | A line of detail under a degree |
| `x_availability` | inside `basics` | Working arrangement, e.g. "Remote · UTC+1" |
| `x_lang`, `x_labels` | root | Document language and every word the template itself contributes |
| `x_trailhead` | root | Salesforce Trailhead rank and badge counts |
| `x_research` | root | Research posts — `work` is used for employment, and academic CVs list research separately |
| `x_authors`, `x_citation`, `x_doi`, `x_translation` | inside `publications[]` | Proper citation rendering; `publications` itself is standard |
| `x_academic` | inside `certificates[]` | List this one on the academic CV; the rest are counted |
| `x_thesis`, `x_supervisors`, `x_laboratory`, `x_grade` | inside `education[]` | Thesis detail an academic CV needs |
| `x_research_interests`, `x_publication_metrics` | inside `basics` | Opening paragraph and the citation counts line |
| `x_email` | inside `references[]` | `references` is standard but carries only name and text |

Certifications themselves use the standard `certificates` array rather than a custom one.

> The upstream schema sets `additionalProperties: false` at the root, so root-level `x_` keys are removed from a copy before it is checked against the standard, then validated separately against `schema/extensions.schema.json`. Inside array items the standard permits extra properties, so per-item `x_` fields need no special handling.

## Usage

```bash
pip install -r requirements.txt

make all                # build both PDFs
make cv / make academic # build one
make validate           # check the core against both schemas
make validate-academic  # check the merged academic document
make watch              # rebuild the professional CV on every save
make watch-academic     # same for the academic one
```

Typst is a single binary with no TeX installation behind it — [install it](https://github.com/typst/typst/releases) or let the Action do it.

## Drafts vs releases

`TODO` placeholders are reported but allowed on branches and pull requests, so unfinished edits can be committed safely. A **tagged** build runs `--strict` and fails if any placeholder survives — a release can never ship a CV with the word TODO in it.

Each document has its own tag prefix, and a tag strict-validates only the document it publishes. An unfilled placeholder in the academic variant therefore never blocks the professional release:

```bash
git tag v2027.01 && git push --tags            # English CV
git tag fr-v2027.01 && git push --tags         # French CV
git tag de-v2027.01 && git push --tags         # German Lebenslauf
git tag academic-v2027.01 && git push --tags   # academic CV
```

## Layout

```
resume.json                      shared core — identity, education, work, certs
variants/academic.json           publications, research posts, referees
variants/fr.json                 French translation + labels
variants/de.json                 German translation + labels
resume.private.json              contact details (gitignored; not in the repo)
resume.private.example.json      template for the above
schema/
  jsonresume.schema.json         upstream standard, vendored so builds never
                                 depend on the network
  extensions.schema.json         the x_ namespace
templates/lib.typ                theme, helpers, page setup, default labels
templates/resume.typ             professional layout
templates/academic.typ           academic layout
scripts/merge.py                 core + variant + private -> build/*.data.json
scripts/validate.py              both schema checks + placeholder reporting
.github/workflows/resume.yml     validate → build both → attach to release
```

## Styling

Everything visual lives in `templates/lib.typ`, shared by both documents. The accent colour is one line near the top:

```typst
#let accent = rgb("#00A1E0")
```

Section order follows the `#if` blocks in each template; any section whose data is absent is skipped, so an empty `certificates` array simply produces no Certifications heading.
