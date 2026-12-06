package;

import flixel.FlxG;
import flixel.FlxGame;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import haxe.Http;
import haxe.Json;
import openfl.Lib;
import openfl.display.BitmapData;
import openfl.display.Sprite;
import openfl.display.StageDisplayState;
import openfl.events.Event;
import openfl.events.UncaughtErrorEvent;
import sys.FileSystem;
import sys.io.File;

#if android
import lime.system.JNI;
#end

class RetakeAllInOne extends Sprite
{
	public static var gameWidth:Int = 1280;
	public static var gameHeight:Int = 720;
	public static var framerate:Int = 60;

	public static var rootDir:String = "";
	public static var assetsDir:String = "";
	public static var modsDir:String = "";
	public static var crashDir:String = "";
	public static var saveDir:String = "";
	public static var activeMod:String = "";

	public static var storageGranted:Bool = false;
	public static var lastStatusMessage:String = "";

	public function new()
	{
		super();
		if (stage != null)
		{
			startAll();
		}
		else
		{
			addEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
		}
	}

	private function onAddedToStage(e:Event):Void
	{
		removeEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
		startAll();
	}

	private function startAll():Void
	{
		Lib.current.loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onUncaughtError);

		requestStoragePermissionIfNeeded();
		setupFolders();
		createBaseScripts();

		var w:Int = Lib.current.stage.stageWidth > 0 ? Lib.current.stage.stageWidth : gameWidth;
		var h:Int = Lib.current.stage.stageHeight > 0 ? Lib.current.stage.stageHeight : gameHeight;

		var game:FlxGame = new FlxGame(w, h, RetakeStartState, framerate, framerate, true, false);
		addChild(game);

