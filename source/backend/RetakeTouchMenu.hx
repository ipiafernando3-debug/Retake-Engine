package backend;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;

class RetakeTouchMenu
{
	public static var dragThreshold:Float = 12;
	private static var totalDragY:Float = 0;
	private static var isDragging:Bool = false;

	public static function checkTapSelection(items:FlxTypedGroup<FlxSprite>, currentSelected:Int):{index:Int, confirmed:Bool}
	{
		var result = {index: -1, confirmed: false};

		if (FlxG.mouse.justPressed)
		{
			totalDragY = 0;
			isDragging = false;
		}

		if (FlxG.mouse.pressed)
		{
			totalDragY += Math.abs(FlxG.mouse.deltaY);
			if (totalDragY > dragThreshold)
			{
				isDragging = true;
			}
		}

		if (FlxG.mouse.justReleased && !isDragging && items != null)
		{
			for (i in 0...items.length)
			{
				var item:FlxSprite = items.members[i];
				if (item != null && item.visible && FlxG.mouse.overlaps(item))
				{
					result.index = i;
					result.confirmed = (i == currentSelected);
					break;
				}
			}
		}

		return result;
	}

	public static function getScrollDelta():Float
	{
		if (FlxG.mouse.pressed)
		{
			return FlxG.mouse.deltaY;
		}
		return 0;
	}
}
