package backend;

import haxe.Json;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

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
		activeMod = modFolderName != null ? modFolderName : "";
		hideBaseWeeks = false;

		if (activeMod == "")
			return;

		#if sys
		var configPath:String = RetakePaths.getModFile(activeMod, "mod_config.json");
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
		#end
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