		applyFullscreen();
	}

	public static function hasRealStorageAccess():Bool
	{
		#if android
		try
		{
			var testRoot:String = "/storage/emulated/0/.re/";
			if (!FileSystem.exists(testRoot))
			{
				FileSystem.createDirectory(testRoot);
			}
			var probeFile:String = testRoot + ".perm_test";
			File.saveContent(probeFile, "ok");
			if (FileSystem.exists(probeFile))
			{
				FileSystem.deleteFile(probeFile);
				return true;
			}
		}
		catch (_:Dynamic) {}
		return false;
		#else
		return true;
		#end
	}

	public static function requestStoragePermissionIfNeeded():Void
	{
		#if android
		if (hasRealStorageAccess())
		{
			storageGranted = true;
			lastStatusMessage = "Acceso a archivos concedido en /storage/emulated/0/.re/";
			return;
		}

		try
		{
			var getInstance = JNI.createStaticMethod("org/haxe/lime/GameActivity", "getInstance", "()Lorg/haxe/lime/GameActivity;");
			if (getInstance != null)
			{
				var activity:Dynamic = getInstance();
				if (activity != null)
				{
					var perms:Array<String> = [
						"android.permission.READ_EXTERNAL_STORAGE",
						"android.permission.WRITE_EXTERNAL_STORAGE"
					];
					var reqPerm = JNI.createMemberMethod("android/app/Activity", "requestPermissions", "([Ljava/lang/String;I)V");
					if (reqPerm != null)
					{
						reqPerm(activity, perms, 1001);
					}

					var sdkField = JNI.createStaticField("android/os/Build$VERSION", "SDK_INT", "I");
					var sdkInt:Int = 0;
					if (sdkField != null)
					{
						try
						{
							sdkInt = Std.int(Reflect.field(sdkField, "value"));
						}
						catch (_:Dynamic)
						{
							sdkInt = 30;
						}
					}

					if (sdkInt >= 30)
					{
						var intentCtor = JNI.createMemberMethod("android/content/Intent", "<init>", "(Ljava/lang/String;Landroid/net/Uri;)V");
						var uriParse = JNI.createStaticMethod("android/net/Uri", "parse", "(Ljava/lang/String;)Landroid/net/Uri;");
						if (intentCtor != null && uriParse != null)
						{
							var uriObj:Dynamic = uriParse("package:com.retake.fnf");
							var intentObj:Dynamic = intentCtor("android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION", uriObj);
							var startActivity = JNI.createMemberMethod("android/app/Activity", "startActivity", "(Landroid/content/Intent;)V");
							if (intentObj != null && startActivity != null)
							{
								startActivity(activity, intentObj);
								storageGranted = false;
								lastStatusMessage = "Activa 'Permitir acceso a administrar todos los archivos' y vuelve al juego.";
								return;
							}
						}
					}

					storageGranted = false;
					lastStatusMessage = "Permiso de archivos solicitado. Toca Permitir en el cuadro de Android.";
					return;
				}
			}
		}
		catch (e:Dynamic)
		{
			lastStatusMessage = "Aviso al pedir permiso: " + Std.string(e);
		}
		#else
		storageGranted = true;
		lastStatusMessage = "Almacenamiento local listo.";
		#end
	}

	public static function setupFolders():Void
	{
		#if android
		rootDir = "/storage/emulated/0/.re/";
		#else
		rootDir = ".re/";
		#end

		assetsDir = rootDir + "assets/";
		modsDir = rootDir + "mods/";
		crashDir = rootDir + "crash/";
		saveDir = rootDir + "save/";

		var dirs:Array<String> = [
			rootDir,
			assetsDir,
			assetsDir + "scripts/",
			assetsDir + "images/",
			assetsDir + "images/stages/",
			assetsDir + "sounds/",
			assetsDir + "music/",
			assetsDir + "data/charts/",
			assetsDir + "data/weeks/",
			assetsDir + "data/characters/",
			assetsDir + "data/stages/",
			assetsDir + "data/menus/",
			modsDir,
			modsDir + "example_mod/",
			modsDir + "example_mod/images/",
			modsDir + "example_mod/data/",
			crashDir,
			saveDir
		];

		var allCreated:Bool = true;
		for (d in dirs)
		{
			if (!FileSystem.exists(d))
			{
				try
				{
					FileSystem.createDirectory(d);
				}
				catch (_:Dynamic)
				{
					allCreated = false;
				}
			}
		}

		if (FileSystem.exists(rootDir))
		{
			storageGranted = allCreated;
			lastStatusMessage = "Carpeta externa: " + rootDir;
		}
		else
		{
			storageGranted = false;
			lastStatusMessage = "Sin acceso aún a " + rootDir + ". Concede permiso de archivos.";
		}
	}

	/**
	 * Descarga un archivo de red hacia una ruta local si no existe o si se fuerza.
	 * Útil para bajar assets/mods faltantes hacia .re/assets/ o .re/mods/.
	 */
	public static function downloadFileTo(url:String, destPath:String, overwrite:Bool = false):Bool
	{
		if (url == null || StringTools.trim(url) == "") return false;
		setupFolders();

		if (!overwrite && FileSystem.exists(destPath) && !FileSystem.isDirectory(destPath))
		{
			lastStatusMessage = "Ya existe: " + destPath;
			return true;
		}

		try
		{
			var dir:String = haxe.io.Path.directory(destPath);
			if (dir != "" && !FileSystem.exists(dir))
			{
				FileSystem.createDirectory(dir);
			}

			var downloadedData:String = null;
			var failed:Bool = false;
			var http = new Http(url);

			http.onData = function(data:String) {
				downloadedData = data;
			};
			http.onError = function(err:String) {
				failed = true;
				writeCrash("Error descargando " + url + " -> " + destPath + ":\n" + err);
			};

			http.request(false);

			if (!failed && downloadedData != null)
			{
				File.saveContent(destPath, downloadedData);
				lastStatusMessage = "Descargado en: " + destPath;
				return true;
			}
		}
		catch (e:Dynamic)
		{
			writeCrash("Excepcion descargando " + url + ":\n" + Std.string(e));
		}

		lastStatusMessage = "No se pudo descargar: " + url;
		return false;
	}

	/**
	 * Descarga un paquete/lista de recursos clave (URL -> ruta relativa dentro de .re/).
	 */
	public static function downloadResourcePack(items:Array<{url:String, relPath:String}>):Int
	{
		setupFolders();
		var okCount:Int = 0;
		for (item in items)
		{
			var cleanRel:String = StringTools.ltrim(item.relPath);
			if (StringTools.startsWith(cleanRel, "/")) cleanRel = cleanRel.substr(1);
			var target:String = rootDir + cleanRel;
			if (downloadFileTo(item.url, target, false))
			{
				okCount++;
			}
		}
		lastStatusMessage = "Descarga completada: " + okCount + "/" + items.length + " archivos en " + rootDir;
		return okCount;
	}

	public static function getTargetDataFolder(subFolder:String):String
	{
		setupFolders();
		var baseFolder:String = (activeMod != null && StringTools.trim(activeMod) != "")
			? (modsDir + StringTools.trim(activeMod) + "/data/" + subFolder + "/")
			: (assetsDir + "data/" + subFolder + "/");

		if (!FileSystem.exists(baseFolder))
		{
			FileSystem.createDirectory(baseFolder);
		}
		return baseFolder;
	}

	public static function getAvailableMods():Array<String>
	{
		setupFolders();
		var list:Array<String> = [""];
		if (FileSystem.exists(modsDir) && FileSystem.isDirectory(modsDir))
		{
			for (entry in FileSystem.readDirectory(modsDir))
			{
				if (FileSystem.isDirectory(modsDir + entry))
				{
					list.push(entry);
				}
			}
		}
		return list;
	}

	public static function loadBitmapSafe(path:String):Null<BitmapData>
	{
		if (path == null || StringTools.trim(path) == "") return null;
		var candidates:Array<String> = [path];

		if (activeMod != null && StringTools.trim(activeMod) != "")
		{
			candidates.push(modsDir + activeMod + "/images/" + path);
			candidates.push(modsDir + activeMod + "/images/stages/" + path);
		}
		candidates.push(assetsDir + "images/" + path);
		candidates.push(assetsDir + "images/stages/" + path);

		for (p in candidates)
		{
			if (FileSystem.exists(p) && !FileSystem.isDirectory(p))
			{
				try
				{
					return BitmapData.fromFile(p);
				}
				catch (_:Dynamic) {}
			}
		}
		return null;
	}

	private static function createBaseScripts():Void
	{
		if (!FileSystem.exists(assetsDir + "scripts/")) return;

		var scriptsPath:String = assetsDir + "scripts/";
		var defaults:Map<String, String> = [
			"menu_retake.hx" => "// Retake Engine - Script de menus\nfunction onMenuCreate(name) { trace(name); }\n",
			"gameplay_retake.hx" => "// Retake Engine - Script de gameplay\nfunction onSongStart(song) { trace(song); }\n",
			"mod_bridge.hx" => "// Retake Engine - Puente de mods\nfunction onModLoaded(modName) { trace(modName); }\n"
		];

		for (fileName in defaults.keys())
		{
			var fullPath:String = scriptsPath + fileName;
			if (!FileSystem.exists(fullPath))
			{
				try
				{
					File.saveContent(fullPath, defaults.get(fileName));
				}
				catch (_:Dynamic) {}
			}
		}
	}

	public static function applyFullscreen():Void
	{
		try
		{
			#if (desktop || mobile)
			if (Lib.current != null && Lib.current.stage != null)
			{
				Lib.current.stage.displayState = StageDisplayState.FULL_SCREEN_INTERACTIVE;
			}
			if (FlxG.stage != null)
			{
				FlxG.stage.displayState = StageDisplayState.FULL_SCREEN_INTERACTIVE;
			}
			#end

			#if android
			var getInstance = JNI.createStaticMethod("org/haxe/lime/GameActivity", "getInstance", "()Lorg/haxe/lime/GameActivity;");
			if (getInstance != null)
			{
				var activity:Dynamic = getInstance();
				if (activity != null)
				{
					var getWindow = JNI.createMemberMethod("android/app/Activity", "getWindow", "()Landroid/view/Window;");
					var window:Dynamic = getWindow(activity);
					if (window != null)
					{
						var getDecorView = JNI.createMemberMethod("android/view/Window", "getDecorView", "()Landroid/view/View;");
						var decorView:Dynamic = getDecorView(window);
						if (decorView != null)
						{
							var setVis = JNI.createMemberMethod("android/view/View", "setSystemUiVisibility", "(I)V");
							setVis(decorView, 4096 | 2 | 4 | 512 | 1024 | 256);
						}
					}
				}
			}
			#end
		}
		catch (_:Dynamic) {}
	}

	public static function saveJsonFile(path:String, data:Dynamic):Bool
	{
		try
		{
			var dir:String = haxe.io.Path.directory(path);
			if (dir != "" && !FileSystem.exists(dir))
			{
				FileSystem.createDirectory(dir);
			}
			File.saveContent(path, Json.stringify(data, null, "\t"));
			return true;
		}
		catch (e:Dynamic)
		{
			writeCrash("Error guardando JSON:\n" + Std.string(e));
			return false;
		}
	}

	public static function writeCrash(msg:String):Void
	{
		setupFolders();
		if (!FileSystem.exists(crashDir)) return;
		var stamp:String = DateTools.format(Date.now(), "%Y-%m-%d_%H-%M-%S");
		try
		{
			File.saveContent(crashDir + "crash_" + stamp + ".txt", msg);
		}
		catch (_:Dynamic) {}
	}

	private function onUncaughtError(e:UncaughtErrorEvent):Void
	{
		writeCrash("Error no controlado:\n" + Std.string(e.error));
	}
}

