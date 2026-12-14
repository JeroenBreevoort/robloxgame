from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory
import sys

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root))
from build import SOURCES, build, quote

with TemporaryDirectory() as directory:
    installer = Path(directory) / "install.luau"
    installer.write_text(build())
    run(["luau-compile", "--null", *sorted((root / "src").glob("*.luau")), installer], check=True)
    run(["luau", "tests/economy.luau"], cwd=root, check=True)
    expected = "local expected = {\n" + "".join(
        f"{key}={quote((root / 'src' / (key + '.luau')).read_text())},\n" for key in SOURCES
    ) + "}\n"
    harness = Path(directory) / "test.luau"
    harness.write_text(expected + (root / "tests/installer.luau").read_text().replace("__INSTALL__", installer.read_text()))
    run(["luau", harness], check=True)
    spawn = (root / "tests/spawn.luau").read_text()
    server = (root / "src/Server.luau").read_text()
    economy = (root / "src/Economy.luau").read_text()
    spawn = spawn.replace('require("../src/Economy")', "(function()\n" + economy + "\nend)()")
    harness.write_text(spawn.replace("__SERVER__", server))
    run(["luau", harness], check=True)
