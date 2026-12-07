<p align="center">
<img src="docs/banner.png">
</p>

# PixelContainerRobbery

Shipping container robberies for your server. Players pick the lock on a container, police get an alert, and then they search it for loot. Once a container is hit it stays closed for a while before it can be robbed again.

Works on QBCore, Qbox and ESX.

## Requirements

- QBCore, Qbox or ESX (detected automatically, or set it in `Config.Framework`)
- ox_lib
- ox_target or qb-target (also detected automatically)
- ox_inventory, qb-inventory, or the default ESX inventory

## Installation

Drop `PixelContainerRobbery` into your resources folder and add this to your server.cfg, after ox_lib, your framework and your target:

```
ensure PixelContainerRobbery
```

Players need a `lockpick` to break in. If your server calls it something else, change `Config.RequiredItem`. Make sure every item in `Config.Rewards` exists in your inventory.

## How it works

1. Walk up to a container door and pick **Break in**
2. Pass the skill check, then hold still while the lock opens. If you fail there's a chance your lockpick breaks
3. Police on duty get a notification and a flashing blip on the map
4. The container can be searched a few times (`Config.SearchesPerContainer`). Each search can give a few items or nothing at all
5. After a random cooldown (`Config.Cooldown`, in minutes) the container locks again

## Config

Everything is in `config.lua`. The main things you'll probably want to touch:

| Setting | What it does |
|---|---|
| `Config.Locale` | `en` or `ar`. Add your own file in `locales/` for other languages |
| `Config.Police` | Which jobs count as police, how many need to be online, and whether they have to be on duty |
| `Config.Hours` | In game hours when robbing is allowed. `{ from = 22, to = 5 }` means nights only |
| `Config.BreakChance` | Chance (%) the lockpick breaks on a failed attempt |
| `Config.SkillCheck` | ox_lib skill check difficulty |
| `Config.Rewards` | Items, amounts and how likely each one is |
| `Config.EmptyChance` | Chance (%) a search finds nothing |
| `Config.Containers` | Container locations. The coords should be right at the door |
| `Config.Webhook` | Discord webhook for logs. Leave it empty to turn logs off |

### Dispatch

By default the script sends its own alert to on-duty police, so it works without any dispatch resource. If you use ps-dispatch, cd_dispatch or something else, set `Config.CustomDispatch` to a function. There's a ps-dispatch example in the config.

### Fingerprints

On QBCore and Qbox, players who aren't wearing gloves can leave fingerprints behind (uses the qb evidence event). You can change the chance or turn it off in `Config.Fingerprints`.

## Notes

- All checks happen on the server: distance, police count, required item, container state and timing. Loot is only given by the server.
- Locks get released if a player disconnects mid robbery, so a container never gets stuck.
