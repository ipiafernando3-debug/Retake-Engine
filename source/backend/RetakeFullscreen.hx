package backend;

import openfl.Lib;
import openfl.display.StageDisplayState;
import openfl.events.Event;
import flixel.FlxG;

#if android
import lime.system.JNI;
#end

class RetakeFullscreen
{
	private static var initialized:Bool = false;

	public static function apply():Void
	{
		try
		{
			if (Lib.current != null && Lib.current.stage != null)
			{
				#if (desktop || mobile)
				Lib.current.stage.displayState = StageDisplayState.FULL_SCREEN_INTERACTIVE;
				#end
			}

			if (FlxG.stage != null)
			{
				#if (desktop || mobile)
				FlxG.stage.displayState = StageDisplayState.FULL_SCREEN_INTERACTIVE;
				#end
			}

			#if android
			enableAndroidImmersiveMode();
			#end

			if (!initialized && Lib.current != null && Lib.current.stage != null)
			{
				initialized = true;
				Lib.current.stage.addEventListener(Event.ACTIVATE, onStageActivate);
				Lib.current.stage.addEventListener(Event.RESIZE, onStageResize);
			}
		}
		catch (e:Dynamic)
		{
			RetakePaths.writeCrashLog("Error aplicando pantalla completa:\n" + Std.string(e));
		}
	}

	private static function onStageActivate(e:Event):Void
	{
		#if (desktop || mobile)
		if (Lib.current != null && Lib.current.stage != null)
		{
			Lib.current.stage.displayState = StageDisplayState.FULL_SCREEN_INTERACTIVE;
		}
		#end

		#if android
		enableAndroidImmersiveMode();
		#end
	}

	private static function onStageResize(e:Event):Void
	{
		if (FlxG.game != null && Lib.current != null && Lib.current.stage != null)
		{
			var w:Int = Lib.current.stage.stageWidth;
			var h:Int = Lib.current.stage.stageHeight;
			if (w > 0 && h > 0)
			{
				FlxG.resizeGame(w, h);
			}
		}
	}

	#if android
	private static function enableAndroidImmersiveMode():Void
	{
		try
		{
			var runOnUiThread = JNI.createStaticMethod("org/haxe/lime/GameActivity", "getInstance", "()Lorg/haxe/lime/GameActivity;");
			if (runOnUiThread != null)
			{
				var activity:Dynamic = runOnUiThread();
				if (activity != null)
				{
					var decorMethod = JNI.createMemberMethod("android/app/Activity", "getWindow", "()Landroid/view/Window;");
					var window:Dynamic = decorMethod(activity);
					if (window != null)
					{
						var getDecorView = JNI.createMemberMethod("android/view/Window", "getDecorView", "()Landroid/view/View;");
						var decorView:Dynamic = getDecorView(window);
						if (decorView != null)
						{
							// SYSTEM_UI_FLAG_IMMERSIVE_STICKY (4096) | HIDE_NAVIGATION (2) | FULLSCREEN (4) | LAYOUT_HIDE_NAVIGATION (512) | LAYOUT_FULLSCREEN (1024) | LAYOUT_STABLE (256)
							var flags:Int = 4096 | 2 | 4 | 512 | 1024 | 256;
							var setSystemUiVisibility = JNI.createMemberMethod("android/view/View", "setSystemUiVisibility", "(I)V");
							setSystemUiVisibility(decorView, flags);
						}
					}
				}
			}
		}
		catch (_:Dynamic)
		{
			// Si el dispositivo o plantilla Lime usa otro método nativo, no detiene el juego
		}
	}
	#end
}
