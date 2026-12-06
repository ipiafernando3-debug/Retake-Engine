package editors;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import backend.RetakeEditorData;
import backend.RetakeModFilter;

class RetakeWeekEditor extends FlxState
{
	public var weekData:WeekEditorData;
	public var modTarget:String = "";
	private var hudText:FlxText;

	public function new(?data:WeekEditorData, ?modName:String)
	{
		super();
		modTarget = modName != null ? modName : "";
		if (data != null)
		{
			weekData = data;
		}
		else
		{
			weekData = {
				weekName: "week-custom",
				songs: ["song-one"],
				characters: ["dad", "bf", "gf"],
				hideBaseWeeks: true
			};
		}
	}

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF181520;

		hudText = new FlxText(30, 30, FlxG.width - 60, "");
		hudText.size = 18;
		hudText.color = FlxColor.WHITE;
		add(hudText);

		refreshText();
	}

	public function addSong(songName:String):Void
	{
		if (songName != null && StringTools.trim(songName) != "")
		{
			weekData.songs.push(StringTools.trim(songName));
			refreshText();
		}
	}

	public function toggleHideBaseWeeks():Void
	{
		weekData.hideBaseWeeks = !weekData.hideBaseWeeks;
		RetakeModFilter.hideBaseWeeks = weekData.hideBaseWeeks;
		refreshText();
	}

	public function saveWeek():Bool
	{
		var path = RetakeEditorData.resolveDataPath("weeks", weekData.weekName + ".json", modTarget);
		return RetakeEditorData.saveJson(path, weekData);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.keys != null)
		{
			if (FlxG.keys.justPressed.H)
			{
				toggleHideBaseWeeks();
			}
			if (FlxG.keys.justPressed.S)
			{
				saveWeek();
				refreshText();
			}
		}
	}

	private function refreshText():Void
	{
		hudText.text = "WEEK EDITOR - Retake Engine\n\n"
			+ "Semana: " + weekData.weekName + "\n"
			+ "Canciones: " + weekData.songs.join(", ") + "\n"
			+ "Personajes (Dad, BF, GF): " + weekData.characters.join(", ") + "\n"
			+ "Ocultar weeks base FNF (hideBaseWeeks): " + (weekData.hideBaseWeeks ? "ACTIVADO" : "DESACTIVADO") + "\n\n"
			+ "[H] Alternar hideBaseWeeks | [S] Guardar semana";
	}
}
