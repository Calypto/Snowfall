// Snowfall - Anonymous/Calypto, Dec. 2026
// https://github.com/Calypto/Snowfall
// Makes it snow on every client, like DM-CBP2-Niflheim.
// Normal path: SnowfallEffect, a native xWeatherEffect (all particle work in C++, no script per frame).
// xWeatherEffect natively stops on Low detail or with the client's "Weather Effects" option off, so with
// bForceSnow those clients get SnowfallEmitter, a sprite emitter that follows the camera, instead.
class MutSnowfall extends Mutator
	config(Snowfall);

var() config int   Flakes;               // number of flakes (1..4000)
var() config float FlakeSizeMin;         // flake half-size in UU
var() config float FlakeSizeMax;
var() config float FallSpeedMin;         // fall speed in UU per second
var() config float FallSpeedMax;
var() config float SnowRange;            // sideways radius of the snow box around the camera, in UU
var() config float Deviation;            // native snow only: per-frame chance of a random sideways kick (0 = straight fall)
var() config float Brightness;           // 1 = full, lower dims; above 1 only lifts faint native flakes
var() config bool  bForceSnow;           // also show snow to clients with Weather Effects off or Low detail
var() config bool  bSkipMapsWithWeather; // add nothing to maps that have their own xWeatherEffect
var() config bool  bReplaceMapWeather;   // hide the map's own xWeatherEffects and snow instead (overrides bSkipMapsWithWeather)

// Replicated copies of the config, so a client's own Snowfall.ini can't mask the server's values
var int   RFlakes;
var range RSize;
var range RSpeed;
var bool  bRForce;
var float RBrightness;
var float RDeviation;
var float RRange;
var bool  bRReplace;
var name  RBlockerTag; // volumes with this Tag block our native snow (the replaced map weather's blockers)

// Local snow on this machine
var SnowfallEffect  SnowEffect;
var SnowfallEmitter SnowEmitter;
var byte            SnowMode; // 0 none, 1 native SnowEffect, 2 fallback SnowEmitter

// Native ScaleGlow for Brightness 1: native flakes fade in over their whole life and dim with distance,
// so they need about 3x to match the fallback emitter's full-white flakes (the SSE pack saturates at 255)
const NativeFullGlow = 3.0;

// Settings pages (in-game mutator config and WebAdmin)
var localized string SnowGroup;
var localized string PropsDisplayText[11];
var localized string PropsDescText[11];

replication
{
	reliable if ( bNetInitial && Role == ROLE_Authority )
		RFlakes, RSize, RSpeed, bRForce, RBrightness, RDeviation, RRange, bRReplace, RBlockerTag;
}

function PostBeginPlay()
{
	local xWeatherEffect W;

	Super.PostBeginPlay();

	if ( bReplaceMapWeather )
	{
		bRReplace = true;
		RBlockerTag = HideMapWeather();
	}
	else if ( bSkipMapsWithWeather )
	{
		foreach DynamicActors(class'xWeatherEffect', W)
		{
			// The map has its own weather: don't replicate to clients at all
			RemoteRole = ROLE_None;
			return;
		}
	}

	RFlakes = Clamp(Flakes, 1, 4000); // native Render locks at most 5400 quads
	RSize.Min  = FlakeSizeMin;
	RSize.Max  = FMax(FlakeSizeMin, FlakeSizeMax);
	RSpeed.Min = FallSpeedMin;
	RSpeed.Max = FMax(FallSpeedMin, FallSpeedMax);
	bRForce = bForceSnow;
	RBrightness = FClamp(Brightness, 0.1, 2.0);
	RDeviation  = FClamp(Deviation, 0.0, 1.0);
	RRange      = FClamp(SnowRange, 100.0, 3000.0);

	if ( Level.NetMode != NM_DedicatedServer )
		SpawnSnow();
}

// Replicated values are already applied when this runs on a client
simulated event PostNetBeginPlay()
{
	if ( Role < ROLE_Authority )
		SpawnSnow();
}

