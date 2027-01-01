// academic.typ — the academic CV.
//
//   make academic        (merge with variants/academic.json + compile)
//
// Same data core as the professional CV, different emphasis: research before
// employment, publications in full, no marketing summary, no page limit.
// Theme and helpers live in lib.typ and are shared with resume.typ.

#import "lib.typ": *

#let data = json("/build/academic.data.json")

#show: conf.with(data, kind: "Academic CV")

#header(data)

// ── Research interests ───────────────────────────────────────────────────────
#let interests = field(data.basics, "x_research_interests")
#if interests != none and interests != "" [
  #section("Research Interests")
  #text(9.5pt, interests)
]

// ── Education ────────────────────────────────────────────────────────────────
// First in an academic CV, and with the thesis and supervisors spelled out.
#let education = field(data, "education", fallback: ())
#if education.len() > 0 [
  #section("Education")
  #for e in education [
    #let area = field(e, "area", fallback: "")
    #entry(
      [
        #text(10.5pt, weight: "bold", field(e, "studyType", fallback: "") + if area != "" { " · " + area } else { "" })
        #v(-3pt)
        #text(9.5pt, fill: muted, field(e, "institution", fallback: ""))
      ],
      date-range(field(e, "startDate"), field(e, "endDate")),
    )
    #let note = field(e, "x_note")
    #if note != none and note != "" [
      #v(1pt)
      #text(9pt, note)
    ]
    #let grade = field(e, "x_grade")
    #if grade != none and grade != "" [
      #v(1pt)
      #text(9pt, [*Final grade:* #grade])
    ]
    #let thesis = field(e, "x_thesis")
    #if thesis != none and thesis != "" [
      #v(2pt)
      #text(9pt, [*Thesis.* #emph(thesis)])
    ]
    #let sup = field(e, "x_supervisors", fallback: ())
    #if sup.len() > 0 [
      #v(1pt)
      #let lab = field(e, "x_laboratory")
      #let tail = if lab != none and lab != "" { ", " + lab } else { "" }
      #text(9pt, [*Supervisors:* #(sup.join(", ") + tail)])
    ]
    #v(5pt)
  ]
]

// ── Research experience ──────────────────────────────────────────────────────
#let research = field(data, "x_research", fallback: ())
#if research.len() > 0 [
  #section("Research Experience")
  #for r in research [
    #entry(
      [#text(10.5pt, weight: "bold", field(r, "position", fallback: ""))],
      date-range(field(r, "startDate"), field(r, "endDate")),
    )
    #v(-1pt)
    #let org = field(r, "organization", fallback: "")
    #let loc = field(r, "location")
    #text(9.5pt, fill: muted, org + if loc != none and loc != "" { ", " + loc } else { "" })
    #let with = field(r, "x_with")
    #if with != none and with != "" [
      #v(1pt)
      #text(9pt, fill: muted, "With " + with)
    ]
    #bullets(field(r, "highlights"))
    #v(5pt)
  ]
]

// ── Publications ─────────────────────────────────────────────────────────────
// Numbered within each group, newest first, with the DOI spelled out so the
// entry stays verifiable when the CV is read on paper.
#let pubs = field(data, "publications", fallback: ())
#if pubs.len() > 0 [
  #section("Publications")
  #let m = field(data.basics, "x_publication_metrics")
  #if m != none [
    #let parts = ()
    #let n = field(m, "publications")
    #if n != none { parts.push(str(n) + " publications") }
    #let c = field(m, "citations")
    #if c != none { parts.push(str(c) + " citations") }
    #let r = field(m, "reads")
    #if r != none {
      // 2725 -> 2,725
      let digits = str(r).clusters().rev()
      let out = ()
      for (k, c) in digits.enumerate() {
        if k > 0 and calc.rem(k, 3) == 0 { out.push(",") }
        out.push(c)
      }
      parts.push(out.rev().join() + " reads")
    }
    #let asof = field(m, "asOf")
    #let line = parts.join(" · ") + if asof != none { " (" + fmt-date(asof) + ")" } else { "" }
    #let url = field(m, "url")
    #text(9pt, fill: muted, if url != none and url != "" { link(url)[#line] } else { line })
    #v(3pt)
  ]
  #for (name, items) in group-by(pubs, "x_group") [
    #if name != "" [
      #v(2pt)
      #text(9.5pt, weight: "bold", name)
      #v(2pt)
    ]
    #for (i, p) in items.enumerate() [
      #grid(
        columns: (14pt, 1fr),
        align: (right + top, left),
        column-gutter: 4pt,
        text(9.5pt, fill: muted, str(i + 1) + "."),
        {
          // Code mode, not markup: adjacent pieces join with no stray spaces
          // before the punctuation. Authors (Year). *Title.* Journal, vol. doi:
          text(9.5pt, field(p, "x_authors", fallback: "") + " (" + field(p, "releaseDate", fallback: "") + "). ")
          let title = text(9.5pt, style: "italic", field(p, "name", fallback: ""))
          let url = field(p, "url")
          if url != none and url != "" { link(url, title) } else { title }
          text(9.5pt, ". ")
          let pub = field(p, "publisher")
          if pub != none and pub != "" {
            let cit = field(p, "x_citation")
            text(9.5pt, pub + (if cit != none and cit != "" { ", " + cit } else { "" }) + ".")
          }
          let tr = field(p, "x_translation")
          if tr != none and tr != "" {
            v(1pt)
            text(9pt, fill: muted, "[" + tr + "]")
          }
          let doi = field(p, "x_doi")
          if doi != none and doi != "" {
            v(1pt)
            text(8.5pt, fill: muted, "doi:" + doi)
          }
        },
      )
      #v(3pt)
    ]
  ]
]

