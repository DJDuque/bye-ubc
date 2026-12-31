#let title-page(
  title: none,
  author: none,
  previous-degrees: (),
  degree: none,
  program: none,
  campus: none,
  month: none,
  year: none,
) = [
  #set align(center + horizon)

  #grid(
    rows: 1fr,
    gutter: (auto, 1fr, 1fr, auto),
    upper(title),
    [
      by

      #upper(author)

      #previous-degrees.map(degree => [
        #degree.abbr, #degree.institution, #degree.year \
      ]).join()
    ],
    [
      A DISSERTATION SUBMITTED IN PARTIAL FULFILLMENT OF \
      THE REQUIREMENTS FOR THE DEGREE OF

      #upper(degree)
      #v(1.5em)
      in
      #v(1.5em)
      THE FACULTY OF GRADUATE AND POSTDOCTORAL STUDIES

      (#program)
    ],
    [
      THE UNIVERSITY OF BRITISH COLUMBIA
      
      (#campus)
    ],
    [
      #month #year

      #sym.copyright #author, #year
    ]
  )
]

// Typst adds the cap height to the leading. Use 2em between baselines.
#let double-leading() = 2em - measure([H]).height

// Leave one blank line between single-spaced entries.
#let spaced-entries(body) = context {
  set par(spacing: 2 * par.leading + measure([H]).height)
  body
}

#let committee-page(
  title: none,
  author: none,
  degree: none,
  program: none,
  examining-committee: (),
  additional-committee: (),
) = context [
  #let single = par.leading
  #let double = double-leading()
  #set par(leading: double, spacing: double)

  The following individuals certify that they have read, and recommend to the
  Faculty of Graduate and Postdoctoral Studies for acceptance, the dissertation
  entitled:

  #text(title, weight: "bold")

  submitted by #text(author, weight: "bold") in partial fulfilment of the
  requirements for the degree of #degree in #program.

  #set par(leading: single)
  #let members(committee) = {
    let entries = committee.map(member => [
      #text(member.name, weight: "bold"), #member.title, #member.department,
      #member.institution \
      #member.role
    ])
    block(spaced-entries(entries.join(parbreak())))
  }

  #v(1em)
  #text("Examining Committee:", weight: "bold")

  #members(examining-committee)

  #if additional-committee.len() > 0 [
    #v(1em)
    #text("Additional Supervisory Committee Members:", weight: "bold")

    #members(additional-committee)
  ]
]

