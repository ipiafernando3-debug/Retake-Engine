package editors;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class RetakeEditorButton extends FlxSpriteGroup
{
	private var caja:FlxSprite;
	private var texto:FlxText;
	private var accion:Void->Void;

	public function new(?alTocar:Void->Void)
	{
		super(FlxG.width - 88, 24);
		accion = alTocar;

		caja = new FlxSprite(0, 0);
		caja.makeGraphic(64, 64, 0xCC1E1E2E);
		caja.scrollFactor.set(0, 0);
		add(caja);

		texto = new FlxText(0, 16, 64, "(E)");
		texto.setFormat(null, 24, FlxColor.WHITE, CENTER);
		texto.scrollFactor.set(0, 0);
		add(texto);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.mouse.justPressed && FlxG.mouse.overlaps(caja))
		{
			if (accion != null)
			{
				accion();
			}
		}
	}
}
