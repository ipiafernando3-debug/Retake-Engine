package;

import flixel.FlxGame;
import flixel.FlxState;
import openfl.Lib;
import openfl.display.Sprite;
import openfl.events.UncaughtErrorEvent;
import openfl.events.Event;
import backend.RetakePaths;
import backend.RetakeFullscreen;
import backend.RetakeBootstrapHX;
import backend.RetakeRemoteHX;

class Main extends Sprite
{
	public static var gameWidth:Int = 1280;
	public static var gameHeight:Int = 720;
	public static var initialState:Class<FlxState> = FlxState;
	public static var framerate:Int = 60;

	public static var remoteScriptUrls:Array<String> = [
		// "https://raw.githubusercontent.com/TU_USUARIO/Retake-Engine/main/templates/hx/menu_retake.hx",
		// "https://raw.githubusercontent.com/TU_USUARIO/Retake-Engine/main/templates/hx/gameplay_retake.hx",
		// "https://raw.githubusercontent.com/TU_USUARIO/Retake-Engine/main/templates/hx/mod_bridge.hx"
	];

	public function new()
	{
		super();

		if (stage != null)
		{
			init();
		}
		else
		{
			addEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
		}
	}

	private function onAddedToStage(e:Event):Void
	{
		removeEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
		init();
	}

	private function init():Void
	{
		RetakePaths.init();

		if (remoteScriptUrls.length > 0)
		{
			RetakeRemoteHX.fetchScriptsOrFallback(remoteScriptUrls);
		}
		else
		{
			RetakeBootstrapHX.ensureDefaultScripts();
		}

		Lib.current.loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onUncaughtError);

		var stageWidth:Int = Lib.current.stage.stageWidth;
		var stageHeight:Int = Lib.current.stage.stageHeight;

		if (stageWidth <= 0) stageWidth = gameWidth;
		if (stageHeight <= 0) stageHeight = gameHeight;

		var game:FlxGame = new FlxGame(stageWidth, stageHeight, initialState, framerate, framerate, true, false);
		addChild(game);

		RetakeFullscreen.apply();
	}

	private function onUncaughtError(event:UncaughtErrorEvent):Void
	{
		var msg:String = Std.string(event.error);
		RetakePaths.writeCrashLog("Error no controlado en Retake Engine:\n" + msg);
	}
}
