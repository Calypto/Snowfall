## Snowfall
UT2004 mutator that makes it snow on every map.

![Shot](1.jpg)![Shot](2.jpg)

### Installation
1. Copy `Snowfall.u` and `Snowfall.ucl` to the server's `System` folder.
2. Add the mutator: `?Mutator=Snowfall.MutSnowfall`

Clients download `Snowfall.u` automatically; no `ServerPackages` required.

### Settings
Change them in the in-game mutator configuration, in WebAdmin, or in the server's `Snowfall.ini`:

```ini
[Snowfall.MutSnowfall]
Flakes=1536
FlakeSizeMin=1.5
FlakeSizeMax=2.5
FallSpeedMin=40
FallSpeedMax=60
Brightness=0.4
Deviation=0.1
bForceSnow=True
bSkipMapsWithWeather=True
bReplaceMapWeather=False
```

| Setting | Meaning |
|---|---|
| `Flakes` | Number of snowflakes (1 to 4000). |
| `FlakeSizeMin`, `FlakeSizeMax` | Flake size range in Unreal units. |
| `FallSpeedMin`, `FallSpeedMax` | Fall speed range in Unreal units per second. |
| `Brightness` | 0.1 to 2. 1 is full brightness, lower values dim the snow. Values above 1 only brighten the faint flakes of the normal snow. |
| `Deviation` | 0 to 1. Random sideways wobble of the normal snow; 0 falls straight, 0.4 is the engine default. It's a chance per frame, so it wobbles more at high frame rates. The fallback snow ignores it. |
| `bForceSnow` | Also show snow to players who have Weather Effects turned off or use Low detail. |
| `bSkipMapsWithWeather` | Don't add snow to maps that already have their own weather. |
| `bReplaceMapWeather` | Hide the map's own weather and show this snow instead. Overrides `bSkipMapsWithWeather`. |

### Notes
- Snow falls everywhere, including indoors, unless the map has its own weather blocker volumes and `bReplaceMapWeather` is on.
- Players with Weather Effects off or Low detail see a slightly different particle effect, and it never uses blocker volumes.
- Works with 3369 and 3374 clients.