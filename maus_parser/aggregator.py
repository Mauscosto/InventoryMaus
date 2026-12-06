from collections import defaultdict
from pathlib import Path
from typing import Dict, Iterable, List, Optional, Set

from .lua_parser import parse_saved_variables


def resolve_allowed_ids(filter_arg: Optional[str], item_sets: Dict[str, Set[int]]) -> tuple[Optional[Set[int]], List[str]]:
    """Validates comma-separated --filter names against ItemSets.lua."""
    if not filter_arg:
        return None, []

    allowed_ids: Set[int] = set()
    active_names: List[str] = []

    for token in (t.strip().lower() for t in filter_arg.split(",") if t.strip()):
        if token not in item_sets:
            available = ", ".join(sorted(item_sets.keys())) or "none (ItemSets.lua not found)"
            raise ValueError(f"Unknown filter '{token}'. Available filters: {available}")
        allowed_ids.update(item_sets[token])
        active_names.append(token)

    return allowed_ids, active_names


def filter_items(items: Iterable[dict], allowed_ids: Optional[Set[int]], query: Optional[str]) -> List[dict]:
    """Filters an item list by allowed itemID set and optional substring search."""
    return [
        item for item in items
        if (allowed_ids is None or item["itemID"] in allowed_ids)
        and (not query or query in item["name"].lower())
    ]


def collect_inventory_data(wtf_dir: Path, allowed_ids: Optional[Set[int]], query: Optional[str]) -> tuple[List[dict], List[dict]]:
    """Scans all character SavedVariables under WTF and aggregates bag + bank totals."""
    characters = []
    combined = defaultdict(lambda: {"itemID": 0, "name": "", "bagCount": 0, "bankCount": 0, "totalCount": 0})

    for sv_file in sorted(wtf_dir.glob("Account/*/*/*/SavedVariables/InventoryMaus.lua")):
        parsed = parse_saved_variables(sv_file)
        matched_bags = filter_items(parsed["bags"], allowed_ids, query)
        matched_bank = filter_items(parsed["bank"], allowed_ids, query)

        for item in matched_bags:
            entry = combined[item["itemID"]]
            entry["itemID"] = item["itemID"]
            entry["name"] = item["name"]
            entry["bagCount"] += item["count"]
            entry["totalCount"] += item["count"]

        for item in matched_bank:
            entry = combined[item["itemID"]]
            entry["itemID"] = item["itemID"]
            entry["name"] = item["name"]
            entry["bankCount"] += item["count"]
            entry["totalCount"] += item["count"]

        characters.append({
            "character": sv_file.parent.parent.name,
            "realm": sv_file.parent.parent.parent.name,
            "bagsUpdated": parsed["bagsUpdated"],
            "bankUpdated": parsed["bankUpdated"],
            "bags": matched_bags,
            "bank": matched_bank,
        })

    combined_list = sorted(combined.values(), key=lambda x: x["name"])
    return combined_list, characters
