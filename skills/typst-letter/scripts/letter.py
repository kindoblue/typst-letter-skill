#!/usr/bin/env python3
"""Compiles a letter written with the typst-letter template.

  letter.py build LETTER.typ [-o OUT.pdf] [--theme T] [--layout L]
                             [--paper a4|us-letter] [--digital] [--sender FILE]
  letter.py specimen [LETTER.typ] [-o OUT.pdf] [--themes a,b] [--layouts x,y]
  letter.py list

build writes the PDF beside the letter and a PNG of every page in a temporary
folder, and prints their paths. specimen compiles one letter in every theme and
layout and puts the first pages side by side. list prints the names of themes
and layouts.

Typst is the `typst` Python package if it can be imported, or the `typst`
command if there is one; with neither, the package is installed in a virtual
environment of its own (~/.cache/typst-letter), never into the user's Python.
Only the fonts built into Typst, those of the themes and those in ../fonts are
used, never the system's, so a letter looks the same on every machine. The
default theme needs no font beyond Typst's own; the fonts of the others are
downloaded on first use into ~/.cache/typst-letter/fonts (template/fonts.json
says from where).
"""
import argparse
import glob
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.request

SKILL = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEMPLATE = os.path.join(SKILL, "template")
FONTS = os.path.join(SKILL, "fonts")
EXAMPLES = os.path.join(SKILL, "examples")
BOOTSTRAPPED = "TYPST_LETTER_BOOTSTRAPPED"
DEFAULT_THEME = "libertinus"


def fail(message):
    sys.exit("letter.py: " + message)


# --- Typst, one way or the other -------------------------------------------

def cache_dir():
    base = os.environ.get("XDG_CACHE_HOME") or os.path.join(os.path.expanduser("~"), ".cache")
    path = os.path.join(base, "typst-letter")
    try:
        os.makedirs(path, exist_ok=True)
        return path
    except OSError:
        return os.path.join(tempfile.gettempdir(), "typst-letter")


def bootstrap():
    """Installs the typst package in a virtual environment and starts again in it."""
    if os.environ.get(BOOTSTRAPPED):
        fail("the typst package was installed but cannot be imported")
    venv = os.path.join(cache_dir(), "venv")
    python = os.path.join(venv, "Scripts" if os.name == "nt" else "bin", "python")
    try:
        if not os.path.exists(python):
            print("letter.py: installing Typst in " + venv, file=sys.stderr)
            subprocess.run([sys.executable, "-m", "venv", venv], check=True)
            subprocess.run([python, "-m", "pip", "install", "--quiet", "typst"], check=True)
    except (subprocess.CalledProcessError, OSError):
        shutil.rmtree(venv, ignore_errors=True)
        fail(
            "Typst is not available and could not be installed (no network?).\n"
            "Install it in one of these ways and run this again:\n"
            "  pip install typst            (the Python package)\n"
            "  brew install typst           (macOS)\n"
            "  winget install Typst.Typst   (Windows)\n"
            "  cargo install typst-cli      or see https://github.com/typst/typst#installation"
        )
    result = subprocess.run([python, os.path.abspath(__file__)] + sys.argv[1:], env=dict(os.environ, **{BOOTSTRAPPED: "1"}))
    sys.exit(result.returncode)


class Package:
    """The typst package of PyPI."""

    def __init__(self, module):
        self.typst = module

    def compile(self, source, output, root, inputs=None, png=False):
        options = dict(root=root, font_paths=font_paths(), ignore_system_fonts=True, sys_inputs=inputs or {})
        if png:
            options.update(format="png", ppi=110)
        try:
            self.typst.compile(source, output=output, **options)
        except Exception as error:  # typst.TypstError, with the diagnostics as text
            fail("Typst reports:\n" + str(error))

    def query(self, source, label, root):
        return json.loads(self.typst.query(source, label, field="value", one=True, root=root))


