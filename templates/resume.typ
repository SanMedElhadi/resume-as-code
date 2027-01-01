// resume.typ — renders resume.json to PDF.
// Data is read directly by Typst; there is no build step in between.
//
//   python scripts/merge.py
//   typst compile --root . templates/resume.typ build/resume.pdf
//
// The data file is produced by scripts/merge.py: resume.json plus the optional
// private overlay. Run `make pdf`, which does both steps.

#let data = json("/build/resume.data.json")

// ── Theme ────────────────────────────────────────────────────────────────────
#let accent = rgb("#00A1E0") // Salesforce blue; change here only
#let muted = rgb("#5a6470")
#let rule-color = rgb("#d9dde3")

#set document(
  title: data.basics.name + " — CV",
  author: data.basics.name,
)

#set page(
  paper: "a4",
  margin: (x: 16mm, y: 14mm),
  footer: context {
    set text(8pt, fill: muted)
    grid(
      columns: (1fr, auto),
      align: (left, right),
      data.basics.name,
      [#counter(page).display("1") / #counter(page).final().first()],
    )
  },
)

#set text(font: ("Libertinus Serif", "DejaVu Serif"), size: 10pt, lang: "en")
#set par(justify: false, leading: 0.58em)
#show link: set text(fill: accent)

// ── Helpers ──────────────────────────────────────────────────────────────────
// `sticky: true` keeps a heading with the content that follows it, so a
// section title never ends up orphaned at the foot of a page.
#let section(title) = {
  v(5pt)
  block(sticky: true)[
    #text(11pt, weight: "bold", tracking: 0.6pt, upper(title))
    #v(-5pt)
    #line(length: 100%, stroke: 0.6pt + rule-color)
  ]
  v(1pt)
}

// "2026-09" -> "Sep 2026"; passes TODO placeholders through untouched.
#let fmt-date(d) = {
  if d == none { return "" }
  if d.starts-with("TODO") { return d }
  let months = ("Jan", "Feb", "Mar", "Apr", "May", "Jun",
                "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")
  let parts = d.split("-")
  if parts.len() >= 2 {
    let m = int(parts.at(1))
    if m >= 1 and m <= 12 { return months.at(m - 1) + " " + parts.at(0) }
  }
  parts.at(0)
}

// No startDate means the entry is undated: show nothing rather than an
// open-ended range. A startDate with no endDate means ongoing.
#let date-range(start, end) = {
  if start == none or start == "" {
    if end == none { return "" }
    return fmt-date(end)
  }
  fmt-date(start) + " – " + (if end == none { "Present" } else { fmt-date(end) })
}

// Right-aligned date beside a heading.
#let entry(left-body, right-text) = {
  grid(
    columns: (1fr, auto),
    align: (left + bottom, right + bottom),
    column-gutter: 8pt,
    left-body,
    text(9pt, fill: muted, right-text),
  )
}

#let bullets(items) = {
  if items == none or items.len() == 0 { return }
  set list(marker: text(fill: accent, "•"), indent: 2pt, body-indent: 5pt)
  v(1pt)
  list(..items.map(i => text(9.5pt, i)))
}

#let field(obj, key, fallback: none) = {
  if key in obj { obj.at(key) } else { fallback }
}

// ── Header ───────────────────────────────────────────────────────────────────
#align(center)[
  #text(20pt, weight: "bold", data.basics.name)
  #v(-6pt)
  #text(10.5pt, fill: accent, field(data.basics, "label", fallback: ""))
]

#let contact = {
  let b = data.basics
  let bits = ()
  let loc = field(b, "location")
  if loc != none {
    let place = if "city" in loc { loc.city } else if "region" in loc { loc.region } else { "" }
    if place != "" { bits.push(place) }
  }
  let avail = field(b, "x_availability")
  if avail != none and avail != "" { bits.push(avail) }
  if field(b, "email") != none { bits.push(link("mailto:" + b.email, b.email)) }
  if field(b, "phone") != none { bits.push(b.phone) }
  for p in field(b, "profiles", fallback: ()) {
    bits.push(link(p.url, p.network))
  }
  bits
}

#align(center)[
  #v(2pt)
  #text(9pt, fill: muted, contact.join(text(fill: rule-color, "  |  ")))
]
#v(3pt)

// ── Summary ──────────────────────────────────────────────────────────────────
#let summary = field(data.basics, "summary")
#if summary != none and summary != "" [
  #section("Profile")
  #text(9.5pt, summary)
]

// ── Experience ───────────────────────────────────────────────────────────────
#let work = field(data, "work", fallback: ())
#if work.len() > 0 [
  #section("Experience")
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
      date-range(field(job, "startDate"), field(job, "endDate")),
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
  #section("Selected Projects")
  #for p in projects [
    #entry(
      [
        #if field(p, "url") != none [
          #link(p.url)[#text(10.5pt, weight: "bold", p.name)]
        ] else [
          #text(10.5pt, weight: "bold", p.name)
        ]
      ],
      date-range(field(p, "startDate"), field(p, "endDate")),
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
  #section("Skills")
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
  #section("Certifications")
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
        fmt-date(field(c, "date")),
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
  #section("Education")
  #for e in education [
    #entry(
      [
        #let area = field(e, "area", fallback: "")
        #text(10pt, weight: "bold", field(e, "studyType", fallback: "") + if area != "" { " · " + area } else { "" })
        #v(-3pt)
        #text(9.5pt, fill: muted, field(e, "institution", fallback: ""))
      ],
      date-range(field(e, "startDate"), field(e, "endDate")),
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
  #section("Languages")
  #text(9.5pt, langs.map(l => {
    let f = field(l, "fluency")
    if f != none and f != "" { l.language + " (" + f + ")" } else { l.language }
  }).join(" · "))
]
