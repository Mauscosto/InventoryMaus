# InventoryMaus — WoW Classic Era Addon
Tracks, caches, and exports your **equipped bags** and **bank** contents into **JSON** or **CSV** directly in-game.

## Installation
1. Locate your WoW Classic Era `AddOns` folder:
   * **Windows:** `C:\Program Files (x86)\World of Warcraft\_classic_era_\Interface\AddOns\`
   * **Linux (Lutris/Steam/Bottles):** `<Prefix>/drive_c/Program Files (x86)/World of Warcraft/_classic_era_/Interface/AddOns/`
2. Place the `InventoryMaus` folder (containing `InventoryMaus.toc`, `ItemSets.lua`, `Scanner.lua`, `UI.lua`, and `InventoryMaus.lua`) inside `AddOns\`.
3. **Fully restart WoW** (a full restart is required for new `.toc` files and `SavedVariables` to register), then verify **InventoryMaus** is checked in the character-select **AddOns** menu.
4. Log in and **open your bank once per character** to cache your bank, then `/reload` or log out to write it to disk.

## Slash Commands (`/xport`)
* `/xport` — Export all bag and cached/live bank items to **JSON**
* `/xport csv` — Export all bag and cached/live bank items to **CSV**
* `/xport <filters>` — Export matching categories separated by commas or spaces (e.g., `/xport herbs,asgconsumes`)
* `/xport <filters> csv` — Export filtered categories directly to **CSV** (e.g., `/xport herbs,ore csv`)
* `/xport debug` — Open a popup with copy-pasteable `[itemID]=true` lines for `ItemSets.lua`
* `/xport help` — Display commands and loaded filters in chat

## Built-In Filters & Custom Sets
* **Item Sets (`ItemSets.lua`):** `herbs`, `ore`, `cloth`, `leather`, `asgconsumes` (case-insensitive)
* **Broad Class Filters:** `tradegoods` (`classID = 7`), `consumable` (`classID = 0`)
* **Custom Sets:** Run `/xport debug`, copy the `[itemID]=true` lines into `ItemSets.lua`, and `/reload`.
