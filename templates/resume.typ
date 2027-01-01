// resume.typ — the professional CV.
//
//   make pdf        (merge + compile)
//
// Data comes from build/resume.data.json, assembled by scripts/merge.py.
// Theme and helpers live in lib.typ and are shared with academic.typ.

#import "lib.typ": *

// The data file is chosen at compile time so one template can render any
// language:  typst compile --input data=/build/fr.data.json ...
#let data = json(sys.inputs.at("data", default: "/build/resume.data.json"))

#let lab = labels(data)

#show: conf.with(data, kind: lab.kind-cv)

#header(data)

// ── Summary ──────────────────────────────────────────────────────────────────
#let summary = field(data.basics, "summary")
#if summary != none and summary != "" [
  #section(lab.profile)
  #text(9.5pt, summary)
]

// ── Experience ───────────────────────────────────────────────────────────────
#let work = field(data, "work", fallback: ())
#if work.len() > 0 [
  #section(lab.experience)
  #for job in work [
    #entry(
      [
        #text(10.5pt, weight: "bold", field(job, "position", fallback: ""))
        #text(10.5pt, fill: muted, " · ")
        #if field(job, "url") != none [
          #link(job.url)[#text(10.5pt, field(job, "name", fallback: ""))]
        ] else [
          #text(10.5pt, field(job, "name", fallback: ""))
        ]
      ],
      date-range(field(job, "startDate"), field(job, "endDate"), lab: lab),
    )
    #if field(job, "summary") != none [
      #v(1pt)
      #text(9.5pt, fill: muted, job.summary)
    ]
    #bullets(field(job, "highlights"))
    #for eng in field(job, "x_engagements", fallback: ()) [
      #v(3pt)
      #text(9.5pt, weight: "bold", eng.name)
      #let role = field(eng, "role")
      #if role != none and role != "" [
        #text(9.5pt, fill: muted, " · " + emph(role))
      ]
      #bullets(field(eng, "highlights"))
    ]
    #v(5pt)
  ]
]

// ── Projects ─────────────────────────────────────────────────────────────────
#let projects = field(data, "projects", fallback: ())
#if projects.len() > 0 [
  #section(lab.projects)
  #for p in projects [
    #entry(
      [
        #if field(p, "url") != none [
          #link(p.url)[#text(10.5pt, weight: "bold", p.name)]
        ] else [
          #text(10.5pt, weight: "bold", p.name)
        ]
      ],
      date-range(field(p, "startDate"), field(p, "endDate"), lab: lab),
    )
    #if field(p, "description") != none [
      #v(1pt)
      #text(9.5pt, p.description)
    ]
    #let kw = field(p, "keywords", fallback: ())
    #if kw.len() > 0 [
      #v(2pt)
      #text(8.5pt, fill: muted, kw.join(" · "))
    ]
    #v(4pt)
  ]
]

// ── Skills ───────────────────────────────────────────────────────────────────
#let skills = field(data, "skills", fallback: ())
#if skills.len() > 0 [
  #section(lab.skills)
  #for s in skills [
    #grid(
      columns: (95pt, 1fr),
      column-gutter: 6pt,
      text(9.5pt, weight: "bold", s.name),
      text(9.5pt, field(s, "keywords", fallback: ()).join(" · ")),
    )
    #v(2.5pt)
  ]
]

// ── Certifications ───────────────────────────────────────────────────────────
// Standard `certificates`, plus the per-item x_ fields from the extensions.
#let certs = field(data, "certificates", fallback: ())
#let trailhead = field(data, "x_trailhead")
#if certs.len() > 0 or trailhead != none [
  #section(lab.certifications)
  // Preserve the CV's grouping when certificates carry x_group; otherwise
  // render them as one ungrouped list.
  #let groups = ()
  #for c in certs {
    let g = field(c, "x_group", fallback: "")
    if not groups.contains(g) { groups.push(g) }
  }
  #for g in groups [
    #if g != "" [
      #v(2pt)
      #text(9pt, weight: "bold", fill: muted, g)
      #v(1pt)
    ]
    #for c in certs.filter(c => field(c, "x_group", fallback: "") == g) [
      #entry(
        [
          #if field(c, "url") != none and c.url != "" [
            #link(c.url)[#text(9.5pt, field(c, "name", fallback: ""))]
          ] else [
            #text(9.5pt, field(c, "name", fallback: ""))
          ]
          #text(9.5pt, fill: muted, " · " + field(c, "issuer", fallback: ""))
          #let cred = field(c, "x_credentialId")
          #if cred != none and cred != "" [
            #text(8.5pt, fill: muted, "  ID " + cred)
          ]
        ],
        fmt-date(field(c, "date"), months: lab.months),
      )
      #v(1.5pt)
    ]
  ]
  #if trailhead != none [
    #let rank = field(trailhead, "rank")
    #if rank != none and rank != "" [
      #let badges = field(trailhead, "badges", fallback: 0)
      #let supers = field(trailhead, "superbadges", fallback: 0)
      #let tail = if badges > 0 or supers > 0 {
        " — " + str(badges) + " badges, " + str(supers) + " superbadges"
      } else { "" }
      #let body = text(9.5pt, "Salesforce Trailhead " + rank + tail)
      #let url = field(trailhead, "profileUrl")
      #if url != none and url != "" [#link(url)[#body]] else [#body]
      #v(2pt)
    ]
  ]
]

// ── Education ────────────────────────────────────────────────────────────────
#let education = field(data, "education", fallback: ())
#if education.len() > 0 [
  #section(lab.education)
  #for e in education [
    #entry(
      [
        #let area = field(e, "area", fallback: "")
        #text(10pt, weight: "bold", field(e, "studyType", fallback: "") + if area != "" { " · " + area } else { "" })
        #v(-3pt)
        #text(9.5pt, fill: muted, field(e, "institution", fallback: ""))
      ],
      date-range(field(e, "startDate"), field(e, "endDate"), lab: lab),
    )
    #let note = field(e, "x_note")
    #if note != none and note != "" [
      #v(1pt)
      #text(9pt, fill: muted, note)
    ]
    #v(4pt)
  ]
]

// ── Languages ────────────────────────────────────────────────────────────────
#let langs = field(data, "languages", fallback: ())
#if langs.len() > 0 [
  #section(lab.languages)
  #text(9.5pt, langs.map(l => {
    let f = field(l, "fluency")
    if f != none and f != "" { l.language + " (" + f + ")" } else { l.language }
  }).join(" · "))
]
