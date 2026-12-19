# Fonts

The default theme, `libertinus`, uses only fonts built into Typst. The fonts of
the other themes are not shipped with the skill: `scripts/letter.py` downloads
them the first time a theme needs them, into `~/.cache/typst-letter/fonts`, from
the addresses in `template/fonts.json`, and checks the SHA-256 of every file.

| Fonts | License | Source |
|---|---|---|
| EB Garamond | SIL Open Font License 1.1 | github.com/octaviopardo/EBGaramond12 |
| Source Serif 4 | SIL Open Font License 1.1 | github.com/adobe-fonts/source-serif |
| Source Sans 3 | SIL Open Font License 1.1 | github.com/adobe-fonts/source-sans |
| TeX Gyre Pagella, TeX Gyre Heros | GUST Font License | ctan.org/pkg/tex-gyre |

Font files put in this folder are seen by Typst too: that is how to use a font
of your own in a theme passed to the letter as a dictionary.
