from pathlib import Path
import sys

ROOT = Path(__file__).parent
SOURCES = ("Art", "Economy", "Scene", "Server", "Client")


def quote(text):
    eq = ""
    while f"]{eq}]" in text:
        eq += "="
    return f"[{eq}[{text}]{eq}]"


def build():
    entries = [
        f"\t{key} = {quote((ROOT / 'src' / (key + '.luau')).read_text())},"
        for key in SOURCES
    ]
    template = (ROOT / "installer.luau").read_text()
    return template.replace("local sources = {}", "local sources = {\n" + "\n".join(entries) + "\n}")


if __name__ == "__main__":
    Path(sys.argv[1]).write_text(build())