// Hides the map's own weather (bHidden also stops its native Tick and Render).
// Returns the first one's Tag, so our snow keeps using the map's blocker volumes (e.g. Niflheim's NoSnow).
simulated function name HideMapWeather()
{
	local xWeatherEffect W;
	local name BlockerTag;

	BlockerTag = default.RBlockerTag;
	foreach DynamicActors(class'xWeatherEffect', W)
	{
		if ( SnowfallEffect(W) != None )
			continue;
		if ( BlockerTag == default.RBlockerTag )
			BlockerTag = W.Tag;
		W.bHidden = true;
		W.AmbientSound = None;
	}
	return BlockerTag;
}

simulated function SpawnSnow()
{
	// The server already hid them for the listen-server host
	if ( bRReplace && Role < ROLE_Authority )
		HideMapWeather();

	UpdateSnow();
	SetTimer(1.0, true); // follow live changes to the player's Weather Effects and detail settings
}

simulated function Timer()
{
	UpdateSnow();
}

// Native snow when the player's settings allow it, otherwise the forced fallback (or nothing).
// Switches when the settings change mid-map, since the native effect then shuts itself off.
simulated function UpdateSnow()
{
	local byte Mode;
	local RangeVector Box;

	if ( Level.DetailMode != DM_Low && bool(ConsoleCommand("get ini:Engine.Engine.ViewportManager WeatherEffects")) )
		Mode = 1;
	else if ( bRForce )
		Mode = 2;

	if ( Mode == SnowMode )
		return;

	if ( SnowEffect != None )
	{
		SnowEffect.Destroy();
		SnowEffect = None;
	}
	if ( SnowEmitter != None )
	{
		SnowEmitter.Destroy();
		SnowEmitter = None;
	}

	if ( Mode == 1 )
	{
		// Spawned() -> PreCalc() sizes the particle array from numParticles, so set the defaults first
		class'SnowfallEffect'.default.numParticles = RFlakes;
		class'SnowfallEffect'.default.Size         = RSize;
		class'SnowfallEffect'.default.Speed        = RSpeed;
		class'SnowfallEffect'.default.Tag          = RBlockerTag; // Spawned() -> CacheBlockers() uses it
		class'SnowfallEffect'.default.ScaleGlow    = NativeFullGlow * RBrightness;
		class'SnowfallEffect'.default.deviation    = RDeviation;
		Box = class'SnowfallEffect'.default.Position;
		Box.X.Min = -RRange;
		Box.X.Max =  RRange;
		Box.Y.Min = -RRange;
		Box.Y.Max =  RRange;
		class'SnowfallEffect'.default.Position = Box;
		// Flakes beyond maxPclEyeDist are killed, so cover the box's farthest corner (wastes no spawns)
		class'SnowfallEffect'.default.maxPclEyeDist = Sqrt(2.0 * RRange * RRange + Square(FMax(Box.Z.Max, -Box.Z.Min))) + 20.0;
		SnowEffect = Spawn(class'SnowfallEffect');
		if ( SnowEffect == None )
			Mode = 0; // retry on the next timer
	}
	else if ( Mode == 2 )
	{
		SnowEmitter = Spawn(class'SnowfallEmitter');
		if ( SnowEmitter != None )
			SnowEmitter.Configure(RFlakes, RSize, RSpeed, RBrightness, RRange);
		else
			Mode = 0;
	}
	SnowMode = Mode;
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
	Super.FillPlayInfo(PlayInfo);

	PlayInfo.AddSetting(default.SnowGroup, "Flakes",               default.PropsDisplayText[0],  0, 1,  "Text", "12;1:4000");
	PlayInfo.AddSetting(default.SnowGroup, "SnowRange",            default.PropsDisplayText[10], 0, 2,  "Text", "12;100:3000");
	PlayInfo.AddSetting(default.SnowGroup, "FlakeSizeMin",         default.PropsDisplayText[1],  0, 3,  "Text", "12;0.1:50");
	PlayInfo.AddSetting(default.SnowGroup, "FlakeSizeMax",         default.PropsDisplayText[2],  0, 4,  "Text", "12;0.1:50");
	PlayInfo.AddSetting(default.SnowGroup, "FallSpeedMin",         default.PropsDisplayText[3],  0, 5,  "Text", "12;1:2000");
	PlayInfo.AddSetting(default.SnowGroup, "FallSpeedMax",         default.PropsDisplayText[4],  0, 6,  "Text", "12;1:2000");
	PlayInfo.AddSetting(default.SnowGroup, "Brightness",           default.PropsDisplayText[8],  0, 7,  "Text", "12;0.1:2");
	PlayInfo.AddSetting(default.SnowGroup, "Deviation",            default.PropsDisplayText[9],  0, 8,  "Text", "12;0:1");
	PlayInfo.AddSetting(default.SnowGroup, "bForceSnow",           default.PropsDisplayText[5],  0, 9,  "Check");
	PlayInfo.AddSetting(default.SnowGroup, "bSkipMapsWithWeather", default.PropsDisplayText[6],  0, 10, "Check");
	PlayInfo.AddSetting(default.SnowGroup, "bReplaceMapWeather",   default.PropsDisplayText[7],  0, 11, "Check");
}

