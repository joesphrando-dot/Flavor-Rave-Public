package;

#if discord_rpc
import Discord.DiscordClient;
#end
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.transition.FlxTransitionableState;
import flixel.input.keyboard.FlxKey;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;

class TitleState extends MusicBeatState
{
	public static var muteKeys:Array<FlxKey> = [FlxKey.ZERO];
	public static var volumeDownKeys:Array<FlxKey> = [FlxKey.NUMPADMINUS, FlxKey.MINUS];
	public static var volumeUpKeys:Array<FlxKey> = [FlxKey.NUMPADPLUS, FlxKey.PLUS];

	public static var initialized:Bool = false;
	public static var firstStart:Bool = true;
	public static var inSubState:Bool = false;

	var logoBl:FlxSprite;
	var engineBadge:FlxText;
	var gfDance:FlxSprite;
	var danceLeft:Bool = false;
	var pressText:FlxText;
	var transitioning:Bool = false;

	override public function create():Void
	{
		Paths.clearStoredMemory();
		Paths.clearUnusedMemory();

		if (!initialized)
		{
			FlxG.save.bind('funkin', CoolUtil.getSavePath());
			PlayerSettings.init();
			ClientPrefs.loadPrefs();
			Language.init();
			Highscore.load();

			FlxG.sound.muteKeys = muteKeys;
			FlxG.sound.volumeDownKeys = volumeDownKeys;
			FlxG.sound.volumeUpKeys = volumeUpKeys;

			#if discord_rpc
			if (!DiscordClient.isInitialized)
			{
				DiscordClient.initialize();
				FlxG.stage.application.onExit.add(function(exitCode) {
					DiscordClient.shutdown();
				});
			}
			#end

			initialized = true;
		}

		FlxTransitionableState.skipNextTransIn = true;
		FlxTransitionableState.skipNextTransOut = true;

		super.create();

Conductor.bpm = 102;
		if (FlxG.sound.music == null || !FlxG.sound.music.playing)
		{
			FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);
			FlxG.sound.music.fadeIn(1.5, 0, 0.7);
		}

		gfDance = new FlxSprite(FlxG.width * 0.4, FlxG.height * 0.07);
		gfDance.frames = Paths.getSparrowAtlas('gfDanceTitle');
		gfDance.animation.addByIndices('danceLeft', 'gfDance', [30, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14], "", 24, false);
		gfDance.animation.addByIndices('danceRight', 'gfDance', [15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29], "", 24, false);
		gfDance.antialiasing = ClientPrefs.globalAntialiasing;
		add(gfDance);

		logoBl = new FlxSprite(-150, -100);
		logoBl.frames = Paths.getSparrowAtlas('logoBumpin');
		logoBl.antialiasing = ClientPrefs.globalAntialiasing;
		logoBl.animation.addByPrefix('bump', 'logo bumpin', 24, false);
		logoBl.animation.play('bump');
		logoBl.updateHitbox();
		add(logoBl);

		engineBadge = new FlxText(40, 465, 580, "F- ENGINE", 64);
		engineBadge.setFormat(Paths.font("vcr.ttf"), 64, 0xFFFF33CC, CENTER, FlxTextBorderStyle.OUTLINE, 0xFF110022);
		engineBadge.borderSize = 5;
		add(engineBadge);

		pressText = new FlxText(0, 610, FlxG.width, "PRESS ENTER TO BEGIN", 36);
		pressText.setFormat(Paths.font("vcr.ttf"), 36, 0xFF3CFDFD, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		pressText.borderSize = 3;
		add(pressText);

		firstStart = false;
	}

	override function update(elapsed:Float):Void
	{
		if (FlxG.sound.music != null)
			Conductor.songPosition = FlxG.sound.music.time;

		super.update(elapsed);

		if (!transitioning)
		{
			pressText.alpha = 0.65 + Math.sin(FlxG.game.ticks / 250.0) * 0.35;

			if (controls.ACCEPT || FlxG.mouse.justPressed)
			{
				transitioning = true;
				pressText.color = FlxColor.WHITE;
				pressText.alpha = 1;
				FlxG.camera.flash(FlxColor.WHITE, 0.7);
				FlxG.sound.play(Paths.sound('confirmMenu'), 0.7);

				new FlxTimer().start(0.9, function(tmr:FlxTimer)
				{
					FlxTransitionableState.skipNextTransIn = true;
					FlxTransitionableState.skipNextTransOut = true;
					MusicBeatState.switchState(new MainMenuState());
				});
			}
		}
	}

	override function beatHit():Void
	{
		super.beatHit();

		if (logoBl != null)
			logoBl.animation.play('bump', true);

		if (engineBadge != null)
		{
			engineBadge.scale.set(1.08, 1.08);
			FlxTween.cancelTweensOf(engineBadge);
			FlxTween.tween(engineBadge, {"scale.x": 1.0, "scale.y": 1.0}, 0.25, {ease: FlxEase.quadOut});
		}

		danceLeft = !danceLeft;
		if (gfDance != null)
			gfDance.animation.play(danceLeft ? 'danceLeft' : 'danceRight');
	}
}
