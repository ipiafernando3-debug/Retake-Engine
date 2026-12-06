package editors;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class RetakeEditorButton extends FlxSpriteGroup
{
	public var bgBox:FlxSprite;
	public var labelText:FlxText;
	public var onClick:Void->Void;

	private var buttonSize:Int = 64;
	private var dragDistance:Float = 0;
	private var wasPressedInside:Bool = false;

	public function new(x:Float = 0, y:Float = 0, ?callback:Void->Void)
	{
		super(x, y);
		onClick = callback;

		// Si no se pasa X/Y, se ubica arriba a la derecha con margen limpio
		if (x == 0 && y == 0)
		{
			var w:Float = FlxG.width > 0 ? FlxG.width : 1280;
			this.x = w - buttonSize - 24;
			this.y = 24;
		}

		bgBox = new FlxSprite(0, 0);
		bgBox.makeGraphic(buttonSize, buttonSize, 0xCC1E1E2E);
		add(bgBox);

		labelText = new FlxText(0, 0, buttonSize, "(E)");
		labelText.setFormat(null, 24, FlxColor.WHITE, CENTER, OUTLINE, 0xFF000000);
		labelText.borderSize = 2;
		labelText.y = (buttonSize - labelText.height) * 0.5;
		add(labelText);

		// Evita que la cámara o los shaders del mundo desplacen o oculten el botón
		for (member in members)
		{
			if (member != null)
			{
				member.scrollFactor.set(0, 0);
			}
		}
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.mouse == null) return;

		if (FlxG.mouse.justPressed)
		{
			dragDistance = 0;
			wasPressedInside = FlxG.mouse.overlaps(bgBox);
			if (wasPressedInside)
			{
				bgBox.color = 0xFFFFD166;
				labelText.color = FlxColor.BLACK;
			}
		}

		if (FlxG.mouse.pressed && wasPressedInside)
		{
			dragDistance += Math.abs(FlxG.mouse.deltaX) + Math.abs(FlxG.mouse.deltaY);
		}

		if (FlxG.mouse.justReleased)
		{
			var releasedInside:Bool = FlxG.mouse.overlaps(bgBox);
			bgBox.color = FlxColor.WHITE;
			labelText.color = FlxColor.WHITE;

			if (wasPressedInside && releasedInside && dragDistance < 14)
			{
				if (onClick != null)
				{
					onClick();
				}
			}

			wasPressedInside = false;
			dragDistance = 0;
		}
	}
}
