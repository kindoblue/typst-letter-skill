---
name: typst-letter
description: Writes and typesets formal letters as PDF with a bundled Typst template - cover letters, business and official letters, complaints, notices, resignations, letters to a landlord, bank or authority. Offers several font themes and layouts, A4 with a DIN window-envelope address field or US Letter, in English, Italian, Dutch, German and French. Use when the user asks to write, draft, format or typeset a letter that should look like a real letter on paper or as a PDF, or to restyle one made with this skill.
---

# Letters with Typst

A letter is a short `.typ` file: who it is for, subject, opening, closing and the
text. The template in `template/` does the typography; `scripts/letter.py`
compiles it. Paths here are relative to the folder of this file (in Claude Code:
`${CLAUDE_SKILL_DIR}`). Never edit the files of the skill for one letter: every
choice is an argument of the letter.

## Steps

1. **Sender.** Run `python3 scripts/letter.py list`: the last line says which
   sender file is in use. If there is none, ask the user for name, postal
   address and place (the city that goes before the date), and optionally
   phone, email, a title or profession, a website, a company. What the user
   does not give is left out of the file: never fill it with a placeholder. Write them to
   `~/.config/typst-letter/sender.toml`, so later letters find them, or to
   `sender.toml` beside the letter when the home folder does not persist or the
   user wants a different sender here. Format: `examples/sender.toml`. Never
   invent the sender's data, and never use the fictitious one of the example
   for a real letter.
2. **Content.** Get from the user, or from the conversation, the recipient with
   the full postal address, the purpose and the facts. Ask for what is missing
   and matters (a reference number, a date, a name); do not make facts up.
3. **Write the letter** as `<short-name>.typ` in the user's working folder,
   following the example below. Write it in the language the recipient reads.
4. **Compile**: `python3 scripts/letter.py build <short-name>.typ`. It prints
   the path of the PDF, the number of pages and the path of a PNG of every page.
5. **Look at the PNG** and fix what is wrong: see the checks below. Compile again
   until it is right.
6. **Give the user the PDF**, and say in a line which theme and layout it has
   and that others exist. If they want to choose by eye, make the contact sheet
   (below).

## The letter file

```typst
#import "/template/letter.typ": letter

#show: letter.with(
  to: (
    [Damage Inc. --- HR Dept.],
    [Paulus Potterstraat 134],
    [1753 KJ Amsterdam],
  ),
  subject: "Application for the position of Software Architect (ref. 2026/418)",
  opening: [Dear Ms. de Vries,],
  closing: [Kind regards,],
  enclosures: ("Curriculum vitae",),
  lang: "en",
)

The first paragraph.

The second, with _emphasis_ where it is needed.
```

The import line is always that one: `letter.py` puts the template beside the
letter when it compiles. `examples/example.typ` is a complete letter.

| Argument | Meaning | Default |
|---|---|---|
| `to` | the lines of the recipient's address, as content | required |
| `subject` | a string, taken literally (no markup, nothing to escape); `none` for a personal letter | `none` |
| `opening`, `closing` | the salutation and the complimentary close, with their punctuation | `none` |
| `enclosures` | a tuple of strings; one item needs the trailing comma | `()` |
| `lang` | `"en"`, `"it"`, `"nl"`, `"de"`, `"fr"`: hyphenation, the date, the word for enclosures | `"en"` |
| `date` | `datetime(year: 2026, month: 12, day: 19)`, or content such as `[19 December 2026]` | today |
| `theme` | `"libertinus"`, `"garamond"`, `"source"`, `"pagella"`, `"sans"` | `"libertinus"` |
| `layout` | `"classic"`, `"sidebar"`, `"modern"` | `"classic"` if the sender has a `title` and an email or a phone number, otherwise `"modern"` |
| `paper` | `"a4"` or `"us-letter"` | `"a4"` |
| `digital` | `true` for a letter that will only be sent as a PDF: no fold marks, no return address above the recipient | `false` |
| `sender` | a dictionary with the keys of `sender.toml`, instead of the sender file | the sender file |

In Typst markup: a blank line separates paragraphs, `_text_` is italic, `*text*`
bold, `---` an em dash, `\` at the end of a line breaks it. Escape `#`, `$`, `@`,
`*`, `_` and `<` with a backslash when they are meant literally (`\#12`,
`50 \$`, an email address in the text: `name\@example.com`); this holds for
content, in square brackets or in the body, not for strings in quotes. Write quotation
marks straight (`"`): Typst turns them into the right ones for the language.

