package editors;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import backend.RetakeTouchMenu;

class RetakeEditorHubState extends FlxState
{
	private var editorLabels:Array<String> = [
		"CHART EDITOR",
		"WEEK EDITOR",
		"CHARACTER EDITOR",
		"STAGE EDITOR (TIEMPO REAL)",
		"MENU EDITOR (TITLE / MAIN / STORY / FREEPLAY)"
	];

	private var optionBoxes:FlxTypedGroup<FlxSprite>;
	private var optionTexts:Array<FlxText> = [];
	private var curSelected:Int = 0;
	private var returnState:FlxState;

	public function new(?previousState:FlxState)
	{
		super();
		returnState = previousState;
	}

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF12121A;

		var title = new FlxText(24, 20, FlxG.width - 48, "RETAKE ENGINE - SELECTOR DE EDITORES");
		title.setFormat(null, 26, FlxColor.WHITE, LEFT, OUTLINE, 0xFF000000);
		title.borderSize = 2;
		add(title);

		var hint = new FlxText(24, 54, FlxG.width - 48, "Toca una opción para seleccionar y toca de nuevo para abrir.");
		hint.size = 16;
		hint.color = 0xFFB8B8D0;
		add(hint);

		optionBoxes = new FlxTypedGroup<FlxSprite>();
		add(optionBoxes);

		var startY:Float = 105;
		var rowHeight:Float = 76;
		var boxWidth:Float = Math.min(760, FlxG.width - 48);

		for (i in 0...editorLabels.length)
		{
			var yPos:Float = startY + (i * rowHeight);
			var box = new FlxSprite(24, yPos);
			box.makeGraphic(Std.int(boxWidth), 62, 0xFF232334);
			optionBoxes.add(box);

			var txt = new FlxText(40, yPos + 17, boxWidth - 32, editorLabels[i]);
			txt.size = 20;
			txt.color = FlxColor.WHITE;
			add(txt);
			optionTexts.push(txt);
		}

		highlightSelection();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		var tap = RetakeTouchMenu.checkTapSelection(optionBoxes, curSelected);
		if (tap.index != -1)
		{
			curSelected = tap.index;
			highlightSelection();
			if (tap.confirmed)
			{
				openSelectedEditor();
			}
		}

		if (FlxG.keys != null && FlxG.keys.justPressed.ESCAPE && returnState != null)
		{
			FlxG.switchState(returnState);
		}
	}

	private function highlightSelection():Void
	{
		for (i in 0...optionBoxes.members.length)
		{
			var box = optionBoxes.members[i];
			var txt = (i < optionTexts.length) ? optionTexts[i] : null;
			if (box != null)
			{
				box.color = (i == curSelected) ? 0xFFFFD166 : 0xFF232334;
			}
			if (txt != null)
			{
				txt.color = (i == curSelected) ? FlxColor.BLACK : FlxColor.WHITE;
			}
		}
	}

	private function openSelectedEditor():Void
	{
		switch (curSelected)
		{
			case 0:
				FlxG.switchState(new RetakeChartEditor());
			case 1:
				FlxG.switchState(new RetakeWeekEditor());
			case 2:
				FlxG.switchState(new RetakeCharacterEditor());
			case 3:
				FlxG.switchState(new RetakeStageEditor());
			case 4:
				FlxG.switchState(new RetakeMenuEditor("main"));
		}
	}
}
