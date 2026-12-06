package backend;

class RetakeHeatBox
{
	public static var enabled:Bool = true;
	public static var heat:Float = 0.0;
	public static var maxHeat:Float = 100.0;
	public static var coolRate:Float = 12.0; // Cuánto baja por segundo cuando no hay acción
	public static var pulseThreshold:Float = 75.0; // Nivel a partir del cual se considera "sobrecalentado / intenso"

	public static function addHeat(amount:Float):Void
	{
		if (!enabled) return;
		heat = Math.min(maxHeat, Math.max(0.0, heat + amount));
	}

	public static function coolDown(amount:Float):Void
	{
		heat = Math.max(0.0, heat - amount);
	}

	public static function reset():Void
	{
		heat = 0.0;
	}

	public static function isOverheated():Bool
	{
		return enabled && heat >= pulseThreshold;
	}

	public static function update(elapsed:Float):Void
	{
		if (!enabled) return;
		if (heat > 0.0)
		{
			heat = Math.max(0.0, heat - (coolRate * elapsed));
		}
	}
}
