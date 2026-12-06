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
		catch (_:Dynamic) {}
	}

	private static function onStageActivate(e:Event):Void
	{
		try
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
		catch (_:Dynamic) {}
	}

	private static function onStageResize(e:Event):Void
	{
		try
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
		catch (_:Dynamic) {}
	}

	#if android
	private static function enableAndroidImmersiveMode():Void
	{
		try
		{
			var getInstance = JNI.createStaticMethod("org/haxe/lime/GameActivity", "getInstance", "()Lorg/haxe/lime/GameActivity;");
			if (getInstance != null)
			{
				var activity:Dynamic = getInstance();
				if (activity != null)
				{
					var getWindow = JNI.createMemberMethod("android/app/Activity", "getWindow", "()Landroid/view/Window;");
					if (getWindow != null)
					{
						var window:Dynamic = getWindow(activity);
						if (window != null)
						{
							var getDecorView = JNI.createMemberMethod("android/view/Window", "getDecorView", "()Landroid/view/View;");
							if (getDecorView != null)
							{
								var decorView:Dynamic = getDecorView(window);
								if (decorView != null)
								{
									var flags:Int = 4096 | 2 | 4 | 512 | 1024 | 256;
									var setSystemUiVisibility = JNI.createMemberMethod("android/view/View", "setSystemUiVisibility", "(I)V");
									if (setSystemUiVisibility != null)
									{
										setSystemUiVisibility(decorView, flags);
									}
								}
							}
						}
					}
				}
			}
		}
		catch (_:Dynamic) {}
	}
	#end
}
