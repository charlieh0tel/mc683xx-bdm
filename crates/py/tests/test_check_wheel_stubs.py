"""scripts/check_wheel_stubs.py, on wheels made here."""

import zipfile
from pathlib import Path

import check_wheel_stubs


def wheel(path: Path, names: list[str]) -> str:
    with zipfile.ZipFile(path, "w") as archive:
        for name in names:
            archive.writestr(name, "")
    return str(path)


def test_a_wheel_with_its_stubs_passes(tmp_path: Path) -> None:
    good = wheel(tmp_path / "good.whl", sorted(check_wheel_stubs.REQUIRED))
    assert check_wheel_stubs.main(["check", good]) == 0


def test_a_wheel_without_them_fails_naming_them(tmp_path: Path) -> None:
    bare = wheel(tmp_path / "bare.whl", ["mc683xx_bdm/__init__.py"])
    assert check_wheel_stubs.missing(bare) == sorted(check_wheel_stubs.REQUIRED)
    assert check_wheel_stubs.main(["check", bare]) == 1


def test_no_wheel_is_a_usage_error() -> None:
    assert check_wheel_stubs.main(["check"]) == 2