class RetakeStartState extends FlxState
{
	private var permBtn:FlxSprite;
	private var permTxt:FlxText;
	private var dlBtn:FlxSprite;
	private var dlTxt:FlxText;
	private var statusTxt:FlxText;

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF101018;

		var txt = new FlxText(30, 24, FlxG.width - 140,
			"RETAKE ENGINE LISTO\n"
			+ "Ruta externa: " + RetakeAllInOne.rootDir + "\n"
			+ "Toca (E) arriba a la derecha para abrir los editores.");
		txt.size = 20;
		txt.color = FlxColor.WHITE;
		add(txt);

		permBtn = new FlxSprite(30, 140);
		permBtn.makeGraphic(360, 48, 0xFF2B4C7E);
		add(permBtn);

		permTxt = new FlxText(40, 152, 340, "1. Pedir acceso a archivos y crear .re");
		permTxt.size = 16;
		permTxt.color = FlxColor.WHITE;
		add(permTxt);

		dlBtn = new FlxSprite(410, 140);
		dlBtn.makeGraphic(390, 48, 0xFF2E6F40);
		add(dlBtn);

		dlTxt = new FlxText(420, 152, 370, "2. Descargar recursos base/mod en .re");
		dlTxt.size = 16;
		dlTxt.color = FlxColor.WHITE;
		add(dlTxt);

