"""Checks that a wheel carries the package's stubs and `py.typed`: what
pip builds from the sdist on a platform without a wheel must have them
(pyproject.toml, python-source).

usage: check_wheel_stubs.py WHEEL"""

import sys
import zipfile

# What the wheel must carry, as paths in it.
REQUIRED = frozenset({"mc683xx_bdm/__init__.pyi", "mc683xx_bdm/py.typed"})


def missing(wheel: str) -> list[str]:
    """The required paths `wheel` lacks, sorted."""
    with zipfile.ZipFile(wheel) as archive:
        return sorted(REQUIRED - set(archive.namelist()))


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2
    if lacking := missing(argv[1]):
        print(f"{argv[1]} lacks {lacking}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
