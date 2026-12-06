import csv
import io
import json
from typing import Iterable, List, Sequence


def rows_to_csv(headers: Sequence[str], rows: Iterable[Sequence[object]]) -> str:
    """Serializes a header and row sequence into a clean CSV string."""
    buffer = io.StringIO()
    writer = csv.writer(buffer, lineterminator="\n")
    writer.writerow(headers)
    writer.writerows(rows)
    return buffer.getvalue().rstrip("\n")


def render_csv(characters: List[dict]) -> str:
    """Formats detailed per-character bag and bank counts as CSV rows."""
    headers = ["Realm", "Character", "Location", "ItemID", "ItemName", "Count", "LastUpdated"]
    rows = [
        [
            char["realm"],
            char["character"],
            location,
            item["itemID"],
            item["name"],
            item["count"],
            char[ts_key],
        ]
        for char in characters
        for location, key, ts_key in [("Bags", "bags", "bagsUpdated"), ("Bank", "bank", "bankUpdated")]
        for item in char[key]
    ]
    return rows_to_csv(headers, rows)


def render_summary_csv(combined: List[dict]) -> str:
    """Formats aggregated cross-character totals (one row per unique ItemID) as CSV."""
    headers = ["ItemID", "ItemName", "BagTotal", "BankTotal", "GrandTotal"]
    rows = [
        [item["itemID"], item["name"], item["bagCount"], item["bankCount"], item["totalCount"]]
        for item in combined
    ]
    return rows_to_csv(headers, rows)


def render_pretty(combined: List[dict], characters: List[dict], filter_names: List[str]) -> str:
    """Formats aggregated and per-character bag/bank counts as a readable table."""
    label = ", ".join(filter_names) if filter_names else "all"
    lines = [f"=== Combined Totals (Bags + Bank) [{label}] ({len(characters)} character(s)) ==="]
    for i in combined:
        lines.append(
            f"  {i['totalCount']:>4}x  {i['name']} (ID: {i['itemID']})  [Bags: {i['bagCount']}, Bank: {i['bankCount']}]"
        )

    for char in characters:
        lines.append(f"\n=== {char['character']} ({char['realm']}) ===")
        lines.append(f"  -- Equipped Bags [Updated: {char['bagsUpdated']}] --")
        lines.extend(f"    {i['count']:>4}x  {i['name']}" for i in char["bags"])
        lines.append(f"  -- Bank [Updated: {char['bankUpdated']}] --")
        lines.extend(f"    {i['count']:>4}x  {i['name']}" for i in char["bank"])

    return "\n".join(lines)


def render_json(combined: List[dict], characters: List[dict], filter_names: List[str]) -> str:
    """Formats aggregated and per-character bag/bank counts as JSON."""
    return json.dumps(
        {
            "filters": filter_names or ["all"],
            "combinedTotals": combined,
            "characters": characters,
        },
        indent=2,
        ensure_ascii=False,
    )