		statusTxt = new FlxText(30, 210, FlxG.width - 60, "Estado: " + RetakeAllInOne.lastStatusMessage);
		statusTxt.size = 16;
		statusTxt.color = 0xFFFFD166;
		add(statusTxt);

		add(new RetakeFloatingEButton(function() {
			FlxG.switchState(new RetakeEditorSelectorState());
		}));
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.mouse.justPressed)
		{
			if (FlxG.mouse.overlaps(permBtn))
			{
				RetakeAllInOne.requestStoragePermissionIfNeeded();
				RetakeAllInOne.setupFolders();
				statusTxt.text = "Estado: " + RetakeAllInOne.lastStatusMessage;
			}
			else if (FlxG.mouse.overlaps(dlBtn))
			{
				RetakeAllInOne.requestStoragePermissionIfNeeded();
				RetakeAllInOne.setupFolders();

				var samplePack:Array<{url:String, relPath:String}> = [
					{
						url: "https://raw.githubusercontent.com/HaxeFoundation/haxe/development/README.md",
						relPath: "assets/scripts/readme_check.txt"
					}
				];
				RetakeAllInOne.downloadResourcePack(samplePack);
				statusTxt.text = "Estado: " + RetakeAllInOne.lastStatusMessage;
			}
		}
	}
}

class RetakeFloatingEButton extends FlxSpriteGroup
{
	private var box:FlxSprite;
	private var label:FlxText;
	private var onPress:Void->Void;

	public function new(callback:Void->Void)
	{
		super(FlxG.width - 88, 24);
		onPress = callback;

		box = new FlxSprite(0, 0);
		box.makeGraphic(64, 64, 0xFF282840);
		box.scrollFactor.set(0, 0);
		add(box);

		label = new FlxText(0, 16, 64, "(E)");
		label.setFormat(null, 24, FlxColor.WHITE, CENTER);
		label.scrollFactor.set(0, 0);
		add(label);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (FlxG.mouse.justPressed && FlxG.mouse.overlaps(box))
		{
			if (onPress != null) onPress();
		}
	}
}

class RetakeEditorSelectorState extends FlxState
{
	private var names:Array<String> = [
		"1. Chart Editor",
		"2. Week Editor",
		"3. Character Editor",
		"4. Stage Editor (Tiempo Real)",
		"5. Menu Editor (Title / Main / Story / Freeplay)"
	];
	private var buttons:FlxTypedGroup<FlxSprite>;
	private var modCycleBox:FlxSprite;
	private var modCycleText:FlxText;
	private var modsList:Array<String>;
	private var modIndex:Int = 0;

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF141420;

		modsList = RetakeAllInOne.getAvailableMods();
		var foundIdx = modsList.indexOf(RetakeAllInOne.activeMod);
		if (foundIdx != -1) modIndex = foundIdx;

