# typst-letter

A skill for Claude that writes a letter and typesets it as a PDF with
[Typst](https://typst.app): cover letters, business and official letters,
complaints, notices. You say what the letter is about; Claude writes it, compiles
it, looks at the result and hands you the PDF.

The template comes from a tutorial on my blog, [Cover Letter with
Style](https://www.kindoblue.nl/blog/cover-letter-part1/), whose
[sixth part](https://www.kindoblue.nl/blog/cover-letter-part6/) rebuilds the
letter in Typst; [this post](https://www.kindoblue.nl/blog/typst-letter-skill/)
tells how it became a skill.

![The same letter in every theme and layout](docs/specimen.png)

- **Five font themes**, all with fonts free to use and to embed, bundled with the
  skill: Libertinus (the default), EB Garamond, Source Serif, TeX Gyre Pagella (a
  Palatino), Source Sans.
- **Three layouts**: `classic` (a large centred letterhead), `modern` (the
  sender's data beside the recipient's address), `sidebar` (the sender in a
  column on the right).
- **A4**, with the address where the window of a DIN envelope shows it and fold
  marks, or **US Letter**. A `digital` variant for letters that are only sent as
  PDF.
- **English, Italian, Dutch, German, French**: hyphenation, date, labels.
- Phone, email, a title under your name, a logo and a scanned signature are
  optional: what you leave out does not appear, and the default layout adapts.

## Install

The repository is a plugin marketplace with one plugin, `typst-letter`, which
holds the skill.

### claude.ai

1. Open **Customize > Plugins**, choose **Add > Add marketplace** and enter
   `kindoblue/typst-letter-skill`.
2. Install `typst-letter` from it.
3. In a chat, ask for a letter: "write a letter to my landlord about…". Give the
   recipient's address and, the first time, your own.

Code execution and file creation must be on, and the sandbox must reach the
package managers: the skill installs Typst from PyPI the first time it runs. On
some plans that access is off until an owner of the organization turns it on.
The fonts come with the skill, so nothing else is downloaded.

claude.ai does not keep files between conversations, so there the skill asks
for your name and address again, unless they are in the conversation.

### Claude Code

```
/plugin marketplace add kindoblue/typst-letter-skill
/plugin install typst-letter@kindoblue
```

Then ask for a letter, or call the skill with `/typst-letter:typst-letter`. Your
name and address are asked once and kept in `~/.config/typst-letter/sender.toml`.

### Updates

On claude.ai a marketplace you added yourself is read again when you select
**Check for updates**; **Sync automatically** does it for you from then on. In
Claude Code: `/plugin marketplace update kindoblue`.

### As a single skill

`scripts/package.sh` makes `dist/typst-letter.zip`, the skill alone, to upload
under **Customize > Skills** on claude.ai instead of adding the marketplace.

### Where it cannot work

Where the sandbox has no network at all, as in the code execution container of
the Claude API, Typst cannot be installed and the skill cannot compile.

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

The code and the template are under the MIT license. The fonts keep their own,
each beside its files in `skills/typst-letter/fonts/`: SIL Open Font License 1.1
for EB Garamond, Source Serif 4 and Source Sans 3, GUST Font License for TeX
Gyre Pagella and Heros.
