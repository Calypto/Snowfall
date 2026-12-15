// Snowfall, Dec. 2026
// Forced-snow fallback for clients where xWeatherEffect is natively off (Low detail or Weather Effects off).
// Sprite emitters ignore the Weather Effects option and run on Low detail with LowDetailFactor=1.
// MaxParticles is const, so density is set through the spawn rate: Flakes / average lifetime.
// MaxParticles=5000 >= 4000 flakes * max/avg lifetime, so slots are never reused while their flake is alive.
class SnowfallEmitter extends Emitter;

#exec OBJ LOAD FILE=..\Textures\EmitterTextures.utx

var PlayerController PC;
var vector LastViewLoc;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	PC = Level.GetLocalPlayerController();
	if ( PC != None )
	{
		LastViewLoc = PC.CalcViewLocation;
		SetLocation(LastViewLoc);
	}
	SetTimer(0.1, true);
}

// Called by MutSnowfall right after spawning, before the first Tick initializes the sprite emitter
simulated function Configure(int Flakes, range FlakeSize, range FallSpeed, float Brightness, float Radius)
{
	local float Rate;

	Emitters[0].StartSizeRange.X = FlakeSize;
	Emitters[0].StartVelocityRange.Z.Min = -FallSpeed.Max;
	Emitters[0].StartVelocityRange.Z.Max = -FallSpeed.Min;
	Emitters[0].StartLocationRange.X.Min = -Radius;
	Emitters[0].StartLocationRange.X.Max =  Radius;
	Emitters[0].StartLocationRange.Y.Min = -Radius;
	Emitters[0].StartLocationRange.Y.Max =  Radius;
	Emitters[0].Opacity = FMin(Brightness, 1.0); // flakes are already full white; Opacity only applies below 1

	Rate = 2.0 * Flakes / (Emitters[0].LifetimeRange.Min + Emitters[0].LifetimeRange.Max);
	Emitters[0].InitialParticlesPerSecond = Rate;
	Emitters[0].ParticlesPerSecond = Rate;
}

// Keep the spawn area on the camera, leading by ~0.3 s of view movement
simulated function Timer()
{
	local vector ViewLoc, Delta;

	if ( PC == None )
	{
		PC = Level.GetLocalPlayerController();
		if ( PC == None )
			return;
		LastViewLoc = PC.CalcViewLocation;
	}

	ViewLoc = PC.CalcViewLocation;
	Delta = ViewLoc - LastViewLoc;
	LastViewLoc = ViewLoc;

	// No lead after a teleport or respawn (over 5000 UU/s)
	if ( Delta dot Delta > 250000.0 )
		SetLocation(ViewLoc);
	else
		SetLocation(ViewLoc + 3.0 * Delta);
}

defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SnowSprites
		Texture=Texture'EmitterTextures.MultiFrame.smoke_a'
		TextureUSubdivisions=4
		TextureVSubdivisions=4
		UseRandomSubdivision=True
		DrawStyle=PTDS_Translucent
		CoordinateSystem=PTCS_Independent
		MaxParticles=5000
		LowDetailFactor=1.0
		DetailMode=DM_Low
		AutomaticInitialSpawning=False
		RespawnDeadParticles=False
		InitialParticlesPerSecond=410.0
		ParticlesPerSecond=410.0
		StartLocationRange=(X=(Min=-550.0,Max=550.0),Y=(Min=-550.0,Max=550.0),Z=(Min=-150.0,Max=600.0))
		StartVelocityRange=(X=(Min=-15.0,Max=15.0),Y=(Min=-15.0,Max=15.0),Z=(Min=-60.0,Max=-40.0))
		LifetimeRange=(Min=3.0,Max=4.5)
		FadeIn=True
		FadeInEndTime=0.6
		FadeOut=True
		FadeOutStartTime=2.5
		UniformSize=True
		StartSizeRange=(X=(Min=1.5,Max=2.5))
		WarmupTicksPerSecond=4.0
		RelativeWarmupTime=1.0
		Name="SnowSprites"
	End Object
	Emitters(0)=SpriteEmitter'SnowSprites'

	bNoDelete=False
	RemoteRole=ROLE_None
}