		var title = new FlxText(24, 20, FlxG.width - 48, "EDITORES DE RETAKE ENGINE - TOCA UNO PARA ABRIR");
		title.size = 22;
		title.color = FlxColor.WHITE;
		add(title);

		modCycleBox = new FlxSprite(24, 54);
		modCycleBox.makeGraphic(480, 34, 0xFF33334D);
		add(modCycleBox);

		modCycleText = new FlxText(34, 60, 460, "");
		modCycleText.size = 15;
		modCycleText.color = 0xFFFFD166;
		add(modCycleText);
		refreshModLabel();

		buttons = new FlxTypedGroup<FlxSprite>();
		add(buttons);

		for (i in 0...names.length)
		{
			var y:Float = 104 + (i * 76);
			var btn = new FlxSprite(24, y);
			btn.makeGraphic(Std.int(Math.min(780, FlxG.width - 48)), 62, 0xFF26263A);
			buttons.add(btn);

			var t = new FlxText(40, y + 17, 740, names[i]);
			t.size = 20;
			t.color = FlxColor.WHITE;
			add(t);
		}
	}

	private function refreshModLabel():Void
	{
		var current = modsList[modIndex];
		RetakeAllInOne.activeMod = (current != null) ? current : "";
		var destino = RetakeAllInOne.activeMod == "" ? "Base (.re/assets/)" : "Mod: " + RetakeAllInOne.activeMod;
		modCycleText.text = "Destino guardado: " + destino + "  [Toca aqui para cambiar]";
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (FlxG.mouse.justPressed)
		{
			if (FlxG.mouse.overlaps(modCycleBox))
			{
				modIndex = (modIndex + 1) % modsList.length;
				refreshModLabel();
				return;
			}

			for (i in 0...buttons.length)
			{
				if (FlxG.mouse.overlaps(buttons.members[i]))
				{
					openEditor(i);
					break;
				}
			}
		}
	}

	private function openEditor(index:Int):Void
	{
		switch (index)
		{
			case 0: FlxG.switchState(new AllInOneChartEditor());
			case 1: FlxG.switchState(new AllInOneWeekEditor());
			case 2: FlxG.switchState(new AllInOneCharacterEditor());
			case 3: FlxG.switchState(new AllInOneStageEditor());
			case 4: FlxG.switchState(new AllInOneMenuEditor());
		}
	}
}

class AllInOneChartEditor extends FlxState
{
	private var notes:Array<{time:Float, lane:Int}> = [];
	private var noteGroup:FlxTypedGroup<FlxSprite>;
	private var hud:FlxText;
	private var gridX:Float = 440;
	private var laneW:Float = 100;

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF151520;

		for (i in 0...4)
		{
			var col = new FlxSprite(gridX + (i * laneW), 0);
			col.makeGraphic(Std.int(laneW - 4), FlxG.height, (i % 2 == 0) ? 0xFF232332 : 0xFF1B1B28);
			add(col);
		}

		noteGroup = new FlxTypedGroup<FlxSprite>();
		add(noteGroup);

		hud = new FlxText(20, 20, 400, "CHART EDITOR\nToca en los 4 carriles para poner notas.\n[S] Guardar");
		hud.size = 16;
		hud.color = FlxColor.WHITE;
		add(hud);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (FlxG.mouse.justPressed && FlxG.mouse.x >= gridX && FlxG.mouse.x < gridX + (laneW * 4))
		{
			var lane:Int = Math.floor((FlxG.mouse.x - gridX) / laneW);
			notes.push({time: FlxG.mouse.y * 5, lane: lane});
			var spr = new FlxSprite(gridX + (lane * laneW) + 10, FlxG.mouse.y - 14);
			spr.makeGraphic(Std.int(laneW - 24), 28, 0xFFFFD166);
			noteGroup.add(spr);
		}
		if (FlxG.keys.justPressed.S)
		{
			var outPath = RetakeAllInOne.getTargetDataFolder("charts") + "chart_retake.json";
			RetakeAllInOne.saveJsonFile(outPath, {notes: notes});
		}
	}
}