class Command:
    """The typst command."""

    def run(self, arguments):
        result = subprocess.run(["typst"] + arguments, capture_output=True, text=True)
        if result.returncode != 0:
            fail("Typst reports:\n" + result.stderr.strip())
        return result.stdout

    def compile(self, source, output, root, inputs=None, png=False):
        arguments = ["compile", "--root", root, "--ignore-system-fonts"]
        for path in font_paths():
            arguments += ["--font-path", path]
        if png:
            arguments += ["--format", "png", "--ppi", "110"]
        for key, value in (inputs or {}).items():
            arguments += ["--input", key + "=" + value]
        self.run(arguments + [source, output])

    def query(self, source, label, root):
        return json.loads(self.run(["query", "--root", root, source, label, "--field", "value", "--one"]))


def engine():
    try:
        import typst
        return Package(typst)
    except ImportError:
        pass
    if shutil.which("typst"):
        return Command()
    bootstrap()


# --- the fonts of the themes -------------------------------------------------

def font_cache():
    return os.path.join(cache_dir(), "fonts")


def font_paths():
    return [FONTS, font_cache()]


def fetch(url, target):
    try:
        with urllib.request.urlopen(url, timeout=60) as response:
            data = response.read()
    except Exception:
        # some Pythons lack the certificates: curl has its own
        if not shutil.which("curl"):
            raise
        data = subprocess.run(["curl", "-fsSL", "--max-time", "60", url], capture_output=True, check=True).stdout
    with open(target, "wb") as file:
        file.write(data)


def missing_fonts(theme):
    """Downloads the fonts of a theme that are not there yet; returns an error, or None."""
    with open(os.path.join(TEMPLATE, "fonts.json"), encoding="utf-8") as file:
        fonts = json.load(file)
    for family in fonts["themes"].get(theme, []):
        entry = fonts["families"][family]
        folder = os.path.join(font_cache(), family)
        for name, digest in entry["files"].items():
            path = os.path.join(folder, name)
            if os.path.isfile(path):
                continue
            if not os.path.isdir(folder):
                print("letter.py: downloading %s (%s)" % (entry["name"], entry["license"]), file=sys.stderr)
                os.makedirs(folder, exist_ok=True)
            try:
                fetch(entry["base"] + name, path + ".part")
            except Exception:
                return "the fonts of the theme %s (%s) could not be downloaded: no network access to %s?" % (
                    theme, entry["name"], entry["base"].split("/")[2])
            with open(path + ".part", "rb") as file:
                if hashlib.sha256(file.read()).hexdigest() != digest:
                    os.remove(path + ".part")
                    return "%s is not the file expected (wrong SHA-256): not used" % (entry["base"] + name)
            os.replace(path + ".part", path)
    return None


def theme_of(arguments, letter):
    """The theme a letter will be set in: the one it names, or the option, or the default."""
    with open(letter, encoding="utf-8") as file:
        named = re.search(r'\btheme:\s*"([\w-]+)"', re.sub(r"//.*", "", file.read()))
    return named.group(1) if named else (getattr(arguments, "theme", None) or DEFAULT_THEME)


# --- the sender --------------------------------------------------------------

def config_sender():
    base = os.environ.get("XDG_CONFIG_HOME") or os.path.join(os.path.expanduser("~"), ".config")
    return os.path.join(base, "typst-letter", "sender.toml")


def find_sender(explicit, letter_dir):
    if explicit:
        if not os.path.isfile(explicit):
            fail("no such sender file: " + explicit)
        return explicit
    for path in (os.path.join(letter_dir, "sender.toml"), os.path.join(os.getcwd(), "sender.toml"), config_sender()):
        if os.path.isfile(path):
            return path
    return None


