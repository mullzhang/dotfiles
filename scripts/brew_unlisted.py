import subprocess
from pathlib import Path


def brew_names(*args: str) -> set[str]:
    output = subprocess.check_output(["brew", *args], text=True)
    return set(output.splitlines())


def main() -> None:
    brewfile = Path(__file__).resolve().parents[1] / "homebrew" / "Brewfile"
    for kind, heading in (("formula", "Formulae"), ("cask", "Casks")):
        options = ["--installed-on-request"] if kind == "formula" else []
        installed = brew_names("list", f"--{kind}", "--full-name", *options)
        shared = brew_names("bundle", "list", f"--{kind}", f"--file={brewfile}")
        unlisted = sorted(
            name for name in installed
            if name not in shared and name.rsplit("/", 1)[-1] not in shared
        )
        print(f"{heading} ({len(unlisted)})")
        for name in unlisted:
            print(f"  {name}")


if __name__ == "__main__":
    main()
