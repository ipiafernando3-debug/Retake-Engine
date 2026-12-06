package backend;

import sys.FileSystem;
import sys.io.File;
import haxe.Json;

typedef ModConfigData = {
	var ?name:String;
	var ?description:String;
	var ?hideBaseWeeks:Bool;
	var ?scriptsFolder:String;
}

class RetakeModFilter
{
	public static var activeMod:String = "";
	public static var hideBaseWeeks:Bool = false;

	public static function loadModConfig(modFolderName:String):Void
	{
		activeMod = modFolderName;
		hideBaseWeeks = false;

		if (modFolderName == null || modFolderName == "")
			return;

		var configPath:String = RetakePaths.getModFile(modFolderName, "mod_config.json");
		if (FileSystem.exists(configPath))
		{
			try
			{
				var raw:String = File.getContent(configPath);
				var parsed:ModConfigData = Json.parse(raw);
				if (parsed != null && parsed.hideBaseWeeks != null)
				{
					hideBaseWeeks = parsed.hideBaseWeeks;
				}
			}
			catch (e:Dynamic)
			{
				RetakePaths.writeCrashLog("Error leyendo mod_config.json en " + configPath + ":\n" + Std.string(e));
			}
		}
	}

	public static function shouldHideWeek(weekName:String, isBaseWeek:Bool):Bool
	{
		if (hideBaseWeeks && isBaseWeek)
		{
			return true;
		}
		return false;
	}
}
