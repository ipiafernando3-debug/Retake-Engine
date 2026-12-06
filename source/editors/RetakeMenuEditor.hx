package editors;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import backend.RetakeEditorData;

class RetakeMenuEditor extends FlxState
{
	public var menuData:MenuEditorData;
	public var modTarget:String = "";

	private var menuTypes:Array<String> = ["title", "main", "story", "freeplay"];
	private var currentMenuIdx:Int = 1;
	private var selectedElemIdx:Int = 0;
	private var elemSprites:Array<FlxText> = [];
	private var hudText:FlxText;

	public function new(?menuType:String = "main", ?modName:String)
	{
		super();
		modTarget = modName != null ? modName : "";
		var safeType:String = (menuType != null && StringTools.trim(menuType) != "")
			? StringTools.trim(menuType).toLowerCase()
			: "main";
		var idx = menuTypes.indexOf(safeType);
		if (idx != -1) currentMenuIdx = idx;

		loadOrCreateMenuData(menuTypes[currentMenuIdx]);
	}

	private function loadOrCreateMenuData(type:String):Void
	{
		var path = RetakeEditorData.resolveDataPath("menus", type + "_menu.json", modTarget);
		var loaded:Null<MenuEditorData> = cast RetakeEditorData.loadJson(path);
		if (loaded != null && loaded.elements != null)
		{
			menuData = loaded;
		}
		else
		{
			menuData = {
				menuType: type,
				bgImage: "",
				elements: [
					{id: "opt_story", label: "STORY MODE", x: 120, y: 200, scale: 1.0, visible: true},
					{id: "opt_freeplay", label: "FREEPLAY", x: 120, y: 280, scale: 1.0, visible: true},
					{id: "opt_options", label: "OPTIONS", x: 120, y: 360, scale: 1.0, visible: true}
				]
			};
		}
		selectedElemIdx = 0;
	}

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF191622;

		hudText = new FlxText(20, 16, FlxG.width - 40, "");
		hudText.size = 16;
		hudText.color = FlxColor.WHITE;
		add(hudText);

		rebuildElements();
		refreshHud();
	}

	public function switchMenuType(nextStep:Int = 1):Void
	{
		currentMenuIdx = (currentMenuIdx + nextStep + menuTypes.length) % menuTypes.length;
		loadOrCreateMenuData(menuTypes[currentMenuIdx]);
		rebuildElements();
		refreshHud();
	}

	private function rebuildElements():Void
	{
		for (t in elemSprites)
		{
			if (t != null)
			{
				remove(t, true);
				t.destroy();
			}
		}
		elemSprites = [];

		if (menuData == null || menuData.elements == null) return;

		for (i in 0...menuData.elements.length)
		{
			var el = menuData.elements[i];
			var txt = new FlxText(el.x, el.y, 400, el.label);
			var safeScale:Float = (el.scale != 0) ? el.scale : 1.0;
			txt.size = Std.int(28 * safeScale);
			txt.color = (i == selectedElemIdx) ? FlxColor.YELLOW : FlxColor.WHITE;
			txt.visible = el.visible;
			add(txt);
			elemSprites.push(txt);
		}
	}

	public function saveMenu():Bool
	{
		var path = RetakeEditorData.resolveDataPath("menus", menuData.menuType + "_menu.json", modTarget);
		return RetakeEditorData.saveJson(path, menuData);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.mouse != null)
		{
			if (FlxG.mouse.justPressed)
			{
				for (i in 0...elemSprites.length)
				{
					if (elemSprites[i] != null && FlxG.mouse.overlaps(elemSprites[i]))
					{
						selectedElemIdx = i;
						rebuildElements();
						refreshHud();
						break;
					}
				}
			}

			if (FlxG.mouse.pressed && selectedElemIdx >= 0 && selectedElemIdx < menuData.elements.length && selectedElemIdx < elemSprites.length)
			{
				var el = menuData.elements[selectedElemIdx];
				var spr = elemSprites[selectedElemIdx];
				if (spr != null && FlxG.mouse.overlaps(spr))
				{
					el.x = Math.round(FlxG.mouse.x - spr.width * 0.5);
					el.y = Math.round(FlxG.mouse.y - spr.height * 0.5);
					spr.setPosition(el.x, el.y);
					refreshHud();
				}
			}
		}

		if (FlxG.keys != null)
		{
			if (FlxG.keys.justPressed.M) switchMenuType(1);
			if (FlxG.keys.justPressed.S) saveMenu();
		}
	}

	private function refreshHud():Void
	{
		var curElem = (selectedElemIdx >= 0 && selectedElemIdx < menuData.elements.length)
			? menuData.elements[selectedElemIdx].label + " (" + menuData.elements[selectedElemIdx].x + ", " + menuData.elements[selectedElemIdx].y + ")"
			: "Ninguno";

		hudText.text = "MENU EDITOR - Retake Engine | Menú actual: " + menuData.menuType.toUpperCase()
			+ " | Elemento: " + curElem + "\n"
			+ "Toca o arrastra elementos | [M] Cambiar menú (Title / Main / Story / Freeplay) | [S] Guardar";
	}
}