## Choosing the look

- **Themes.** `libertinus`: Libertinus Serif, neutral and bookish, the default;
  its fonts are built into Typst, so it always works. The others download their
  fonts the first time they are used (a few seconds, then they are kept):
  `garamond`, EB Garamond, classical and warm; `source`, Source Serif, sober
  and modern, good for business; `pagella`, a Palatino, formal and a little
  wider; `sans`, Source Sans, for a technical or informal tone. Use the default
  unless the user asks for another look or the letter calls for one.
- **Layouts.** `classic`: name and title large and centred at the top, address
  and contacts at the foot; a personal letterhead, good for cover letters. It
  needs the sender's `title` (a profession, a role) and an email or a phone
  number: with the name alone the letterhead looks bare, and so does the foot
  with the address alone, so do not choose it for a sender without them.
  `modern`: a small letterhead on a rule, the sender's data beside the
  recipient's address; the most businesslike, and the one with the most room for
  text. `sidebar`: the sender's data in a column on the right; a narrower text
  column, for short letters.
- **Paper.** `"us-letter"` when the recipient is in the United States or
  Canada, otherwise A4. On A4 the recipient's address sits where the window of
  a DIN envelope (DL, C6/5) shows it. On US Letter there are no fold marks and
  the position is not guaranteed for a #10 window envelope: say so if the user
  means to use one.
- **Digital.** Set `digital: true` when the letter is emailed or uploaded, as
  most cover letters are; leave it out when it will be printed and posted.

To let the user choose by eye, `python3 scripts/letter.py specimen <letter>.typ`
makes `specimen.pdf`, the same letter in every theme and layout side by side,
and a PNG of it. `--themes a,b` and `--layouts x,y` narrow it down.

## Checks on the PNG

- **One page** when the text allows it. If a few lines spill onto a second page,
  shorten the text or use the `modern` layout; do not shrink the font. A long
  letter may run to two pages: then check that the second holds more than the
  closing and the signature.
- The recipient's address has at most six lines and none of them wraps.
- No stray characters from unescaped markup, no missing glyphs (boxes).
- The date, the place and the language of the labels are the right ones.
- Name and title in the letterhead fit; they shrink by themselves when long.
- A value set in the letter wins over the same option of `letter.py`.

## Conventions by language

Use the forms a native writer would, for example:

- **English**: "Dear Ms. Smith," … "Yours sincerely," (name known), "Dear Sir or
  Madam," … "Yours faithfully," (British, name unknown); American: "Dear Ms.
  Smith:" … "Sincerely,". The date comes out as "December 19, 2026": for a
  British letter pass `date: [19 December 2026]`.
- **Italian**: "Gentile dott.ssa Rossi," … "Cordiali saluti," or "Distinti
  saluti,"; the subject without "Oggetto:" (it is already set apart in bold).
- **Dutch**: "Geachte mevrouw De Vries," … "Met vriendelijke groet,".
- **German**: "Sehr geehrte Frau Müller," … "Mit freundlichen Grüßen" (no comma
  after the closing).
- **French**: "Madame," … "Je vous prie d'agréer, Madame, l'expression de mes
  salutations distinguées."

## The sender file

`sender.toml` has `name`, `address` (a list of lines) and `place`, and
optionally `phone`, `email`, `title`, `url`, `company`, `logo` (shown by the
`sidebar` layout) and `signature` (a scan, set between the closing and the
name); the two pictures are paths relative to the file. `letter.py` takes the
first it finds of: `--sender FILE`, `sender.toml` beside the letter, in the
current folder, in `~/.config/typst-letter/`.

## If compiling fails

- `letter.py` needs Python 3.8 or later and Typst. It uses the `typst` Python
  package or the `typst` command if either is there; otherwise it installs the
  package by itself into `~/.cache/typst-letter/venv`, which needs network
  access to PyPI the first time. If that is not possible, it prints how to
  install Typst: pass that on to the user.
- "Typst reports: …" quotes the compiler: the error is nearly always in the
  letter file, an unescaped character or an unbalanced bracket.
- "the fonts of the theme … could not be downloaded": there is no network
  access to the site named. Compile with the default theme, and tell the user
  that the other themes need that access once.
- Only the fonts built into Typst, those of the themes and those in `fonts/`
  are used, never the system's, on purpose: the letter looks the same
  everywhere. For another font see `template/themes.typ`: a theme can also be
  passed to the letter as a dictionary, with the font files added to `fonts/`.
