package editors;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import openfl.display.BitmapData;
import backend.RetakeEditorData;
#if sys
import sys.FileSystem;
#end

class RetakeStageEditor extends FlxState
{
	public var stageData:StageEditorData;
	public var modTarget:String = "";

	private var pieceSprites:Array<FlxSprite> = [];
	private var stageGroup:FlxTypedGroup<FlxSprite>;
	private var selectedIndex:Int = 0;
	private var draggingPiece:Bool = false;
	private var dragOffsetX:Float = 0;
	private var dragOffsetY:Float = 0;
	private var hudText:FlxText;

	public function new(?data:StageEditorData, ?modName:String)
	{
		super();
		modTarget = modName != null ? modName : "";
		if (data != null)
		{
			stageData = data;
		}
		else
		{
			stageData = {
				stageName: "stage-retake",
				defaultZoom: 0.9,
				pieces: [
					{
						name: "fondo-principal",
						imagePath: "",
						x: 0,
						y: 0,
						scale: 1.0,
						scrollFactorX: 0.9,
						scrollFactorY: 0.9,
						isBackground: true
					}
				]
			};
		}
	}

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF101016;

		stageGroup = new FlxTypedGroup<FlxSprite>();
		add(stageGroup);

		rebuildStagePieces();

		hudText = new FlxText(20, 20, 520, "");
		hudText.size = 16;
		hudText.color = FlxColor.WHITE;
		hudText.scrollFactor.set(0, 0);
		add(hudText);

		refreshHud();
	}

	public function addPiece(name:String, imagePath:String, x:Float = 100, y:Float = 100, isBackground:Bool = false):Void
	{
		stageData.pieces.push({
			name: name,
			imagePath: imagePath,
			x: x,
			y: y,
			scale: 1.0,
			scrollFactorX: isBackground ? 0.9 : 1.0,
			scrollFactorY: isBackground ? 0.9 : 1.0,
			isBackground: isBackground
		});
		selectedIndex = stageData.pieces.length - 1;
		rebuildStagePieces();
		refreshHud();
	}

	public function rebuildStagePieces():Void
	{
		stageGroup.clear();
		pieceSprites = [];

		for (i in 0...stageData.pieces.length)
		{
			var p = stageData.pieces[i];
			var spr = new FlxSprite(p.x, p.y);
			var loadedCustom:Bool = false;

			#if sys
			if (p.imagePath != null && p.imagePath != "" && FileSystem.exists(p.imagePath))
			{
				try
				{
					var bmp:BitmapData = BitmapData.fromFile(p.imagePath);
					if (bmp != null)
					{
						spr.loadGraphic(bmp);
						loadedCustom = true;
					}
				}
				catch (_:Dynamic) {}
			}
			#end

			if (!loadedCustom)
			{
				var w = p.isBackground ? 1280 : 180;
				var h = p.isBackground ? 720 : 140;
				var col = p.isBackground ? 0xFF232738 : (i == selectedIndex ? 0xFFFFD166 : 0xFF4ECDC4);
				spr.makeGraphic(w, h, col);
			}

			var safeScale:Float = (p.scale != 0) ? p.scale : 1.0;
			spr.scale.set(safeScale, safeScale);
			spr.scrollFactor.set(p.scrollFactorX, p.scrollFactorY);
			stageGroup.add(spr);
			pieceSprites.push(spr);
		}
	}

	public function saveStage():Bool
	{
		var path = RetakeEditorData.resolveDataPath("stages", stageData.stageName + ".json", modTarget);
		return RetakeEditorData.saveJson(path, stageData);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.mouse != null)
		{
			if (FlxG.mouse.justPressed)
			{
				var idx = pieceSprites.length - 1;
				while (idx >= 0)
				{
					var spr = pieceSprites[idx];
					if (spr != null && FlxG.mouse.overlaps(spr))
					{
						selectedIndex = idx;
						draggingPiece = true;
						dragOffsetX = FlxG.mouse.x - spr.x;
						dragOffsetY = FlxG.mouse.y - spr.y;
						refreshHud();
						break;
					}
					idx--;
				}
			}

			if (draggingPiece && FlxG.mouse.pressed && selectedIndex >= 0 && selectedIndex < stageData.pieces.length)
			{
				var p = stageData.pieces[selectedIndex];
				var spr = pieceSprites[selectedIndex];
				p.x = Math.round(FlxG.mouse.x - dragOffsetX);
				p.y = Math.round(FlxG.mouse.y - dragOffsetY);
				if (spr != null) spr.setPosition(p.x, p.y);
				refreshHud();
			}

			if (FlxG.mouse.justReleased)
			{
				draggingPiece = false;
			}
		}

		if (FlxG.keys != null)
		{
			if (FlxG.keys.justPressed.TAB && stageData.pieces.length > 0)
			{
				selectedIndex = (selectedIndex + 1) % stageData.pieces.length;
				refreshHud();
			}

			if (FlxG.keys.justPressed.S)
			{
				saveStage();
				refreshHud();
			}
		}
	}

	private function refreshHud():Void
	{
		var activeName = (selectedIndex >= 0 && selectedIndex < stageData.pieces.length)
			? stageData.pieces[selectedIndex].name + " (" + stageData.pieces[selectedIndex].x + ", " + stageData.pieces[selectedIndex].y + ")"
			: "Ninguna";

		hudText.text = "STAGE EDITOR (TIEMPO REAL) - Retake Engine\n"
			+ "Stage: " + stageData.stageName + " | Piezas: " + stageData.pieces.length + "\n"
			+ "Pieza activa: " + activeName + "\n"
			+ "Arrastra cualquier pieza en vivo | [TAB] Cambiar pieza | [S] Guardar";
	}
}
