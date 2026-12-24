package;

import flixel.FlxG;

class CharaSelect extends MusicBeatSubstate
{
	public function new(state:String = 'story', players:Array<String>, songorweekName:String, recommended:Int = 0, oneplayer:Bool = false)
	{
		super();

		FlxG.sound.play(Paths.sound('confirmMenu'));
		FRFadeTransition.type = 'songTrans';
		ClientPrefs.gameplaySettings.set('opponentplay', false);

		switch (state)
		{
			case 'freeplay':
				FreeplayState.instance.acceptInput = false;
				FreeplayState.instance.loadSong();
			case 'story':
				StoryMenuState.instance.selectedWeek = true;
				StoryMenuState.instance.selectWeek();
			case 'sunsyn':
				SunSynthState.instance.allowInput = false;
				SunSynthState.instance.loadNoPressure();
		}
	}
}
