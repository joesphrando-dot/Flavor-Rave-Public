package;

#if discord_rpc
import Discord.DiscordClient;
#end
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.transition.FlxTransitionSprite.GraphicTransTileDiamond;
import flixel.addons.transition.FlxTransitionableState;
import flixel.addons.transition.TransitionData;
import flixel.graphics.FlxGraphic;
import flixel.input.keyboard.FlxKey;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import flixel.text.FlxText;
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

	var titleText:FlxText;
	var pressText:FlxText;
	var transitioning:Bool = false;

	override public function create():Void
	{
		Paths.clearStoredMemory();
		Paths.clearUnusedMemory();

		if (!initialized)
		{
			FlxG.save.bind('funkin', CoolUtil.getSavePath());
			ClientPrefs.loadPrefs();
			Language.loadLanguage();
			Highscore.load();

			FlxG.sound.muteKeys = muteKeys;
			FlxG.sound.volumeDownKeys = volumeDownKeys;
			FlxG.sound.volumeUpKeys = volumeUpKeys;

			var diamond:FlxGraphic = FlxGraphic.fromClass(GraphicTransTileDiamond);
			diamond.persist = true;
			diamond.destroyOnNoUse = false;

			FlxTransitionableState.defaultTransIn = new TransitionData(FADE, FlxColor.BLACK, 0.5, new FlxPoint(0, -1), {asset: diamond, width: 32, height: 32}, new FlxRect(-300, -300, FlxG.width * 1.8, FlxG.height * 1.8));
			FlxTransitionableState.defaultTransOut = new TransitionData(FADE, FlxColor.BLACK, 0.5, new FlxPoint(0, 1), {asset: diamond, width: 32, height: 32}, new FlxRect(-300, -300, FlxG.width * 1.8, FlxG.height * 1.8));

			transIn = FlxTransitionableState.defaultTransIn;
			transOut = FlxTransitionableState.defaultTransOut;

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

		super.create();

		if (FlxG.sound.music == null || !FlxG.sound.music.playing)
		{
			FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);
			FlxG.sound.music.fadeIn(1.5, 0, 0.7);
		}

		var bg:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF141824);
		add(bg);

		titleText = new FlxText(0, 180, FlxG.width, "FRIDAY NIGHT FUNKIN'\nCUSTOM ENGINE", 56);
		titleText.setFormat(Paths.font("vcr.ttf"), 56, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		titleText.borderSize = 3;
		add(titleText);

		pressText = new FlxText(0, 520, FlxG.width, "PRESS ENTER TO BEGIN", 32);
		pressText.setFormat(Paths.font("vcr.ttf"), 32, 0xFF3CFDFD, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		pressText.borderSize = 2;
		add(pressText);

		firstStart = false;
	}

	override function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (!transitioning && (controls.ACCEPT || FlxG.mouse.justPressed))
		{
			transitioning = true;
			FlxG.camera.flash(FlxColor.WHITE, 0.6);
			FlxG.sound.play(Paths.sound('confirmMenu'), 0.7);

			new FlxTimer().start(0.8, function(tmr:FlxTimer)
			{
				MusicBeatState.switchState(new MainMenuState());
			});
		}
	}
}
