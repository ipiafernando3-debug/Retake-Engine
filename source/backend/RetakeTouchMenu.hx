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

		if (FlxG.mouse == null || items == null || items.members == null)
			return result;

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

		if (FlxG.mouse.justReleased && !isDragging)
		{
			for (i in 0...items.members.length)
			{
				var item:FlxSprite = items.members[i];
				if (item != null && item.visible && item.exists && FlxG.mouse.overlaps(item))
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
		if (FlxG.mouse != null && FlxG.mouse.pressed)
		{
			return FlxG.mouse.deltaY;
		}
		return 0;
	}
}
