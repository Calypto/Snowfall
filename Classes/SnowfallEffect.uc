// Snowfall, Dec. 2026
// Native snow around the camera (xWeatherEffect moves itself to the view in Render).
// Spawned client-side by MutSnowfall, which writes numParticles/Size/Speed defaults before spawning.
// bNoDelete=False: script Spawn refuses bNoDelete classes. bHighDetail=False: Spawn would fail whenever bDropDetail is set.
// spawnVel Z=-1 makes Speed a fall speed in UU/s. SnowFB has 4x4 frames, matching the default numCols/numRows.
// Matched to SnowfallEmitter: native flake color = ScaleGlow*255*DistAtten*LifeScale (saturated at 255), and LifeScale
// ramps 0->1 over 95% of a flake's life, so a short Life plus ScaleGlow=3 brings flakes to full brightness in ~1 s.
// The spawn box matches the emitter's and fits inside maxPclEyeDist, so no spawns are killed for being too far away.
// deviation: native snow noise randomly kicks flake velocity every tick (frame-rate dependent "dancing").
// ScaleGlow and deviation are set by MutSnowfall from the Brightness and Deviation settings.
class SnowfallEffect extends xWeatherEffect;

#exec OBJ LOAD FILE=..\Textures\EmitterTextures.utx

defaultproperties
{
	bNoDelete=False
	bHighDetail=False
	RemoteRole=ROLE_None
	Skins(0)=FinalBlend'EmitterTextures.MultiFrame.SnowFB'
	WeatherType=WT_Snow
	numParticles=1536
	maxPclEyeDist=1000.0
	deviation=0.0
	spawnVel=(X=0.0,Y=0.0,Z=-1.0)
	Position=(X=(Min=-550.0,Max=550.0),Y=(Min=-550.0,Max=550.0),Z=(Min=-150.0,Max=600.0))
	Speed=(Min=40.0,Max=60.0)
	Life=(Min=3.0,Max=4.5)
	Size=(Min=1.5,Max=2.5)
	ScaleGlow=3.0
}