def put_sender(sender, build):
    """Copies the sender file into the build folder, with the pictures it names."""
    with open(sender, encoding="utf-8") as file:
        text = file.read()

    def picture(match):
        key, path = match.group(1), match.group(2)
        source = os.path.join(os.path.dirname(os.path.abspath(sender)), os.path.expanduser(path.lstrip("/")))
        if os.path.isabs(os.path.expanduser(path)) and os.path.isfile(os.path.expanduser(path)):
            source = os.path.expanduser(path)
        if not os.path.isfile(source):
            fail('the %s of %s is not there: %s' % (key, sender, source))
        os.makedirs(os.path.join(build, "sender-files"), exist_ok=True)
        name = key + os.path.splitext(source)[1]
        shutil.copy(source, os.path.join(build, "sender-files", name))
        return '%s = "/sender-files/%s"' % (key, name)

    text = re.sub(r'^(logo|signature)\s*=\s*"([^"]*)"', picture, text, flags=re.M)
    with open(os.path.join(build, "sender.toml"), "w", encoding="utf-8") as file:
        file.write(text)


# --- the build folder ----------------------------------------------------------

def prepare(letter, sender):
    """A folder with the template, the letter, the files it names and the sender."""
    build = tempfile.mkdtemp(prefix="typst-letter-")
    shutil.copytree(TEMPLATE, os.path.join(build, "template"))
    letter_dir = os.path.dirname(os.path.abspath(letter))
    with open(letter, encoding="utf-8") as file:
        text = file.read()
    shutil.copy(letter, os.path.join(build, "letter.typ"))
    # pictures and other files the letter names, with a path relative to it
    for name in set(re.findall(r'"([^"\n]+\.[A-Za-z0-9]{2,5})"', text)):
        relative = os.path.normpath(name.lstrip("/"))
        source = os.path.join(letter_dir, relative)
        if relative.startswith("..") or relative.startswith("template") or not os.path.isfile(source):
            continue
        target = os.path.join(build, relative)
        os.makedirs(os.path.dirname(target), exist_ok=True)
        shutil.copy(source, target)
    if sender:
        put_sender(sender, build)
    return build


def inputs_of(arguments, sender):
    inputs = {"sender": "file" if sender else "none"}
    for key in ("theme", "layout", "paper"):
        if getattr(arguments, key, None):
            inputs[key] = getattr(arguments, key)
    if getattr(arguments, "digital", False):
        inputs["digital"] = "true"
    return inputs


def previews(typst, build, source, inputs, name):
    folder = tempfile.mkdtemp(prefix="typst-letter-preview-")
    typst.compile(source, os.path.join(folder, name + "-{p}.png"), build, inputs, png=True)
    pages = glob.glob(os.path.join(folder, "*.png"))
    return sorted(pages, key=lambda path: int(re.search(r"-(\d+)\.png$", path).group(1)))


# --- the commands ----------------------------------------------------------------

def build(arguments):
    letter = arguments.letter
    if not os.path.isfile(letter):
        fail("no such letter: " + letter)
    typst = engine()
    problem = missing_fonts(theme_of(arguments, letter))
    if problem:
        fail(problem + "\nThe theme %s needs no download: use that one, or try again with network access." % DEFAULT_THEME)
    sender = find_sender(arguments.sender, os.path.dirname(os.path.abspath(letter)))
    output = os.path.abspath(arguments.output or os.path.splitext(letter)[0] + ".pdf")
    folder = prepare(letter, sender)
    try:
        source = os.path.join(folder, "letter.typ")
        inputs = inputs_of(arguments, sender)
        typst.compile(source, output, folder, inputs)
        pages = previews(typst, folder, source, inputs, os.path.splitext(os.path.basename(output))[0])
    finally:
        shutil.rmtree(folder, ignore_errors=True)
    print("PDF: %s (%d page%s)" % (output, len(pages), "" if len(pages) == 1 else "s"))
    if sender:
        print("Sender: " + sender)
    for page in pages:
        print("Preview: " + page)


def names(typst, folder):
    source = os.path.join(folder, "template", "names.typ")
    return typst.query(source, "<themes>", folder).split(), typst.query(source, "<layouts>", folder).split()