class AllInOneWeekEditor extends FlxState
{
	private var hideBaseWeeks:Bool = true;
	private var hud:FlxText;

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF181522;
		hud = new FlxText(24, 24, FlxG.width - 48, "");
		hud.size = 20;
		hud.color = FlxColor.WHITE;
		add(hud);
		refresh();
	}

		override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.mouse.justPressed)
		{
			if (FlxG.mouse.overlaps(permBtn))
			{
				RetakeAllInOne.requestStoragePermissionIfNeeded();
				RetakeAllInOne.setupFolders();
				statusTxt.text = "Estado: " + RetakeAllInOne.lastStatusMessage;
			}
			else if (FlxG.mouse.overlaps(dlBtn))
			{
				RetakeAllInOne.requestStoragePermissionIfNeeded();
				RetakeAllInOne.setupFolders();

				var samplePack:Array<{url:String, relPath:String}> = [
					{
						url: "https://raw.githubusercontent.com/HaxeFoundation/haxe/development/README.md",
						relPath: "assets/scripts/readme_check.txt"
					}
				];
				RetakeAllInOne.downloadResourcePack(samplePack);
				statusTxt.text = "Estado: " + RetakeAllInOne.lastStatusMessage;
			}
		}
	}
}

class RetakeFloatingEButton extends FlxSpriteGroup
{
	private var box:FlxSprite;
	private var label:FlxText;
	private var onPress:Void->Void;

	public function new(callback:Void->Void)
	{
		super(FlxG.width - 88, 24);
		onPress = callback;

		box = new FlxSprite(0, 0);
		box.makeGraphic(64, 64, 0xFF282840);
		box.scrollFactor.set(0, 0);
		add(box);

		label = new FlxText(0, 16, 64, "(E)");
		label.setFormat(null, 24, FlxColor.WHITE, CENTER);
		label.scrollFactor.set(0, 0);
		add(label);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (FlxG.mouse.justPressed && FlxG.mouse.overlaps(box))
		{
			if (onPress != null) onPress();
		}
	}
}

class RetakeEditorSelectorState extends FlxState
{
	private var names:Array<String> = [
		"1. Chart Editor",
		"2. Week Editor",
		"3. Character Editor",
		"4. Stage Editor (Tiempo Real)",
		"5. Menu Editor (Title / Main / Story / Freeplay)"
	];
	private var buttons:FlxTypedGroup<FlxSprite>;
	private var modCycleBox:FlxSprite;
	private var modCycleText:FlxText;
	private var modsList:Array<String>;
	private var modIndex:Int = 0;

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF141420;

		modsList = RetakeAllInOne.getAvailableMods();
		var foundIdx = modsList.indexOf(RetakeAllInOne.activeMod);
		if (foundIdx != -1) modIndex = foundIdx;

		var title = new FlxText(24, 20, FlxG.width - 48, "EDITORES DE RETAKE ENGINE - TOCA UNO PARA ABRIR");
		title.size = 22;
		title.color = FlxColor.WHITE;
		add(title);

		modCycleBox = new FlxSprite(24, 54);
		modCycleBox.makeGraphic(480, 34, 0xFF33334D);
		add(modCycleBox);

		modCycleText = new FlxText(34, 60, 460, "");
		modCycleText.size = 15;
		modCycleText.color = 0xFFFFD166;
		add(modCycleText);
		refreshModLabel();

		buttons = new FlxTypedGroup<FlxSprite>();
		add(buttons);

		for (i in 0...names.length)
		{
			var y:Float = 104 + (i * 76);
			var btn = new FlxSprite(24, y);
			btn.makeGraphic(Std.int(Math.min(780, FlxG.width - 48)), 62, 0xFF26263A);
			buttons.add(btn);

			var t = new FlxText(40, y + 17, 740, names[i]);
			t.size = 20;
			t.color = FlxColor.WHITE;
			add(t);
		}
	}

	private function refreshModLabel():Void
	{
		var current = modsList[modIndex];
		RetakeAllInOne.activeMod = (current != null) ? current : "";
		var destino = RetakeAllInOne.activeMod == "" ? "Base (.re/assets/)" : "Mod: " + RetakeAllInOne.activeMod;
		modCycleText.text = "Destino guardado: " + destino + "  [Toca aqui para cambiar]";
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (FlxG.mouse.justPressed)
		{
			if (FlxG.mouse.overlaps(modCycleBox))
			{
				modIndex = (modIndex + 1) % modsList.length;
				refreshModLabel();
				return;
			}

			for (i in 0...buttons.length)
			{
				if (FlxG.mouse.overlaps(buttons.members[i]))
				{
					openEditor(i);
					break;
				}
			}
		}
	}

	private function openEditor(index:Int):Void
	{
		switch (index)
		{
			case 0: FlxG.switchState(new AllInOneChartEditor());
			case 1: FlxG.switchState(new AllInOneWeekEditor());
			case 2: FlxG.switchState(new AllInOneCharacterEditor());
			case 3: FlxG.switchState(new AllInOneStageEditor());
			case 4: FlxG.switchState(new AllInOneMenuEditor());
		}
	}
}

