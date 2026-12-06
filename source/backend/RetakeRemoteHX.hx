package backend;

import haxe.Http;
import sys.FileSystem;
import sys.io.File;

class RetakeRemoteHX
{
	/**
	 * Intenta descargar un archivo .hx remoto y guardarlo en .re/assets/scripts/.
	 * Si falla o no existe, llama a RetakeBootstrapHX.ensureDefaultScripts() como respaldo.
	 */
	public static function fetchScriptsOrFallback(remoteUrls:Array<String>, ?onComplete:Void->Void):Void
	{
		RetakePaths.ensureDirectories();
		var scriptsDir:String = RetakePaths.ASSETS_DIR + "scripts/";

		if (remoteUrls == null || remoteUrls.length == 0)
		{
			RetakeBootstrapHX.ensureDefaultScripts();
			if (onComplete != null) onComplete();
			return;
		}

		var pending:Int = remoteUrls.length;
		var anyFailed:Bool = false;

		for (url in remoteUrls)
		{
			var fileName:String = extractFileName(url);
			var targetPath:String = scriptsDir + fileName;

			// No sobrescribir si el creador ya modificó el archivo localmente
			if (FileSystem.exists(targetPath))
			{
				pending--;
				if (pending <= 0)
				{
					RetakeBootstrapHX.ensureDefaultScripts();
					if (onComplete != null) onComplete();
				}
				continue;
			}

			var http:Http = new Http(url);
			http.onData = function(data:String) {
				if (data != null && StringTools.trim(data).length > 0)
				{
					try
					{
						File.saveContent(targetPath, data);
						trace("[RetakeRemoteHX] Descargado: " + targetPath);
					}
					catch (e:Dynamic)
					{
						anyFailed = true;
						RetakePaths.writeCrashLog("Error guardando script remoto " + targetPath + ":\n" + Std.string(e));
					}
				}
				else
				{
					anyFailed = true;
				}
				doneOne();
			};

			http.onError = function(error:String) {
				anyFailed = true;
				trace("[RetakeRemoteHX] Sin descarga para " + url + " (" + error + "), usando respaldo local.");
				doneOne();
			};

			http.request();
		}

		function doneOne():Void
		{
			pending--;
			if (pending <= 0)
			{
				// Garantiza que siempre existan los scripts base aunque falle internet
				RetakeBootstrapHX.ensureDefaultScripts();
				if (anyFailed)
				{
					trace("[RetakeRemoteHX] Completado con respaldo local de scripts .hx.");
				}
				if (onComplete != null) onComplete();
			}
		}
	}

	private static function extractFileName(url:String):String
	{
		var cleanUrl:String = url.split("?")[0];
		var parts:Array<String> = cleanUrl.split("/");
		var name:String = parts.length > 0 ? parts[parts.length - 1] : "script.hx";
		if (!StringTools.endsWith(name, ".hx"))
		{
			name += ".hx";
		}
		return name;
	}
}
