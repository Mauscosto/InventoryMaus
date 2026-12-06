local _, ns = ...

ns.ITEM_SETS = {
    herbs = {
        [765]=true,   -- Silverleaf
        [2447]=true,  -- Peacebloom
        [2449]=true,  -- Earthroot
        [785]=true,   -- Mageroyal
        [2450]=true,  -- Briarthorn
        [2452]=true,  -- Swiftthistle
        [2453]=true,  -- Bruiseweed
        [3820]=true,  -- Stranglekelp
        [3355]=true,  -- Wild Steelbloom
        [3369]=true,  -- Grave Moss
        [3356]=true,  -- Kingsblood
        [3357]=true,  -- Liferoot
        [3818]=true,  -- Fadeleaf
        [3821]=true,  -- Goldthorn
        [3358]=true,  -- Khadgar's Whisker
        [3819]=true,  -- Wintersbite
        [4625]=true,  -- Firebloom
        [8831]=true,  -- Purple Lotus
        [8836]=true,  -- Arthas' Tears
        [8838]=true,  -- Sungrass
        [8839]=true,  -- Blindweed
        [8845]=true,  -- Ghost Mushroom
        [8846]=true,  -- Gromsblood
        [13464]=true, -- Golden Sansam
        [13463]=true, -- Dreamfoil
        [13465]=true, -- Mountain Silversage
        [13466]=true, -- Plaguebloom
        [13467]=true, -- Icecap
        [13468]=true, -- Black Lotus
        [19726]=true, -- Bloodvine
    },
    ore = {
        [2770]=true, [2840]=true,  -- Copper Ore / Bar
        [2771]=true, [3576]=true,  -- Tin Ore / Bar
        [2841]=true,               -- Bronze Bar
        [2775]=true, [2842]=true,  -- Silver Ore / Bar
        [2772]=true, [3575]=true,  -- Iron Ore / Bar
        [3859]=true,               -- Steel Bar
        [2776]=true, [3577]=true,  -- Gold Ore / Bar
        [3858]=true, [3860]=true,  -- Mithril Ore / Bar
        [7911]=true, [6037]=true,  -- Truesilver Ore / Bar
        [10620]=true,[12359]=true, -- Thorium Ore / Bar
        [12360]=true,              -- Arcanite Bar
        [11370]=true,[11371]=true, -- Dark Iron Ore / Bar
        [18562]=true,[17771]=true, -- Elementium Ore / Bar
    },
    cloth = {
        [2589]=true, [2996]=true,  -- Linen Cloth / Bolt
        [2592]=true, [2997]=true,  -- Wool Cloth / Bolt
        [4306]=true, [4305]=true,  -- Silk Cloth / Bolt
        [4338]=true, [4339]=true,  -- Mageweave Cloth / Bolt
        [14047]=true,[14048]=true, -- Runecloth / Bolt
        [14256]=true,[14342]=true, -- Felcloth / Mooncloth
    },
    leather = {
        [2934]=true, [2318]=true,  -- Ruined Leather Scraps / Light Leather
        [2319]=true, [4234]=true,  -- Medium Leather / Heavy Leather
        [4304]=true, [8170]=true,  -- Thick Leather / Rugged Leather
        [15407]=true,[15408]=true, -- Cured Rugged Hide / Heavy Scorpid Scale
        [15417]=true,[15419]=true, -- Devilsaur Leather / Warbear Leather
        [12810]=true,              -- Enchanted Leather
    },
    ASGConsumes = {
        -- Flasks
        [13510]=true, -- Flask of the Titans
        [13511]=true, -- Flask of Distilled Wisdom
        [13512]=true, -- Flask of Supreme Power

        -- Mana, Health & Runes
        [13444]=true, -- Major Mana Potion
        [13443]=true, -- Superior Mana Potion
        [13446]=true, -- Major Healing Potion
        [18253]=true, -- Major Rejuvenation Potion
        [12662]=true, -- Demonic Rune
        [20520]=true, -- Dark Rune
        [11951]=true, -- Whipper Root Tuber
        [11952]=true, -- Night Dragon's Breath

        -- Tank, Threat & Healing Elixirs
        [13454]=true, -- Greater Arcane Elixir (Threat / Spell Power)
        [9155]=true,  -- Arcane Elixir
        [13447]=true, -- Elixir of the Sages
        [13445]=true, -- Elixir of Superior Defense
        [3825]=true,  -- Elixir of Fortitude
        [9088]=true,  -- Gift of Arthas (Debuff + Shadow Resist)
        [20007]=true, -- Mageblood Potion (MP5)
        [20004]=true, -- Major Troll's Blood Potion
        [8956]=true,  -- Oil of Immolation (AoE Threat)

        -- Combat & Protection Potions
        [13455]=true, -- Greater Stoneshield Potion
        [3387]=true,  -- Limited Invulnerability Potion
        [5634]=true,  -- Free Action Potion
        [9030]=true,  -- Restorative Potion
        [13457]=true, -- Greater Fire Protection Potion
        [13456]=true, -- Greater Frost Protection Potion
        [13458]=true, -- Greater Nature Protection Potion
        [13459]=true, -- Greater Shadow Protection Potion
        [13461]=true, -- Greater Arcane Protection Potion

        -- Weapon Oils
        [20749]=true, -- Brilliant Wizard Oil
        [20748]=true, -- Brilliant Mana Oil

        -- Food & Alcohol Buffs
        [13931]=true, -- Nightfin Soup (MP5)
        [13928]=true, -- Grilled Squid (Agility / Dodge)
        [20452]=true, -- Smoked Desert Dumplings
        [18254]=true, -- Runn Tum Tuber Surprise (+10 Int)
        [12218]=true, -- Monster Omelet (+12 Stam / Spirit)
        [21023]=true, -- Dirge's Kickin' Chimaerok Chops (+25 Stam)
        [12217]=true, -- Dragonbreath Chili (Spell Power proc threat)
        [21151]=true, -- Rumsey Rum Black Label (+15 Stam)
        [18284]=true, -- Kreeg's Stout Beatdown (+25 Spirit, -5 Int)

        -- Engineering & AoE Snap Threat
        [10646]=true, -- Goblin Sapper Charge
        [4390]=true,  -- Iron Grenade
        [15993]=true, -- Thorium Grenade
        [18641]=true, -- Dense Dynamite
        [13180]=true, -- Stratholme Holy Water

        -- Paladin Reagents & Bandages
        [17033]=true, -- Symbol of Kings
        [21177]=true, -- Symbol of Divinity
        [14530]=true, -- Heavy Runecloth Bandage
    },
}
