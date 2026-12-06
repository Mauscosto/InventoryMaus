import re
from pathlib import Path
from typing import Dict, List, Set


def extract_named_brace_block(text: str, pattern: str) -> str:
    """Extracts the balanced inner contents of the first Lua table matching `pattern`."""
    match = re.search(pattern, text)
    if not match:
        return ""

    depth = 1
    idx = match.end()
    start = idx

    while idx < len(text) and depth > 0:
        ch = text[idx]
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
        idx += 1

    return text[start : idx - 1] if depth == 0 else ""


def extract_lua_subtable(text: str, key: str) -> str:
    """Extracts the inner body of a SavedVariables subtable such as ["bags"] = { ... }."""
    return extract_named_brace_block(text, rf'\["{re.escape(key)}"\]\s*=\s*\{{')


def parse_item_sets(itemsets_path: Path) -> Dict[str, Set[int]]:
    """Extracts category -> set(itemIDs) mappings from ItemSets.lua."""
    if not itemsets_path.exists():
        return {}

    clean_lua = re.sub(r"--.*", "", itemsets_path.read_text(encoding="utf-8", errors="replace"))

    # Isolate the outer `ITEM_SETS = { ... }` block first so inner tables parse cleanly
    outer_block = extract_named_brace_block(clean_lua, r"\bITEM_SETS\s*=\s*\{")
    target_text = outer_block if outer_block else clean_lua

    sets: Dict[str, Set[int]] = {}
    for match in re.finditer(r"([A-Za-z0-9_]+)\s*=\s*\{([^}]+)\}", target_text, re.DOTALL):
        category = match.group(1).lower()
        item_ids = {int(m.group(1)) for m in re.finditer(r"\[(\d+)\]\s*=\s*true", match.group(2))}
        if item_ids:
            sets[category] = item_ids

    return sets


def parse_item_entries(lua_block: str) -> List[dict]:
    """Parses [itemID] = { ["name"] = "...", ["count"] = N } entries from a Lua table string."""
    items = []
    for match in re.finditer(r"\[(\d+)\]\s*=\s*\{([^}]+)\}", lua_block, re.DOTALL):
        item_id = int(match.group(1))
        body = match.group(2)
        name_match = re.search(r'\["name"\]\s*=\s*"((?:\\.|[^"\\])*)"', body)
        count_match = re.search(r'\["count"\]\s*=\s*(\d+)', body)

        if name_match and count_match:
            name = name_match.group(1).replace('\\"', '"').replace("\\\\", "\\")
            items.append({"itemID": item_id, "name": name, "count": int(count_match.group(1))})

    items.sort(key=lambda x: x["name"])
    return items


def parse_saved_variables(sv_path: Path) -> dict:
    """Parses bags and bank sections from InventoryMaus.lua SavedVariables."""
    text = sv_path.read_text(encoding="utf-8", errors="replace")

    bags_updated_m = re.search(r'\["bagsUpdated"\]\s*=\s*"([^"]+)"', text)
    bank_updated_m = re.search(r'\["(?:bankUpdated|lastUpdated)"\]\s*=\s*"([^"]+)"', text)

    bags_block = extract_lua_subtable(text, "bags")
    bank_block = extract_lua_subtable(text, "bank") or extract_lua_subtable(text, "items")

    return {
        "bagsUpdated": bags_updated_m.group(1) if bags_updated_m else "unknown",
        "bankUpdated": bank_updated_m.group(1) if bank_updated_m else "unknown",
        "bags": parse_item_entries(bags_block),
        "bank": parse_item_entries(bank_block),
    }
