## Snowfall
UT2004 mutator that makes it snow on every map.

![Shot](1.jpg)![Shot](2.jpg)

### Installation
1. Copy `Snowfall.u` and `Snowfall.ucl` to the `System` folder.
2. Add the mutator: `?Mutator=Snowfall.MutSnowfall` or choose it from the mutators list.
   - Online: The mutator adds itself to ServerPackages automatically.
- Optional: The shipped defaults are reasonable, but you may configure it to your liking as explained below.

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
SnowRange=550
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
| `SnowRange` | 100 to 3000. How far the snow reaches around each player, sideways, in Unreal units. The same number of flakes is spread over the area, so doubling the range needs about four times as many flakes to look as dense. |
| `Deviation` | 0 to 1. Random sideways wobble of the normal snow; 0 falls straight, 0.4 is the engine default. It's a chance per frame, so it wobbles more at high frame rates. The fallback snow ignores it. |
| `bForceSnow` | Also show snow to players who have Weather Effects turned off or use Low detail. |
| `bSkipMapsWithWeather` | Don't add snow to maps that already have their own weather. |
| `bReplaceMapWeather` | Hide the map's own weather and show this snow instead. Overrides `bSkipMapsWithWeather`. |

### Notes
- Snow falls everywhere, including indoors, unless the map has its own weather blocker volumes and `bReplaceMapWeather` is on.
- Players with Weather Effects off or Low detail see a slightly different particle effect, and it never uses blocker volumes, as it uses a custom fallback.
- Works with 3369 and 3374 clients.