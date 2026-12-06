package backend;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;

class RetakeHeatBox
{
	// Estado de los 4 carriles táctiles en Gameplay (0 = Izquierda, 1 = Abajo, 2 = Arriba, 3 = Derecha)
	public static var lanePressed:Array<Bool> = [false, false, false, false];
	public static var laneJustPressed:Array<Bool> = [false, false, false, false];
	public static var laneJustReleased:Array<Bool> = [false, false, false, false];

	// Control de arrastre/deslizamiento en menús
	public static var dragThreshold:Float = 12;
	private static var prevLanePressed:Array<Bool> = [false, false, false, false];
	private static var totalDragY:Float = 0;
	private static var isDragging:Bool = false;

	/**
	 * Actualiza el estado de las 4 zonas/carriles táctiles del Gameplay.
	 */
	public static function updateGameplay():Void
	{
		for (i in 0...4)
		{
			prevLanePressed[i] = lanePressed[i];
			lanePressed[i] = false;
			laneJustPressed[i] = false;
			laneJustReleased[i] = false;
		}

		var screenW:Float = FlxG.width > 0 ? FlxG.width : 1280;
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

	/**
	 * Selecciona o confirma opciones tocando directamente sobre los elementos del menú.
	 */
	public static function checkMenuTap(items:FlxTypedGroup<FlxSprite>, currentSelected:Int):{index:Int, confirmed:Bool}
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

	/**
	 * Devuelve el desplazamiento vertical al deslizar el dedo en menús.
	 */
	public static function getMenuScrollDelta():Float
	{
		if (FlxG.mouse.pressed)
		{
			return FlxG.mouse.deltaY;
		}
		return 0;
	}
}
