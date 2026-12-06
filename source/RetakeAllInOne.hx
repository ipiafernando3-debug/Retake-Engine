package;

import flixel.FlxGame;
import openfl.Lib;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.events.UncaughtErrorEvent;
import backend.RetakePaths;
import backend.RetakeFullscreen;
import backend.RetakeBootstrapHX;
import editors.RetakeEditorHubState;

class RetakeAllInOne extends Sprite
{
	public static var gameWidth:Int = 1280;
	public static var gameHeight:Int = 720;
	public static var framerate:Int = 60;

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
			RetakeBootstrapHX.ensureDefaultScripts();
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

		var game:FlxGame = new FlxGame(w, h, RetakeEditorHubState, framerate, framerate, true, false);
		addChild(game);

		RetakeFullscreen.apply();
	}

	private function onUncaughtError(e:UncaughtErrorEvent):Void
	{
		var msg:String = e != null ? Std.string(e.error) : "Error desconocido";
		RetakePaths.writeCrashLog("Error no controlado:\n" + msg);
	}
}
