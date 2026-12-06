#!/usr/bin/env python3
import argparse
from pathlib import Path

from maus_parser import (
    collect_inventory_data,
    find_classic_era_dir,
    parse_item_sets,
    render_csv,
    render_json,
    render_pretty,
    render_summary_csv,
    resolve_allowed_ids,
)


def build_parser() -> argparse.ArgumentParser:
    examples = """examples:
  python parse_maus.py help
  python parse_maus.py --pretty
  python parse_maus.py --filter herbs,ore --csv -o detailed.csv
  python parse_maus.py --filter herbs,ore --summary-csv -o summary.csv
  python parse_maus.py --filter herbs --search lotus --pretty
  python parse_maus.py --list-filters
"""
    parser = argparse.ArgumentParser(
        description="Read and merge InventoryMaus_BankCache (bags + bank) across Windows, WSL, and Linux.",
        epilog=examples,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "command",
        nargs="?",
        choices=["help"],
        help="Optional command: 'help' displays this help message",
    )
    parser.add_argument(
        "--wow-dir",
        help="Path to World of Warcraft, _classic_era_, or WTF folder (auto-detected if omitted)",
    )
    parser.add_argument(
        "--filter", "-f",
        help="Comma-separated category filters from ItemSets.lua (e.g., herbs,ore)",
    )
    parser.add_argument(
        "--search", "-s",
        help="Filter items by case-insensitive substring (e.g., lotus)",
    )
    parser.add_argument(
        "--list-filters",
        action="store_true",
        help="Show all available category filters loaded from ItemSets.lua and exit",
    )
    format_group = parser.add_mutually_exclusive_group()
    format_group.add_argument(
        "--pretty",
        action="store_true",
        help="Print a human-readable summary instead of JSON",
    )
    format_group.add_argument(
        "--csv",
        action="store_true",
        help="Output detailed per-character rows in CSV format",
    )
    format_group.add_argument(
        "--summary-csv",
        action="store_true",
        help="Output aggregated totals (ItemID, ItemName, BagTotal, BankTotal, GrandTotal) in CSV format",
    )
    parser.add_argument(
        "-o", "--output",
        help="Write output to a file path instead of stdout (e.g., -o summary.csv)",
    )
    return parser


def main() -> None:
    parser = build_parser()
    args = parser.parse_args()

    if args.command == "help":
        parser.print_help()
        return

    era_dir = find_classic_era_dir(args.wow_dir)
    if not era_dir:
        print("Error: Could not locate _classic_era_ folder. Pass it explicitly with --wow-dir.")
        return

    item_sets = parse_item_sets(era_dir / "Interface" / "AddOns" / "InventoryMaus" / "ItemSets.lua")

    if args.list_filters:
        available = ", ".join(sorted(item_sets.keys())) or "none (ItemSets.lua not found)"
        print(f"Available filters from ItemSets.lua: {available}")
        return

    try:
        allowed_ids, filter_names = resolve_allowed_ids(args.filter, item_sets)
    except ValueError as err:
        print(f"Error: {err}")
        return

    query = args.search.lower() if args.search else None
    combined, characters = collect_inventory_data(era_dir / "WTF", allowed_ids, query)

    if args.summary_csv:
        result = render_summary_csv(combined)
    elif args.csv:
        result = render_csv(characters)
    elif args.pretty:
        result = render_pretty(combined, characters, filter_names)
    else:
        result = render_json(combined, characters, filter_names)

    if args.output:
        Path(args.output).write_text(result + "\n", encoding="utf-8")
        print(f"Exported to {args.output}")
    else:
        print(result)


if __name__ == "__main__":
    main()