// ── Professional experience ──────────────────────────────────────────────────
#let work = field(data, "work", fallback: ())
#if work.len() > 0 [
  #section("Professional Experience")
  #for job in work [
    #entry(
      [
        #text(10.5pt, weight: "bold", field(job, "position", fallback: ""))
        #text(10.5pt, fill: muted, " · ")
        #text(10.5pt, field(job, "name", fallback: ""))
      ],
      date-range(field(job, "startDate"), field(job, "endDate")),
    )
    #let loc = field(job, "location")
    #if loc != none and loc != "" [
      #v(-1pt)
      #text(9.5pt, fill: muted, loc)
    ]
    #let summary = field(job, "summary")
    #if summary != none and summary != "" [
      #v(1pt)
      #text(9.5pt, fill: muted, summary)
    ]
    #bullets(field(job, "highlights"))
    #v(5pt)
  ]
]

// ── Technical skills ─────────────────────────────────────────────────────────
#let skills = field(data, "skills", fallback: ())
#if skills.len() > 0 [
  #section("Technical Skills")
  #for s in skills [
    #grid(
      columns: (110pt, 1fr),
      column-gutter: 6pt,
      text(9.5pt, weight: "bold", s.name),
      text(9.5pt, field(s, "keywords", fallback: ()).join(" · ")),
    )
    #v(2.5pt)
  ]
]

// ── Certifications ───────────────────────────────────────────────────────────
// Only those flagged x_academic are listed; the rest are counted, so the
// figure can never drift from the real certificate list in resume.json.
#let all-certs = field(data, "certificates", fallback: ())
#let lead = all-certs.filter(c => field(c, "x_academic", fallback: false) == true)
#if lead.len() > 0 [
  #section("Selected Certifications and Training")
  #for c in lead [
    #entry(
      [
        #text(9.5pt, field(c, "name", fallback: ""))
        #text(9.5pt, fill: muted, " · " + field(c, "issuer", fallback: ""))
      ],
      fmt-date(field(c, "date")),
    )
    #v(1.5pt)
  ]
  #let rest = all-certs.len() - lead.len()
  #if rest > 0 [
    #v(1pt)
    #text(9pt, fill: muted, "Plus " + str(rest) + " further professional certifications.")
  ]
]

// ── Projects ─────────────────────────────────────────────────────────────────
#let projects = field(data, "projects", fallback: ())
#if projects.len() > 0 [
  #section("Projects")
  #for p in projects [
    #entry(
      [
        #let url = field(p, "url")
        #if url != none and url != "" [
          #link(url)[#text(10pt, weight: "bold", p.name)]
        ] else [
          #text(10pt, weight: "bold", p.name)
        ]
      ],
      date-range(field(p, "startDate"), field(p, "endDate")),
    )
    #let d = field(p, "description")
    #if d != none and d != "" [
      #v(1pt)
      #text(9.5pt, d)
    ]
    #v(4pt)
  ]
]

// ── Languages ────────────────────────────────────────────────────────────────
#let langs = field(data, "languages", fallback: ())
#if langs.len() > 0 [
  #section("Languages")
  #for l in langs [
    #let f = field(l, "fluency")
    #text(9.5pt, [*#l.language*#if f != none and f != "" [: #f]])
    #v(1.5pt)
  ]
]

// ── References ───────────────────────────────────────────────────────────────
#let refs = field(data, "references", fallback: ())
#if refs.len() > 0 [
  #section("References")
  #for r in refs [
    #text(9.5pt, weight: "bold", field(r, "name", fallback: ""))
    #v(1pt)
    #text(9pt, field(r, "reference", fallback: ""))
    // x_email is only ever set by a local private overlay; a release build
    // refuses to publish one (see scripts/validate.py).
    #let email = field(r, "x_email")
    #if email != none and email != "" [
      #text(9pt, fill: muted, "  " + email)
    ]
    #v(3pt)
  ]
  #let note = field(data, "x_references_note")
  #if note != none and note != "" [
    #v(1pt)
    #text(9pt, fill: muted, note)
  ]
]
