import os
import platform
from pathlib import Path
from typing import List, Optional


def get_candidate_roots() -> List[Path]:
    """Returns OS-appropriate base directories to search for WoW Classic Era."""
    if platform.system() == "Windows":
        return [
            Path(os.environ.get("ProgramFiles(x86)", "C:/Program Files (x86)")) / "World of Warcraft",
            Path(os.environ.get("ProgramFiles", "C:/Program Files")) / "World of Warcraft",
            Path("C:/World of Warcraft"),
            Path("C:/Games/World of Warcraft"),
            Path("D:/World of Warcraft"),
            Path("D:/Games/World of Warcraft"),
            Path("E:/World of Warcraft"),
        ]

    return [
        Path("/mnt/c/Program Files (x86)/World of Warcraft"),
        Path("/mnt/c/Program Files/World of Warcraft"),
        Path("/mnt/c/Games/World of Warcraft"),
        Path("/mnt/d/World of Warcraft"),
        Path("/mnt/d/Games/World of Warcraft"),
        Path.home() / "Games",
        Path.home() / ".local/share/Steam/steamapps/compatdata",
        Path.home() / ".var/app/com.usebottles.bottles/data/bottles/bottles",
        Path.home() / ".wine/drive_c",
    ]


def resolve_era_dir(path: Path) -> Optional[Path]:
    """Normalizes a user-supplied or candidate path to the _classic_era_ directory."""
    if not path.exists():
        return None
    if path.name.lower() == "wtf" and path.is_dir():
        return path.parent
    if (path / "WTF").is_dir():
        return path
    if (path / "_classic_era_" / "WTF").is_dir():
        return path / "_classic_era_"
    return None


def find_classic_era_dir(custom_dir: Optional[str]) -> Optional[Path]:
    """Finds the _classic_era_ folder from a custom path or OS defaults."""
    if custom_dir:
        return resolve_era_dir(Path(custom_dir).expanduser().resolve())

    for root in get_candidate_roots():
        direct = resolve_era_dir(root)
        if direct:
            return direct
        if root.exists() and platform.system() != "Windows":
            for wtf_path in root.rglob("_classic_era_/WTF"):
                if wtf_path.is_dir():
                    return wtf_path.parent
    return None
