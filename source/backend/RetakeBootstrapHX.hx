package backend;

import sys.FileSystem;
import sys.io.File;

class RetakeBootstrapHX
{
	public static function ensureDefaultScripts():Void
	{
		RetakePaths.ensureDirectories();
		var scriptsDir:String = RetakePaths.ASSETS_DIR + "scripts/";

		if (!FileSystem.exists(scriptsDir))
		{
			FileSystem.createDirectory(scriptsDir);
		}

		writeIfMissing(scriptsDir + "menu_retake.hx", getMenuScriptTemplate());
		writeIfMissing(scriptsDir + "gameplay_retake.hx", getGameplayScriptTemplate());
		writeIfMissing(scriptsDir + "mod_bridge.hx", getModBridgeScriptTemplate());
	}

	private static function writeIfMissing(filePath:String, content:String):Void
	{
		if (!FileSystem.exists(filePath))
		{
			try
			{
				File.saveContent(filePath, content);
				trace("[RetakeBootstrapHX] Creado script base: " + filePath);
			}
			catch (e:Dynamic)
			{
				RetakePaths.writeCrashLog("Error creando script base " + filePath + ":\n" + Std.string(e));
			}
		}
	}

	private static function getMenuScriptTemplate():String
	{
		return '// Retake Engine - Script global de menús (.re/assets/scripts/menu_retake.hx)\n'
			+ '// Edita este archivo .hx libremente para personalizar menús sin recompilar.\n\n'
			+ 'function onMenuCreate(stateName)\n'
			+ '{\n'
			+ '\ttrace("Menú activo en Retake Engine: " + stateName);\n'
			+ '}\n\n'
			+ 'function onMenuUpdate(elapsed)\n'
			+ '{\n'
			+ '\t// Desplazamiento táctil con HeatBox\n'
			+ '\tvar scroll = RetakeHeatBox.getMenuScrollDelta();\n'
			+ '\tif (scroll != 0) trace("Desplazamiento táctil: " + scroll);\n'
			+ '}\n';
	}

	private static function getGameplayScriptTemplate():String
	{
		return '// Retake Engine - Script global de Gameplay (.re/assets/scripts/gameplay_retake.hx)\n'
			+ '// Compatible con cualquier base de FNF integrada en el motor.\n\n'
			+ 'function onSongStart(songName, difficulty)\n'
			+ '{\n'
			+ '\ttrace("Iniciando canción: " + songName + " [" + difficulty + "]");\n'
			+ '}\n\n'
			+ 'function onUpdate(elapsed)\n'
			+ '{\n'
			+ '\t// Controles táctiles por carril con HeatBox (0 = Izq, 1 = Abajo, 2 = Arriba, 3 = Der)\n'
			+ '\tRetakeHeatBox.updateGameplay();\n'
			+ '}\n';
	}

	private static function getModBridgeScriptTemplate():String
	{
		return '// Retake Engine - Puente de Mods (.re/assets/scripts/mod_bridge.hx)\n'
			+ '// Controla cómo interactúan los mods en .re/mods/ con el motor.\n\n'
			+ 'function onModLoaded(modFolderName, hideBaseWeeks)\n'
			+ '{\n'
			+ '\ttrace("Mod cargado: " + modFolderName + " | Ocultar weeks base: " + Std.string(hideBaseWeeks));\n'
			+ '}\n';
	}
}
