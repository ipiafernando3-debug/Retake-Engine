package backend;

#if sys
import sys.FileSystem;
import sys.io.File;
#end

class RetakePaths
{
	public static var ROOT_DIR:String = "";
	public static var ASSETS_DIR:String = "";
	public static var MODS_DIR:String = "";
	public static var CRASH_DIR:String = "";
	public static var SAVE_DIR:String = "";

	public static function init():Void
	{
		#if (android && sys)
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

	public static function hasStorageAccess():Bool
	{
		#if sys
		try
		{
			if (ROOT_DIR == "") init();
			if (!FileSystem.exists(ROOT_DIR))
			{
				FileSystem.createDirectory(ROOT_DIR);
			}
			var testFile:String = ROOT_DIR + ".retake_write_test";
			File.saveContent(testFile, "ok");
			if (FileSystem.exists(testFile))
			{
				FileSystem.deleteFile(testFile);
				return true;
			}
		}
		catch (_:Dynamic) {}
		return false;
		#else
		return false;
		#end
	}

	public static function ensureDirectories():Void
	{
		#if sys
		if (ROOT_DIR == "")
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
		}

		var folders:Array<String> = [
			ROOT_DIR,
			ASSETS_DIR,
			ASSETS_DIR + "scripts/",
			ASSETS_DIR + "data/",
			ASSETS_DIR + "data/charts/",
			ASSETS_DIR + "data/weeks/",
			ASSETS_DIR + "data/characters/",
			ASSETS_DIR + "data/stages/",
			ASSETS_DIR + "data/menus/",
			ASSETS_DIR + "images/",
			ASSETS_DIR + "images/stages/",
			ASSETS_DIR + "sounds/",
			ASSETS_DIR + "music/",
			MODS_DIR,
			CRASH_DIR,
			SAVE_DIR
		];

		for (folder in folders)
		{
			try
			{
				if (!FileSystem.exists(folder))
				{
					FileSystem.createDirectory(folder);
				}
			}
			catch (_:Dynamic) {}
		}
		#end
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
		#if sys
		try
		{
			ensureDirectories();
			if (!FileSystem.exists(CRASH_DIR)) return;
			var timestamp:String = DateTools.format(Date.now(), "%Y-%m-%d_%H-%M-%S");
			var filePath:String = CRASH_DIR + "crash_" + timestamp + ".txt";
			File.saveContent(filePath, errorText);
		}
		catch (_:Dynamic) {}
		#end
	}
}