static event string GetDescriptionText(string PropName)
{
	switch (PropName)
	{
		case "Flakes":               return default.PropsDescText[0];
		case "FlakeSizeMin":         return default.PropsDescText[1];
		case "FlakeSizeMax":         return default.PropsDescText[2];
		case "FallSpeedMin":         return default.PropsDescText[3];
		case "FallSpeedMax":         return default.PropsDescText[4];
		case "bForceSnow":           return default.PropsDescText[5];
		case "bSkipMapsWithWeather": return default.PropsDescText[6];
		case "bReplaceMapWeather":   return default.PropsDescText[7];
		case "Brightness":           return default.PropsDescText[8];
		case "Deviation":            return default.PropsDescText[9];
		case "SnowRange":            return default.PropsDescText[10];
	}
	return Super.GetDescriptionText(PropName);
}

defaultproperties
{
	Flakes=1536
	FlakeSizeMin=1.5
	FlakeSizeMax=2.5
	FallSpeedMin=40.0
	FallSpeedMax=60.0
	Brightness=0.4
	Deviation=0.1
	SnowRange=550.0
	bForceSnow=True
	bSkipMapsWithWeather=True
	bReplaceMapWeather=False
	RBlockerTag="SnowfallEffect"
	RBrightness=1.0

	SnowGroup="Snowfall"
	PropsDisplayText(0)="Snowflakes"
	PropsDisplayText(1)="Min flake size"
	PropsDisplayText(2)="Max flake size"
	PropsDisplayText(3)="Min fall speed"
	PropsDisplayText(4)="Max fall speed"
	PropsDisplayText(5)="Force snow"
	PropsDisplayText(6)="Skip maps with weather"
	PropsDisplayText(7)="Replace map weather"
	PropsDisplayText(8)="Brightness"
	PropsDisplayText(9)="Flake wobble"
	PropsDisplayText(10)="Snow range"
	PropsDescText(0)="Number of snowflakes around each player (1 to 4000)."
	PropsDescText(1)="Smallest flake size, in Unreal units."
	PropsDescText(2)="Largest flake size, in Unreal units."
	PropsDescText(3)="Slowest fall speed, in Unreal units per second."
	PropsDescText(4)="Fastest fall speed, in Unreal units per second."
	PropsDescText(5)="Also show snow to players who turned off Weather Effects or use Low detail."
	PropsDescText(6)="Don't add snow to maps that already have their own weather."
	PropsDescText(7)="Hide the map's own weather and show snow instead. Overrides Skip maps with weather."
	PropsDescText(8)="Snow brightness (0.1 to 2). 1 is full brightness; lower dims the snow. Above 1 only brightens faint flakes of the normal snow."
	PropsDescText(9)="Random sideways wobble of the normal snow (0 to 1). 0 falls straight; 0.4 is the engine default. It is a chance per frame, so it wobbles more at high frame rates. The fallback snow ignores it."
	PropsDescText(10)="How far the snow reaches around each player, sideways, in Unreal units (100 to 3000). The same number of flakes is spread over the area, so a larger range needs more flakes to stay as dense."

	RemoteRole=ROLE_SimulatedProxy
	bAlwaysRelevant=True
	bAddToServerPackages=True
	GroupName="Snowfall"
	FriendlyName="Snowfall"
	Description="Makes it snow on every map that has no weather of its own, and can replace the weather of maps that do.||Anonymous/Calypto, Dec. 2026|https://github.com/Calypto/Snowfall"
}
