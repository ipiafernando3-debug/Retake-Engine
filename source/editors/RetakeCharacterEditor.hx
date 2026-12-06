package editors;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import openfl.display.BitmapData;
import backend.RetakeEditorData;

class RetakeCharacterEditor extends FlxState
{
	public var charData:CharacterEditorData;
	public var modTarget:String = "";

	private var charSprite:FlxSprite;
	private var hudText:FlxText;
	private var stepSize:Float = 5;

	public function new(?data:CharacterEditorData, ?modName:String)
	{
		super();
		modTarget = modName != null ? modName : "";
		if (data != null)
		{
			charData = data;
		}
		else
		{
			charData = {
				charName: "bf-retake",
				imagePath: "",
				scale: 1.0,
				flipX: false,
				globalOffsetX: 0,
				globalOffsetY: 0,
				animations: []
			};
		}
	}

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF1D1D24;

		charSprite = new FlxSprite(FlxG.width * 0.5, FlxG.height * 0.5);
		if (charData.imagePath != "" && sys.FileSystem.exists(charData.imagePath))
		{
			charSprite.loadGraphic(BitmapData.fromFile(charData.imagePath));
		}
		else
		{
			charSprite.makeGraphic(160, 220, 0xFF4A90E2);
		}
		add(charSprite);

		hudText = new FlxText(20, 20, 460, "");
		hudText.size = 16;
		hudText.color = FlxColor.WHITE;
		add(hudText);

		applyVisuals();
	}

	public function moveOffset(dx:Float, dy:Float):Void
	{
		charData.globalOffsetX += dx;
		charData.globalOffsetY += dy;
		applyVisuals();
	}

	public function toggleFlip():Void
	{
		charData.flipX = !charData.flipX;
		applyVisuals();
	}

	public function saveCharacter():Bool
	{
		var path = RetakeEditorData.resolveDataPath("characters", charData.charName + ".json", modTarget);
		return RetakeEditorData.saveJson(path, charData);
	}

	private function applyVisuals():Void
	{
		charSprite.flipX = charData.flipX;
		charSprite.scale.set(charData.scale, charData.scale);
		charSprite.updateHitbox();
		charSprite.setPosition(
			(FlxG.width - charSprite.width) * 0.5 + charData.globalOffsetX,
			(FlxG.height - charSprite.height) * 0.5 + charData.globalOffsetY
		);

		hudText.text = "CHARACTER EDITOR - Retake Engine\n"
			+ "Personaje: " + charData.charName + "\n"
			+ "Offset X: " + charData.globalOffsetX + " | Offset Y: " + charData.globalOffsetY + "\n"
			+ "Scale: " + charData.scale + " | FlipX: " + charData.flipX + "\n"
			+ "[Flechas] Mover Offset | [F] FlipX | [S] Guardar";
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.keys.justPressed.LEFT) moveOffset(-stepSize, 0);
		if (FlxG.keys.justPressed.RIGHT) moveOffset(stepSize, 0);
		if (FlxG.keys.justPressed.UP) moveOffset(0, -stepSize);
		if (FlxG.keys.justPressed.DOWN) moveOffset(0, stepSize);
		if (FlxG.keys.justPressed.F) toggleFlip();
		if (FlxG.keys.justPressed.S) saveCharacter();
	}
}
