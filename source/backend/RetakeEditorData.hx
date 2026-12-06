package backend;

import haxe.Json;
import sys.FileSystem;
import sys.io.File;

typedef NoteItemData = {
	var time:Float;
	var lane:Int; // 0: Izq, 1: Abajo, 2: Arriba, 3: Der
	var sustain:Float;
	var ?noteType:String;
}

typedef ChartData = {
	var song:String;
	var bpm:Float;
	var speed:Float;
	var notes:Array<NoteItemData>;
}

typedef WeekEditorData = {
	var weekName:String;
	var songs:Array<String>;
	var characters:Array<String>; // [dad, bf, gf]
	var hideBaseWeeks:Bool;
}

typedef CharacterAnimData = {
	var animName:String;
	var prefix:String;
	var offsetX:Float;
	var offsetY:Float;
	var fps:Int;
	var loop:Bool;
}

typedef CharacterEditorData = {
	var charName:String;
	var imagePath:String;
	var scale:Float;
	var flipX:Bool;
	var globalOffsetX:Float;
	var globalOffsetY:Float;
	var animations:Array<CharacterAnimData>;
}

typedef StagePieceData = {
	var name:String;
	var imagePath:String;
	var x:Float;
	var y:Float;
	var scale:Float;
	var scrollFactorX:Float;
	var scrollFactorY:Float;
	var isBackground:Bool;
}

typedef StageEditorData = {
	var stageName:String;
	var defaultZoom:Float;
	var pieces:Array<StagePieceData>;
}

typedef MenuElementData = {
	var id:String;
	var label:String;
	var x:Float;
	var y:Float;
	var scale:Float;
	var visible:Bool;
}

typedef MenuEditorData = {
	var menuType:String; // "title", "main", "story", "freeplay"
	var bgImage:String;
	var elements:Array<MenuElementData>;
}

class RetakeEditorData
{
	public static function resolveDataPath(subFolder:String, fileName:String, ?modName:String):String
	{
		if (modName != null && modName != "")
		{
			return RetakePaths.getModFile(modName, "data/" + subFolder + "/" + fileName);
		}
		return RetakePaths.getAsset("data/" + subFolder + "/" + fileName);
	}

	public static function saveJson(filePath:String, data:Dynamic):Bool
	{
		try
		{
			var parentDir:String = haxe.io.Path.directory(filePath);
			if (parentDir != "" && !FileSystem.exists(parentDir))
			{
				FileSystem.createDirectory(parentDir);
			}
			File.saveContent(filePath, Json.stringify(data, null, "\t"));
			return true;
		}
		catch (e:Dynamic)
		{
			RetakePaths.writeCrashLog("Error guardando JSON en " + filePath + ":\n" + Std.string(e));
			return false;
		}
	}

	public static function loadJson<T>(filePath:String):Null<T>
	{
		if (!FileSystem.exists(filePath)) return null;
		try
		{
			return cast Json.parse(File.getContent(filePath));
		}
		catch (e:Dynamic)
		{
			RetakePaths.writeCrashLog("Error leyendo JSON en " + filePath + ":\n" + Std.string(e));
			return null;
		}
	}
}
