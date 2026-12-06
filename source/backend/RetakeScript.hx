package backend;

import hscript.Parser;
import hscript.Interp;
import sys.FileSystem;
import sys.io.File;
import flixel.FlxG;

class RetakeScript
{
	public var interp:Interp;
	public var scriptName:String;

	public function new(filePath:String)
	{
		scriptName = filePath;
		interp = new Interp();
		setDefaultVariables();

		if (FileSystem.exists(filePath))
		{
			try
			{
				var code:String = File.getContent(filePath);
				var parser:Parser = new Parser();
				parser.allowTypes = true;
				parser.allowJSON = true;
				var ast = parser.parseString(code);
				interp.execute(ast);
			}
			catch (e:Dynamic)
			{
				RetakePaths.writeCrashLog("Error en script " + filePath + ":\n" + Std.string(e));
			}
		}
	}

	private function setDefaultVariables():Void
	{
		interp.variables.set("FlxG", FlxG);
		interp.variables.set("RetakePaths", RetakePaths);
		interp.variables.set("RetakeFullscreen", RetakeFullscreen);
		interp.variables.set("RetakeShaderManager", RetakeShaderManager);
		interp.variables.set("RetakeHeatBox", RetakeHeatBox);
		interp.variables.set("RetakeTouchGameplay", RetakeTouchGameplay);
		interp.variables.set("trace", function(msg:Dynamic) {
			trace("[RetakeHX] " + Std.string(msg));
		});
	}

	public function call(funcName:String, ?args:Array<Dynamic>):Dynamic
	{
		if (interp == null || !interp.variables.exists(funcName))
			return null;

		var func:Dynamic = interp.variables.get(funcName);
		if (Reflect.isFunction(func))
		{
			return Reflect.callMethod(null, func, args != null ? args : []);
		}
		return null;
	}

	public static function loadAllFromFolder(folderPath:String):Array<RetakeScript>
	{
		var loaded:Array<RetakeScript> = [];
		if (!FileSystem.exists(folderPath) || !FileSystem.isDirectory(folderPath))
			return loaded;

		for (file in FileSystem.readDirectory(folderPath))
		{
			if (StringTools.endsWith(file, ".hx"))
			{
				loaded.push(new RetakeScript(folderPath + "/" + file));
			}
		}
		return loaded;
	}
}
