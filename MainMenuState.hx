package;

#if discord_rpc
import Discord.DiscordClient;
#end
import editors.MasterEditorMenu;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.effects.FlxFlicker;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import options.OptionsState;

class MainMenuState extends MusicBeatState
{
	public static var mythicalEngineVersion:String = '1.0.0';
	public static var psychEngineVersion:String = '0.6.3';
	public static var curSelected:Int = 0;
	public static var firstStart:Bool = true;
	public static var initChecker:Array<Dynamic> = [0, 0, 0xFF1ABBD4, 0xFF1B7AB1, 1];
	public static var fromSpecificState:Int = 0;
	public static var canClickSynthetic:Bool = false;

	public var selectedSomethin:Bool = false;

	var optionShit:Array<String> = [
		'story_mode',
		'freeplay',
		#if MODS_ALLOWED 'mods', #end
		'options'
	];

	var optionLabels:Array<String> = [
		'STORY MODE',
		'FREEPLAY',
		#if MODS_ALLOWED 'MODS', #end
		'OPTIONS'
	];

	var menuItems:FlxTypedGroup<Alphabet>;
	var magenta:FlxSprite;

	override function create()
	{
		Paths.clearStoredMemory();
		Paths.clearUnusedMemory();

		#if discord_rpc
		DiscordClient.changePresence("In the Menus", null);
		#end

		super.create();

		var bg:FlxSprite = new FlxSprite(-80).loadGraphic(Paths.image('menuBG'));
		bg.setGraphicSize(Std.int(bg.width * 1.175));
		bg.updateHitbox();
		bg.screenCenter();
		bg.antialiasing = ClientPrefs.globalAntialiasing;
		add(bg);

		magenta = new FlxSprite(-80).loadGraphic(Paths.image('menuBGMagenta'));
		magenta.setGraphicSize(Std.int(magenta.width * 1.175));
		magenta.updateHitbox();
		magenta.screenCenter();
		magenta.visible = false;
		magenta.antialiasing = ClientPrefs.globalAntialiasing;
		add(magenta);

		menuItems = new FlxTypedGroup<Alphabet>();
		add(menuItems);

		for (i in 0...optionLabels.length)
		{
			var item:Alphabet = new Alphabet(0, 120 + (i * 135), optionLabels[i], true);
			item.screenCenter(X);
			item.ID = i;
			menuItems.add(item);
		}

		var versionShit:FlxText = new FlxText(12, FlxG.height - 44, 0, "F- Engine v1.0.0 (Hueh / Psych / Codename / V-Slice / NMV)", 16);
		versionShit.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(versionShit);

		var fnfVer:FlxText = new FlxText(12, FlxG.height - 24, 0, "Friday Night Funkin' v0.2.8+", 16);
		fnfVer.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(fnfVer);

		changeItem();
		firstStart = false;
	}

	override function update(elapsed:Float)
	{
		if (FlxG.sound.music != null && FlxG.sound.music.volume < 0.8)
			FlxG.sound.music.volume += 0.5 * FlxG.elapsed;

		super.update(elapsed);

		if (!selectedSomethin)
		{
			if (controls.UI_UP_P)
			{
				FlxG.sound.play(Paths.sound('scrollMenu'));
				changeItem(-1);
			}

			if (controls.UI_DOWN_P)
			{
				FlxG.sound.play(Paths.sound('scrollMenu'));
				changeItem(1);
			}

			if (controls.BACK)
			{
				selectedSomethin = true;
				FlxG.sound.play(Paths.sound('cancelMenu'));
				MusicBeatState.switchState(new TitleState());
			}

			if (controls.ACCEPT)
			{
				selectedSomethin = true;
				FlxG.sound.play(Paths.sound('confirmMenu'));

				if (ClientPrefs.flashing)
					FlxFlicker.flicker(magenta, 1.1, 0.15, false);

				menuItems.forEach(function(spr:Alphabet)
				{
					if (curSelected != spr.ID)
						spr.alpha = 0.25;
					else
					{
						FlxFlicker.flicker(spr, 0.8, 0.06, false, false, function(flick:FlxFlicker)
						{
							var choice:String = optionShit[curSelected];
							switch (choice)
							{
								case 'story_mode':
									MusicBeatState.switchState(new StoryMenuState());
								case 'freeplay':
									MusicBeatState.switchState(new FreeplayState());
								#if MODS_ALLOWED
								case 'mods':
									MusicBeatState.switchState(new ModsMenuState());
								#end
								case 'options':
									OptionsState.onPlayState = false;
									LoadingState.loadAndSwitchState(new OptionsState());
							}
						});
					}
				});
			}
			#if desktop
			else if (FlxG.keys.anyJustPressed(ClientPrefs.keyBinds.get('debug_1')))
			{
				selectedSomethin = true;
				MusicBeatState.switchState(new MasterEditorMenu());
			}
			#end
		}
	}

	function changeItem(huh:Int = 0)
	{
		curSelected += huh;
		if (curSelected >= optionShit.length)
			curSelected = 0;
		if (curSelected < 0)
			curSelected = optionShit.length - 1;

		menuItems.forEach(function(spr:Alphabet)
		{
			spr.alpha = (spr.ID == curSelected) ? 1.0 : 0.6;
		});
	}
}
