# InventoryMaus

**InventoryMaus** is a lightweight World of Warcraft Classic Era addon paired with a cross-platform Python CLI companion (`parse_maus.py`) that tracks, caches, filters, and exports your **equipped bags** and **bank contents** into **JSON** or **CSV** across all your characters.

---

## Project Structure

```text
InventoryMaus/                  # Place inside _classic_era_/Interface/AddOns/
├── InventoryMaus.toc           # Addon manifest & SavedVariablesPerCharacter registration
├── ItemSets.lua                # Customizable itemID category sets (herbs, ore, ASGConsumes, etc.)
├── Scanner.lua                 # Bag/bank scanning, caching, filtering, JSON & CSV serialization
├── UI.lua                      # Movable copy-paste popup frame with Close button
└── InventoryMaus.lua           # Event hooks & /xport slash command handler

parse_maus.py                   # CLI entry point (run from Windows, WSL, or Linux)
maus_parser/
├── __init__.py                 # Package exports
├── paths.py                    # OS-aware WoW Classic Era folder discovery
├── lua_parser.py               # ItemSets.lua and SavedVariables Lua parsers
├── aggregator.py               # Category/search filtering & multi-character summation
└── formatters.py               # JSON, pretty table, detailed CSV & summary CSV renderers
```

---

## Part 1: In-Game Addon (`InventoryMaus`)

### Installation
1. Locate your World of Warcraft Classic Era `AddOns` directory:
   * **Windows:** `C:\Program Files (x86)\World of Warcraft\_classic_era_\Interface\AddOns\`
   * **Linux (Lutris / Steam Proton / Bottles):** `<Prefix>/drive_c/Program Files (x86)/World of Warcraft/_classic_era_/Interface/AddOns/`
2. Copy the `InventoryMaus` folder (containing `InventoryMaus.toc`, `ItemSets.lua`, `Scanner.lua`, `UI.lua`, and `InventoryMaus.lua`) into `AddOns\`.
3. **Fully restart the WoW client** (a full restart is required for newly added `.toc` files and `SavedVariables` to register).
4. On the character-select screen, click **AddOns** and confirm **InventoryMaus** is enabled.
5. Log in and **open your bank once per character** to populate the initial bank cache, then type `/reload` or log out to flush the cache to disk.

### How Caching Works
* **Equipped Bags (`0`–`4`):** Automatically cached whenever you log in or move items in your bags.
* **Bank (`-1`, `5`–`11`):** Automatically cached whenever you open your bank or move items in/out of bank slots. Once cached, you can export your bank totals from anywhere in the world without visiting a banker.
* **Disk Persistence:** WoW writes `InventoryMaus_BankCache` to `WTF/Account/<ACCOUNT>/<REALM>/<CHARACTER>/SavedVariables/InventoryMaus.lua` whenever you `/reload`, log out, or exit the game.

### In-Game Slash Commands (`/xport`)

| Command | Description |
| :--- | :--- |
| `/xport` | Export all bag and cached/live bank items to **JSON** in a copy-paste popup. |
| `/xport csv` | Export all bag and cached/live bank items to **CSV** (`Character,Realm,ItemID,ItemName,BagCount,BankCount,TotalCount`). |
| `/xport <filters>` | Export specific categories separated by commas or spaces (e.g., `/xport herbs,ore` or `/xport asgconsumes`). |
| `/xport <filters> csv` | Export filtered categories directly to **CSV** (e.g., `/xport herbs,asgconsumes csv`). |
| `/xport debug` | Open a popup with ready-to-copy `[itemID]=true, -- Item Name` lines for all items in your bags and bank. |
| `/xport help` | Print all available commands and loaded filters in chat. |

### Built-in Filters
* **Category Sets (`ItemSets.lua`):** `herbs`, `ore`, `cloth`, `leather`, `asgconsumes` (case-insensitive)
* **Broad Class Rules:** `tradegoods` (`classID = 7`), `consumable` (`classID = 0`)

### Customizing `ItemSets.lua`
1. Place the items you want to track in your bags or bank and run `/xport debug`.
2. Press `Ctrl+C` in the popup window to copy the `[itemID]=true` lines.
3. Paste them into an existing category or define a new table inside `ItemSets.lua`:
   ```lua
   ns.ITEM_SETS = {
       -- Existing sets...
       my_custom_set = {
           [13468]=true, -- Black Lotus
           [13512]=true, -- Flask of Supreme Power
       },
   }
   ```
4. Type `/reload` in-game. Both `/xport my_custom_set` and `python parse_maus.py --filter my_custom_set` will detect it automatically.

---

## Part 2: Python Companion CLI (`parse_maus.py`)

The Python companion reads `SavedVariables` across **every account, realm, and character** on your machine and merges their bag and bank counts.

### Prerequisites
* **Python 3.9 or higher** (uses only the Python standard library—no `pip install` or external packages required):
  * **Windows:** Install from [python.org](https://python.org) and check **"Add python.exe to PATH"** during setup.
  * **Linux / WSL:** Usually pre-installed (`python3 --version`); if missing, install via `sudo apt install python3` (or your distribution's package manager).
* **Project Files:** Keep `parse_maus.py` and the `maus_parser/` folder together in the same directory.
* **SavedVariables Data:** Run the `InventoryMaus` addon in-game and `/reload` or log out at least once per character so `SavedVariables/InventoryMaus.lua` exists on disk.

### Supported Environments
* **Windows (PowerShell / CMD):** Automatically searches standard `C:\` and `D:\` Battle.net paths.
* **WSL (Windows Subsystem for Linux):** Automatically checks `/mnt/c` and `/mnt/d` Windows mounts.
* **Native Linux:** Automatically searches Lutris (`~/Games`), Steam/Proton (`compatdata`), Bottles, and `~/.wine`.

### CLI Commands & Flags

| Command / Flag | Description |
| :--- | :--- |
| `python parse_maus.py` | Output merged **JSON** across all characters (default). |
| `python parse_maus.py help` | Display full CLI help and usage examples. |
| `--pretty` | Display a human-readable summary table in the terminal. |
| `--csv` | Output detailed per-character rows (`Realm, Character, Location, ItemID, ItemName, Count, LastUpdated`). |
| `--summary-csv` | Output aggregated cross-character totals (`ItemID, ItemName, BagTotal, BankTotal, GrandTotal`). |
| `--filter`, `-f <names>` | Filter by comma-separated categories from `ItemSets.lua` (e.g., `--filter herbs,asgconsumes`). |
| `--search`, `-s <text>` | Filter items by case-insensitive substring (e.g., `--search lotus`). |
| `--list-filters` | List all available category filters parsed from `ItemSets.lua`. |
| `--wow-dir <path>` | Manually specify the path to `World of Warcraft`, `_classic_era_`, or `WTF`. |
| `-o`, `--output <file>` | Write output directly to a file instead of printing to stdout. |

### Common CLI Examples

```bash
# View a readable summary of all bags and banks across every alt
python parse_maus.py --pretty

# Check raid consumables and herbs across all characters
python parse_maus.py --filter herbs,asgconsumes --pretty

# Search for a specific item across all alts' bags and banks
python parse_maus.py --search "black lotus" --pretty

# Export a spreadsheet-ready summary CSV (one row per unique item)
python parse_maus.py --filter herbs,ore --summary-csv -o guild_mats.csv

# Export a detailed per-character CSV breakdown
python parse_maus.py --csv -o full_inventory.csv

# Specify a custom WoW installation path (Windows or Linux)
python parse_maus.py --wow-dir "D:\Games\World of Warcraft" --pretty
```
