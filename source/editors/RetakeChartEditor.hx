package editors;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import backend.RetakeEditorData;
import backend.RetakeTouchMenu;

class RetakeChartEditor extends FlxState
{
	public var chart:ChartData;
	public var currentTimeMs:Float = 0;
	public var selectedLane:Int = 0;
	public var modTarget:String = "";

	private var gridGroup:FlxTypedGroup<FlxSprite>;
	private var noteSprites:FlxTypedGroup<FlxSprite>;
	private var infoText:FlxText;

	private var gridOriginX:Float = 440;
	private var laneWidth:Float = 100;
	private var pixelsPerSec:Float = 220;

	public function new(?initialChart:ChartData, ?modName:String)
	{
		super();
		modTarget = modName != null ? modName : "";
		if (initialChart != null)
		{
			chart = initialChart;
		}
		else
		{
			chart = {
				song: "test-song",
				bpm: 120,
				speed: 2.0,
				notes: []
			};
		}
	}

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF14141A;

		gridGroup = new FlxTypedGroup<FlxSprite>();
		add(gridGroup);

		noteSprites = new FlxTypedGroup<FlxSprite>();
		add(noteSprites);

		buildGrid();

		infoText = new FlxText(20, 20, 400, "");
		infoText.size = 16;
		infoText.color = FlxColor.WHITE;
		add(infoText);

		rebuildNoteVisuals();
		refreshHud();
	}

	private function buildGrid():Void
	{
		gridGroup.clear();
		for (i in 0...4)
		{
			var col = new FlxSprite(gridOriginX + (i * laneWidth), 0);
			col.makeGraphic(Std.int(laneWidth - 4), FlxG.height, (i % 2 == 0) ? 0xFF22222E : 0xFF1B1B26);
			gridGroup.add(col);
		}
	}

	public function addOrToggleNote(timeMs:Float, lane:Int, sustainMs:Float = 0):Void
	{
		if (lane < 0 || lane > 3 || chart == null || chart.notes == null) return;

		for (n in chart.notes)
		{
			if (n.lane == lane && Math.abs(n.time - timeMs) < 45)
			{
				chart.notes.remove(n);
				rebuildNoteVisuals();
				refreshHud();
				return;
			}
		}

		chart.notes.push({
			time: Math.max(0, timeMs),
			lane: lane,
			sustain: sustainMs
		});
		rebuildNoteVisuals();
		refreshHud();
	}

	public function rebuildNoteVisuals():Void
	{
		noteSprites.clear();
		if (chart == null || chart.notes == null) return;

		var laneColors:Array<FlxColor> = [0xFFC24B99, 0xFF00FFFF, 0xFF12FA05, 0xFFF9393F];

		for (n in chart.notes)
		{
			var safeLane:Int = n.lane;
			if (safeLane < 0) safeLane = 0;
			if (safeLane > 3) safeLane = 3;

			var yPos:Float = 120 + ((n.time - currentTimeMs) / 1000.0) * pixelsPerSec;
			var sprite = new FlxSprite(gridOriginX + (safeLane * laneWidth) + 8, yPos);
			sprite.makeGraphic(Std.int(laneWidth - 20), 28, laneColors[safeLane]);
			noteSprites.add(sprite);
		}
	}

	public function saveChart():Bool
	{
		var path = RetakeEditorData.resolveDataPath("charts", chart.song + ".json", modTarget);
		return RetakeEditorData.saveJson(path, chart);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		var scroll = RetakeTouchMenu.getScrollDelta();
		if (scroll != 0)
		{
			currentTimeMs = Math.max(0, currentTimeMs - scroll * 12);
			rebuildNoteVisuals();
			refreshHud();
		}

		if (FlxG.mouse != null && FlxG.mouse.justPressed)
		{
			var mx = FlxG.mouse.x;
			var my = FlxG.mouse.y;
			if (mx >= gridOriginX && mx < gridOriginX + (laneWidth * 4))
			{
				var clickedLane = Math.floor((mx - gridOriginX) / laneWidth);
				var clickedTime = currentTimeMs + ((my - 120) / pixelsPerSec) * 1000.0;
				addOrToggleNote(clickedTime, clickedLane);
			}
		}

		if (FlxG.keys != null && FlxG.keys.justPressed.S)
		{
			saveChart();
			refreshHud();
		}
	}

	private function refreshHud():Void
	{
		infoText.text = "CHART EDITOR - Retake Engine\n"
			+ "Canción: " + chart.song + "\n"
			+ "BPM: " + chart.bpm + " | Vel: " + chart.speed + "\n"
			+ "Tiempo: " + Std.int(currentTimeMs) + " ms\n"
			+ "Notas: " + chart.notes.length + "\n"
			+ "Toca en la rejilla para poner/quitar notas.\n"
			+ "Desliza vertical para mover tiempo | [S] Guardar";
	}
}