def chosen(given, known, what):
    if not given:
        return known
    picked = [name for name in given.split(",") if name]
    for name in picked:
        if name not in known:
            fail("unknown %s %s: there are %s" % (what, name, ", ".join(known)))
    return picked


def specimen(arguments):
    letter = arguments.letter or os.path.join(EXAMPLES, "example.typ")
    if not os.path.isfile(letter):
        fail("no such letter: " + letter)
    typst = engine()
    sender = find_sender(arguments.sender, os.path.dirname(os.path.abspath(letter)))
    sender = sender or os.path.join(EXAMPLES, "sender.toml")
    output = os.path.abspath(arguments.output or "specimen.pdf")
    folder = prepare(letter, sender)
    try:
        known_themes, known_layouts = names(typst, folder)
        themes = chosen(arguments.themes, known_themes, "theme")
        for theme in list(themes):
            problem = missing_fonts(theme)
            if problem:
                print("letter.py: left out: " + problem, file=sys.stderr)
                themes.remove(theme)
        layouts = chosen(arguments.layouts, known_layouts, "layout")
        os.makedirs(os.path.join(folder, "specimen"))
        source = os.path.join(folder, "letter.typ")
        for layout in layouts:
            for theme in themes:
                inputs = dict(inputs_of(arguments, sender), theme=theme, layout=layout)
                typst.compile(source, os.path.join(folder, "specimen", layout + "-" + theme + ".pdf"), folder, inputs)
        sheet = os.path.join(folder, "template", "specimen.typ")
        inputs = {"themes": " ".join(themes), "layouts": " ".join(layouts)}
        typst.compile(sheet, output, folder, inputs)
        pages = previews(typst, folder, sheet, inputs, "specimen")
    finally:
        shutil.rmtree(folder, ignore_errors=True)
    print("PDF: " + output)
    for page in pages:
        print("Preview: " + page)


def list_names(arguments):
    typst = engine()
    folder = prepare(os.path.join(EXAMPLES, "example.typ"), None)
    try:
        themes, layouts = names(typst, folder)
    finally:
        shutil.rmtree(folder, ignore_errors=True)
    print("themes: " + ", ".join(themes))
    print("layouts: " + ", ".join(layouts))
    print("sender file: " + (find_sender(None, os.getcwd()) or "none yet; the default place is " + config_sender()))


def main():
    parser = argparse.ArgumentParser(description="Compiles a letter written with the typst-letter template.")
    commands = parser.add_subparsers(dest="command", required=True)

    one = commands.add_parser("build", help="a letter to PDF, with a PNG of every page to look at")
    one.add_argument("letter")
    one.add_argument("-o", "--output", help="the PDF (default: beside the letter, with its name)")
    one.add_argument("--theme")
    one.add_argument("--layout")
    one.add_argument("--paper", choices=("a4", "us-letter"))
    one.add_argument("--digital", action="store_true", help="no fold marks, no return address in the window")
    one.add_argument("--sender", help="the sender file (default: sender.toml beside the letter, in the current folder, or in ~/.config/typst-letter)")
    one.set_defaults(run=build)

    many = commands.add_parser("specimen", help="one letter in every theme and layout, side by side")
    many.add_argument("letter", nargs="?", help="default: the example letter")
    many.add_argument("-o", "--output", help="the PDF (default: specimen.pdf)")
    many.add_argument("--themes", help="only these, separated by commas")
    many.add_argument("--layouts", help="only these, separated by commas")
    many.add_argument("--paper", choices=("a4", "us-letter"))
    many.add_argument("--digital", action="store_true")
    many.add_argument("--sender")
    many.set_defaults(run=specimen)

    commands.add_parser("list", help="the names of themes and layouts, and the sender file in use").set_defaults(run=list_names)

    arguments = parser.parse_args()
    arguments.run(arguments)


if __name__ == "__main__":
    main()
