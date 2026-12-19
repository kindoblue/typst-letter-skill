# typst-letter

A skill for Claude that writes a letter and typesets it as a PDF with
[Typst](https://typst.app): cover letters, business and official letters,
complaints, notices. You say what the letter is about; Claude writes it, compiles
it, looks at the result and hands you the PDF.

![The same letter in every theme and layout](docs/specimen.png)

- **Five font themes**, all with fonts free to use and to embed: Libertinus
  (the default, built into Typst), EB Garamond, Source Serif, TeX Gyre Pagella
  (a Palatino), Source Sans. The skill itself is 25 kB: the fonts of the other
  four themes are downloaded the first time one is used.
- **Three layouts**: `classic` (a large centred letterhead), `modern` (the
  sender's data beside the recipient's address), `sidebar` (the sender in a
  column on the right).
- **A4**, with the address where the window of a DIN envelope shows it and fold
  marks, or **US Letter**. A `digital` variant for letters that are only sent as
  PDF.
- **English, Italian, Dutch, German, French**: hyphenation, date, labels.
- Your name and address are asked once and kept in
  `~/.config/typst-letter/sender.toml`, with an optional scanned signature.

## Install

### Claude Code

```
/plugin marketplace add kindoblue/typst-letter-skill
/plugin install typst-letter@kindoblue
```

Then ask for a letter ("write a letter to my landlord about…"), or call the
skill with `/typst-letter:typst-letter`.

### claude.ai

Download `typst-letter.zip` from the releases (or make it with
`scripts/package.sh`) and upload it among your skills; code execution must be on.
The skill installs Typst from PyPI the first time, so the sandbox needs network
access to the package managers: that depends on your plan and on your
organization's settings. The themes other than the default also fetch their
fonts from GitHub and CTAN, which the sandbox may not allow: the default theme
needs neither. Where the sandbox has no network at all (the Claude API code
execution container, for one) the skill cannot compile.

## Requirements

Python 3.8 or later. Typst is found by itself: the `typst` Python package or the
`typst` command if you have one, otherwise the package is installed into a
virtual environment of its own in `~/.cache/typst-letter`.

## Without Claude

```
python3 skills/typst-letter/scripts/letter.py build letter.typ
python3 skills/typst-letter/scripts/letter.py specimen
python3 skills/typst-letter/scripts/letter.py list
```

`skills/typst-letter/examples/` has a letter and a sender file to start from;
`skills/typst-letter/SKILL.md` documents every argument.

## Licenses

The code and the template are under the MIT license. No font is shipped with the
skill. Those it downloads keep their own licenses: SIL Open Font License 1.1 for
EB Garamond, Source Serif 4 and Source Sans 3, GUST Font License for TeX Gyre
Pagella and Heros; `skills/typst-letter/template/fonts.json` lists where each
file comes from, pinned to a commit and checked by SHA-256.
