package;

import flixel.FlxGame;
import flixel.FlxState;
import openfl.Lib;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.events.UncaughtErrorEvent;
import backend.RetakePaths;
import backend.RetakeFullscreen;
import backend.RetakeBootstrapHX;
import backend.RetakeRemoteHX;
import editors.RetakeEditorHubState;

class Main extends Sprite
{
	public static var gameWidth:Int = 1280;
	public static var gameHeight:Int = 720;
	public static var initialState:Class<FlxState> = RetakeEditorHubState;
	public static var framerate:Int = 60;

	public static var remoteScriptUrls:Array<String> = [];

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
		try
		{
			if (Lib.current != null && Lib.current.loaderInfo != null && Lib.current.loaderInfo.uncaughtErrorEvents != null)
			{
				Lib.current.loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onUncaughtError);
			}
		}
		catch (_:Dynamic) {}

		RetakePaths.init();

		#if sys
		if (RetakePaths.hasStorageAccess())
		{
			if (remoteScriptUrls != null && remoteScriptUrls.length > 0)
			{
				RetakeRemoteHX.fetchScriptsOrFallback(remoteScriptUrls);
			}
			else
			{
				RetakeBootstrapHX.ensureDefaultScripts();
			}
		}
		#end

		var w:Int = gameWidth;
		var h:Int = gameHeight;
		try
		{
			if (Lib.current != null && Lib.current.stage != null)
			{
				if (Lib.current.stage.stageWidth > 0) w = Lib.current.stage.stageWidth;
				if (Lib.current.stage.stageHeight > 0) h = Lib.current.stage.stageHeight;
			}
		}
		catch (_:Dynamic) {}

		var startState:Class<FlxState> = initialState != null ? initialState : RetakeEditorHubState;
		var game:FlxGame = new FlxGame(w, h, startState, framerate, framerate, true, false);
		addChild(game);

		RetakeFullscreen.apply();
	}

	private function onUncaughtError(event:UncaughtErrorEvent):Void
	{
		var msg:String = event != null ? Std.string(event.error) : "Error desconocido";
		RetakePaths.writeCrashLog("Error no controlado en Retake Engine:\n" + msg);
	}
}