class AllInOneChartEditor extends FlxState
{
	private var notes:Array<{time:Float, lane:Int}> = [];
	private var noteGroup:FlxTypedGroup<FlxSprite>;
	private var hud:FlxText;
	private var gridX:Float = 440;
	private var laneW:Float = 100;

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF151520;

		for (i in 0...4)
		{
			var col = new FlxSprite(gridX + (i * laneW), 0);
			col.makeGraphic(Std.int(laneW - 4), FlxG.height, (i % 2 == 0) ? 0xFF232332 : 0xFF1B1B28);
			add(col);
		}

		noteGroup = new FlxTypedGroup<FlxSprite>();
		add(noteGroup);

		hud = new FlxText(20, 20, 400, "CHART EDITOR\nToca en los 4 carriles para poner notas.\n[S] Guardar");
		hud.size = 16;
		hud.color = FlxColor.WHITE;
		add(hud);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (FlxG.mouse.justPressed && FlxG.mouse.x >= gridX && FlxG.mouse.x < gridX + (laneW * 4))
		{
			var lane:Int = Math.floor((FlxG.mouse.x - gridX) / laneW);
			notes.push({time: FlxG.mouse.y * 5, lane: lane});
			var spr = new FlxSprite(gridX + (lane * laneW) + 10, FlxG.mouse.y - 14);
			spr.makeGraphic(Std.int(laneW - 24), 28, 0xFFFFD166);
			noteGroup.add(spr);
		}
		if (FlxG.keys.justPressed.S)
		{
			var outPath = RetakeAllInOne.getTargetDataFolder("charts") + "chart_retake.json";
			RetakeAllInOne.saveJsonFile(outPath, {notes: notes});
		}
	}
}

class AllInOneWeekEditor extends FlxState
{
	private var hideBaseWeeks:Bool = true;
	private var hud:FlxText;

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF181522;
		hud = new FlxText(24, 24, FlxG.width - 48, "");
		hud.size = 20;
		hud.color = FlxColor.WHITE;
		add(hud);
		refresh();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (FlxG.keys.justPressed.H)
		{
			hideBaseWeeks = !hideBaseWeeks;
			refresh();
		}
		if (FlxG.keys.justPressed.S)
		{
			var outPath = RetakeAllInOne.getTargetDataFolder("weeks") + "week_retake.json";
			RetakeAllInOne.saveJsonFile(outPath, {
				weekName: "week-retake",
				hideBaseWeeks: hideBaseWeeks
			});
		}
	}

	private function refresh():Void
	{
		hud.text = "WEEK EDITOR\n\nhideBaseWeeks: " + (hideBaseWeeks ? "SI" : "NO") + "\n[H] Cambiar hideBaseWeeks\n[S] Guardar";
	}
}

class AllInOneCharacterEditor extends FlxState
{
	private var spriteChar:FlxSprite;
	private var offX:Float = 0;
	private var offY:Float = 0;
	private var hud:FlxText;

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF1C1C28;
		spriteChar = new FlxSprite(FlxG.width * 0.5 - 80, FlxG.height * 0.5 - 110);
		spriteChar.makeGraphic(160, 220, 0xFF4ECDC4);
		add(spriteChar);

		hud = new FlxText(24, 24, 500, "");
		hud.size = 18;
		hud.color = FlxColor.WHITE;
		add(hud);
		refresh();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (FlxG.keys.justPressed.LEFT) offX -= 5;
		if (FlxG.keys.justPressed.RIGHT) offX += 5;
		if (FlxG.keys.justPressed.UP) offY -= 5;
		if (FlxG.keys.justPressed.DOWN) offY += 5;

		spriteChar.x = (FlxG.width * 0.5 - 80) + offX;
		spriteChar.y = (FlxG.height * 0.5 - 110) + offY;
		refresh();

		if (FlxG.keys.justPressed.S)
		{
			var outPath = RetakeAllInOne.getTargetDataFolder("characters") + "char_retake.json";
			RetakeAllInOne.saveJsonFile(outPath, {
				offsetX: offX,
				offsetY: offY
			});
		}
	}

	private function refresh():Void
	{
		hud.text = "CHARACTER EDITOR\nOffset X: " + offX + " | Offset Y: " + offY + "\n[Flechas] Mover\n[S] Guardar";
	}
}

