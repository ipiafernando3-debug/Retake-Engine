package backend;

import hscript.Parser;
import hscript.Interp;
import flixel.FlxG;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

class RetakeScript
{
	public var interp:Interp;
	public var scriptName:String;

	public function new(filePath:String)
	{
		scriptName = filePath;
		interp = new Interp();
		setDefaultVariables();

		#if sys
		if (filePath != null && FileSystem.exists(filePath))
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
		#end
	}

	private function setDefaultVariables():Void
	{
		interp.variables.set("FlxG", FlxG);
		interp.variables.set("RetakePaths", RetakePaths);
		interp.variables.set("RetakeFullscreen", RetakeFullscreen);
		interp.variables.set("RetakeShaderManager", RetakeShaderManager);
		interp.variables.set("RetakeHeatBox", RetakeHeatBox);
		interp.variables.set("RetakeTouchMenu", RetakeTouchMenu);
		interp.variables.set("RetakeModFilter", RetakeModFilter);
		interp.variables.set("trace", function(msg:Dynamic) {
			trace("[RetakeHX] " + Std.string(msg));
		});
	}

	public function call(funcName:String, ?args:Array<Dynamic>):Dynamic
	{
		if (interp == null || !interp.variables.exists(funcName))
			return null;

		try
		{
			var func:Dynamic = interp.variables.get(funcName);
			if (Reflect.isFunction(func))
			{
				return Reflect.callMethod(null, func, args != null ? args : []);
			}
		}
		catch (e:Dynamic)
		{
			RetakePaths.writeCrashLog("Error ejecutando " + funcName + " en " + scriptName + ":\n" + Std.string(e));
		}
		return null;
	}

	public static function loadAllFromFolder(folderPath:String):Array<RetakeScript>
	{
		var loaded:Array<RetakeScript> = [];
		#if sys
		if (folderPath == null || !FileSystem.exists(folderPath) || !FileSystem.isDirectory(folderPath))
			return loaded;

		try
		{
			for (file in FileSystem.readDirectory(folderPath))
			{
				if (StringTools.endsWith(file, ".hx"))
				{
					loaded.push(new RetakeScript(folderPath + "/" + file));
				}
			}
		}
		catch (_:Dynamic) {}
		#end
		return loaded;
	}
}
