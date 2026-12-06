package backend;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;

class RetakeHeatBox
{
	public static var lanePressed:Array<Bool> = [false, false, false, false];
	public static var laneJustPressed:Array<Bool> = [false, false, false, false];
	public static var laneJustReleased:Array<Bool> = [false, false, false, false];

	public static var dragThreshold:Float = 12;
	private static var prevLanePressed:Array<Bool> = [false, false, false, false];
	private static var totalDragY:Float = 0;
	private static var isDragging:Bool = false;

	public static function updateGameplay():Void
	{
		for (i in 0...4)
		{
			prevLanePressed[i] = lanePressed[i];
			lanePressed[i] = false;
			laneJustPressed[i] = false;
			laneJustReleased[i] = false;
		}

		var screenW:Float = (FlxG.width > 0) ? FlxG.width : 1280;
		var laneWidth:Float = screenW / 4.0;

		#if !FLX_NO_TOUCH
		if (FlxG.touches != null && FlxG.touches.list != null)
		{
			for (touch in FlxG.touches.list)
			{
				if (touch != null && touch.pressed)
				{
					var lane:Int = Math.floor(touch.screenX / laneWidth);
					if (lane < 0) lane = 0;
					if (lane > 3) lane = 3;
					lanePressed[lane] = true;
				}
			}
		}
		#end

		if (FlxG.mouse != null && FlxG.mouse.pressed)
		{
			var mouseLane:Int = Math.floor(FlxG.mouse.screenX / laneWidth);
			if (mouseLane < 0) mouseLane = 0;
			if (mouseLane > 3) mouseLane = 3;
			lanePressed[mouseLane] = true;
		}

		for (i in 0...4)
		{
			laneJustPressed[i] = lanePressed[i] && !prevLanePressed[i];
			laneJustReleased[i] = !lanePressed[i] && prevLanePressed[i];
		}
	}

	public static function checkMenuTap(items:FlxTypedGroup<FlxSprite>, currentSelected:Int):{index:Int, confirmed:Bool}
	{
		return RetakeTouchMenu.checkTapSelection(items, currentSelected);
	}

	public static function getMenuScrollDelta():Float
	{
		return RetakeTouchMenu.getScrollDelta();
	}
}