class AllInOneStageEditor extends FlxState
{
	private var pieces:Array<{name:String, x:Float, y:Float}> = [
		{name: "bg.png", x: 140, y: 90},
		{name: "prop1.png", x: 300, y: 260},
		{name: "prop2.png", x: 650, y: 320}
	];
	private var sprites:Array<FlxSprite> = [];
	private var selected:Int = 0;
	private var dragging:Bool = false;
	private var hud:FlxText;

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF101016;

		for (i in 0...pieces.length)
		{
			var p = pieces[i];
			var s = new FlxSprite(p.x, p.y);
			var bmp = RetakeAllInOne.loadBitmapSafe(p.name);
			if (bmp != null)
			{
				s.loadGraphic(bmp);
			}
			else
			{
				var w = (i == 0) ? 900 : 180;
				var h = (i == 0) ? 500 : 130;
				var col = (i == 0) ? 0xFF232738 : (i == 1 ? 0xFFFFD166 : 0xFF06D6A0);
				s.makeGraphic(w, h, col);
			}
			add(s);
			sprites.push(s);
		}

		hud = new FlxText(20, 20, 620, "");
		hud.size = 16;
		hud.color = FlxColor.WHITE;
		add(hud);
		refresh();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.mouse.justPressed)
		{
			var idx:Int = sprites.length - 1;
			while (idx >= 0)
			{
				if (FlxG.mouse.overlaps(sprites[idx]))
				{
					selected = idx;
					dragging = true;
					break;
				}
				idx--;
			}
		}

		if (dragging && FlxG.mouse.pressed && selected >= 0)
		{
			pieces[selected].x = Math.round(FlxG.mouse.x - sprites[selected].width * 0.5);
			pieces[selected].y = Math.round(FlxG.mouse.y - sprites[selected].height * 0.5);
			sprites[selected].setPosition(pieces[selected].x, pieces[selected].y);
			refresh();
		}

		if (FlxG.mouse.justReleased)
		{
			dragging = false;
		}

		if (FlxG.keys.justPressed.S)
		{
			var outPath = RetakeAllInOne.getTargetDataFolder("stages") + "stage_retake.json";
			RetakeAllInOne.saveJsonFile(outPath, {pieces: pieces});
		}
	}

	private function refresh():Void
	{
		hud.text = "STAGE EDITOR (TIEMPO REAL)\nArrastra el fondo o las piezas en vivo (soporta PNG en .re/images/stages/ o del mod).\nPieza: " + pieces[selected].name + " (" + pieces[selected].x + ", " + pieces[selected].y + ")\n[S] Guardar";
	}
}

class AllInOneMenuEditor extends FlxState
{
	private var menus:Array<String> = ["title", "main", "story", "freeplay"];
	private var menuIdx:Int = 0;
	private var boxItem:FlxText;
	private var hud:FlxText;

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF191624;

		boxItem = new FlxText(200, 260, 400, "OPCION DE MENU");
		boxItem.size = 28;
		boxItem.color = FlxColor.YELLOW;
		add(boxItem);

		hud = new FlxText(20, 20, FlxG.width - 40, "");
		hud.size = 18;
		hud.color = FlxColor.WHITE;
		add(hud);
		refresh();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.mouse.pressed && FlxG.mouse.overlaps(boxItem))
		{
			boxItem.x = Math.round(FlxG.mouse.x - boxItem.width * 0.5);
			boxItem.y = Math.round(FlxG.mouse.y - boxItem.height * 0.5);
			refresh();
		}

		if (FlxG.keys.justPressed.M)
		{
			menuIdx = (menuIdx + 1) % menus.length;
			refresh();
		}

		if (FlxG.keys.justPressed.S)
		{
			var currentMenu:String = menus[menuIdx];
			var outPath = RetakeAllInOne.getTargetDataFolder("menus") + currentMenu + "_menu.json";
			RetakeAllInOne.saveJsonFile(outPath, {
				menu: currentMenu,
				x: boxItem.x,
				y: boxItem.y
			});
		}
	}

	private function refresh():Void
	{
		hud.text = "MENU EDITOR\nMenu actual: " + menus[menuIdx].toUpperCase() + " | Pos: (" + boxItem.x + ", " + boxItem.y + ")\nArrastra el texto | [M] Cambiar (Title / Main / Story / Freeplay) | [S] Guardar";
	}
}