// All arguments are named because there are too many of them.
// Typst makes named arguments optional, so I have filled all non-optional
// arguments with `lorem` text to make the user aware that they need to put
// their own content in there.
#let thesis(
  title: [Thesis Title],
  author: "Your Name",
  previous-degrees: (),
  degree: "Your Degree",
  program: "Your Graduate Program",
  campus: "Your Campus",
  month: "Month",
  year: "Year",

  examining-committee: (
    (
      name: "Jane Doe",
      title: "Unemployed",
      department: "Department of Blindly Copying and Pasting",
      institution: "Example University",
      role: "Supervisor",
    ),
  ),
  additional-committee: (),

  abstract: lorem(350),
  lay-summary: lorem(150),
  preface: lorem(300),
  list-of-symbols: none,
  glossary: none,
  acknowledgments: none,
  dedication: none,
  // Bibliography is not optional even though it is `none` here. See the comment
  // below.
  bibliography: none,
  appendices: none,

  body,
) = {
  set document(title: title, author: author)
  set page(
    width: 8.5in,
    height: 11in,
    margin: (left: 1.25in, rest: 1in),
    number-align: right,
  )
  set text(font: "Libertinus Serif", size: 12pt)

  let chapter-title(body, label: none) = {
    set par(justify: false, leading: 20pt)
    let title = text(24.79pt, body)
    if label != none {
      title = stack(spacing: 40pt, text(20.66pt, label), title)
    }
    block(inset: (top: 78pt), below: 48pt, title)
  }

  show heading.where(level: 1): set heading(supplement: [Chapter])
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    if it.numbering == "1." {
      chapter-title(it.body, label: [#it.supplement #counter(heading).display("1")])
    } else if it.numbering == none {
      chapter-title(it.body)
    } else {
      it
    }
  }

  let appendix-label(it) = {
    let n = counter(heading).at(it.location()).at(1)
    it.supplement + numbering(" A", n)
  }
  // See https://stackoverflow.com/a/79734315/17729094
  show ref: it => {
    let el = it.element
    if el == none or el.func() != heading or el.level != 2 or el.supplement != [Appendix] {
      return it
    }
    link(el.location(), appendix-label(el))
  }

  title-page(
    title: title,
    author: author,
    previous-degrees: previous-degrees,
    degree: degree,
    program: program,
    campus: campus,
    month: month,
    year: year,
  )

  set page(numbering: "i")
  set par(justify: true)

  committee-page(
    title: title,
    author: author,
    degree: degree,
    program: program,
    examining-committee: examining-committee,
    additional-committee: additional-committee,
  )

  let prose(content) = context {
    let single = par.leading
    let double = double-leading()
    set par(
      leading: double,
      spacing: double,
      first-line-indent: (amount: 1.5em, all: true),
    )
    show heading: set par(leading: single)
    show heading: set block(above: 2.5em, below: double.to-absolute())
    show figure: set par(leading: single, spacing: single, first-line-indent: 0pt)
    show figure: it => {
      let caption = it.caption
      if caption == none or caption.at("position", default: figure.caption.position) == top {
        return it
      }
      // Add half a body line after a bottom caption.
      let gap = double + 1em
      set block(below: gap) if it.placement == none
      set place(clearance: gap) if it.placement == top
      it
    }
    content
  }

  heading("Abstract")
  prose(abstract)

  heading("Lay Summary")
  prose(lay-summary)

  heading("Preface")
  prose(preface)

  show outline: set heading(outlined: true)
  // Relative length indentation is needed because of the "Supplement" used for
  // appendices headings makes outline level 2 entries shift too much.
  outline(title: "Table of Contents", indent: 1.25em)

  context {
    let num-tables = query(
      figure.where(kind: table)
    ).len()

    if num-tables > 0 {
      outline(
        title: "List of Tables",
        target: figure.where(kind: table),
      )
    }

    let num-figures = query(
      figure.where(kind: image)
    ).len()

    if num-figures > 0 {
      outline(
        title: "List of Figures",
        target: figure.where(kind: image),
      )
    }
  }

  if list-of-symbols != none and list-of-symbols != [] {
    heading("List of Symbols")
    list-of-symbols
  }

  if glossary != none and glossary != [] {
    heading("Glossary")
    glossary
  }

  if acknowledgments != none and acknowledgments != [] {
    heading("Acknowledgments")
    prose(acknowledgments)
  }

  if dedication != none and dedication != [] {
    heading("Dedication")
    dedication
  }

  set page(numbering: "1")
  context counter(page).update(1)

  set heading(numbering: "1.")
  prose(body)

  set heading(numbering: none)
  // The bibliography is not optional, but using the same pattern as the other
  // non-optional sections (default to random refs to make users aware) would
  // require me to add an empty `refs.bib` file to the template, which I don't
  // want to do (and I don't know if it would work pulling from @preview
  // anyway).
  if bibliography == none or bibliography == [] {
    heading("Bibliography")
  }
  spaced-entries(bibliography)

  if appendices != none and appendices != [] {
    // Group the appendices in the outline without a second title on the page.
    show heading.where(level: 1): _ => pagebreak(weak: true)
    heading("Appendices", numbering: none)
    counter(heading).update(0)

    set heading(
      offset: 1,
      numbering: (_, ..rest) => "Appendix " + numbering("A:", ..rest),
      supplement: [Appendix],
    )
    show heading.where(level: 2): it => {
      pagebreak(weak: true)
      let label = if it.numbering != none { appendix-label(it) }
      chapter-title(it.body, label: label)
    }

    prose(appendices)
  }
}
