// lib.typ — theme, layout helpers and document settings shared by every
// template in this repository. Change the look here once, not per document.

// ── Theme ────────────────────────────────────────────────────────────────────
#let accent = rgb("#00A1E0") // Salesforce blue; change here only
#let muted = rgb("#5a6470")
#let rule-color = rgb("#d9dde3")

// Document-wide settings. Used as `#show: conf.with(data, kind: "CV")`.
#let conf(data, kind: "CV", body) = {
  set document(title: data.basics.name + " — " + kind, author: data.basics.name)
  set page(
    paper: "a4",
    margin: (x: 16mm, y: 14mm),
    footer: context {
      set text(8pt, fill: muted)
      grid(
        columns: (1fr, auto),
        align: (left, right),
        data.basics.name + "  ·  " + kind,
        [#counter(page).display("1") / #counter(page).final().first()],
      )
    },
  )
  set text(font: ("Libertinus Serif", "DejaVu Serif"), size: 10pt, lang: "en")
  set par(justify: false, leading: 0.58em)
  show link: set text(fill: accent)
  body
}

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


// Name, role line and contact row. Shared by every template.
#let header(data) = {
  let b = data.basics
  align(center)[
    #text(20pt, weight: "bold", b.name)
    #v(-6pt)
    #text(10.5pt, fill: accent, field(b, "label", fallback: ""))
  ]

  let bits = ()
  let loc = field(b, "location")
  if loc != none {
    let place = if "city" in loc { loc.city } else if "region" in loc { loc.region } else { "" }
    if place != "" {
      let region = if "city" in loc and "region" in loc { ", " + loc.region } else { "" }
      bits.push(place + region)
    }
  }
  let avail = field(b, "x_availability")
  if avail != none and avail != "" { bits.push(avail) }
  if field(b, "email") != none { bits.push(link("mailto:" + b.email, b.email)) }
  if field(b, "phone") != none { bits.push(b.phone) }
  for p in field(b, "profiles", fallback: ()) { bits.push(link(p.url, p.network)) }

  align(center)[
    #v(2pt)
    #text(9pt, fill: muted, bits.join(text(fill: rule-color, "  |  ")))
  ]
  v(3pt)
}

// Group a list of entries by an x_ key, preserving first-seen order.
// Returns a list of (group name, entries) pairs.
#let group-by(items, key) = {
  let names = ()
  for i in items {
    let g = field(i, key, fallback: "")
    if not names.contains(g) { names.push(g) }
  }
  names.map(g => (g, items.filter(i => field(i, key, fallback: "") == g)))
}
