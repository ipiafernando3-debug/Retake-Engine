package backend;

import sys.FileSystem;
import sys.io.File;

class RetakePaths
{
	public static var ROOT_DIR:String = "";
	public static var ASSETS_DIR:String = "";
	public static var MODS_DIR:String = "";
	public static var CRASH_DIR:String = "";
	public static var SAVE_DIR:String = "";

	public static function init():Void
	{
		#if android
		ROOT_DIR = "/storage/emulated/0/.re/";
		#else
		ROOT_DIR = ".re/";
		#end

		ASSETS_DIR = ROOT_DIR + "assets/";
		MODS_DIR = ROOT_DIR + "mods/";
		CRASH_DIR = ROOT_DIR + "crash/";
		SAVE_DIR = ROOT_DIR + "save/";

		ensureDirectories();
	}

	public static function ensureDirectories():Void
	{
		var folders:Array<String> = [
			ROOT_DIR,
			ASSETS_DIR,
			ASSETS_DIR + "scripts/",
			ASSETS_DIR + "data/",
			ASSETS_DIR + "images/",
			ASSETS_DIR + "sounds/",
			MODS_DIR,
			CRASH_DIR,
			SAVE_DIR
		];

		for (folder in folders)
		{
			if (!FileSystem.exists(folder))
			{
				FileSystem.createDirectory(folder);
			}
		}
	}

	public static function getAsset(path:String):String
	{
		return ASSETS_DIR + path;
	}

	public static function getModFile(modName:String, path:String):String
	{
		return MODS_DIR + modName + "/" + path;
	}

	public static function writeCrashLog(errorText:String):Void
	{
		ensureDirectories();
		var timestamp:String = DateTools.format(Date.now(), "%Y-%m-%d_%H-%M-%S");
		var filePath:String = CRASH_DIR + "crash_" + timestamp + ".txt";
		File.saveContent(filePath, errorText);
	}
}
