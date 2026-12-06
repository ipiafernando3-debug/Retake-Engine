package backend;

import flixel.FlxG;
import flixel.FlxCamera;
import openfl.filters.ShaderFilter;
import openfl.display.Shader;

enum PerformanceTier
{
	LOW;
	MEDIUM;
	HIGH;
}

class RetakeReshader extends Shader
{
	@:glFragmentSource('
		#pragma header

		uniform float uContrast;
		uniform float uBrightness;
		uniform float uSaturation;
		uniform float uTintR;
		uniform float uTintG;
		uniform float uTintB;

		void main()
		{
			vec4 col = flixel_texture2D(bitmap, openfl_TextureCoordv);

			// Brillo y contraste ligeros (muy barato en GPU)
			col.rgb = ((col.rgb - 0.5) * uContrast) + 0.5 + uBrightness;

			// Saturación rápida
			float lum = dot(col.rgb, vec3(0.299, 0.587, 0.114));
			col.rgb = mix(vec3(lum), col.rgb, uSaturation);

			// Tinte / reshader sutil
			col.rgb *= vec3(uTintR, uTintG, uTintB);

			gl_FragColor = vec4(clamp(col.rgb, 0.0, 1.0), col.a);
		}
	')
	public function new()
	{
		super();
		this.data.uContrast.value = [1.05];
		this.data.uBrightness.value = [0.0];
		this.data.uSaturation.value = [1.1];
		this.data.uTintR.value = [1.0];
		this.data.uTintG.value = [1.0];
		this.data.uTintB.value = [1.0];
	}
}

class RetakeShaderManager
{
	public static var performanceTier:PerformanceTier = MEDIUM;
	public static var shadersEnabled:Bool = true;
	public static var reshaderEnabled:Bool = false;

	private static var reshaderInstance:RetakeReshader = null;
	private static var reshaderFilter:ShaderFilter = null;
	private static var appliedCameras:Array<FlxCamera> = [];

	public static function setPerformancePreset(tierName:String):Void
	{
		switch (tierName.toLowerCase())
		{
			case "low" | "baja" | "gama baja":
				performanceTier = LOW;
				shadersEnabled = false;
				reshaderEnabled = false;
			case "high" | "alta" | "gama alta":
				performanceTier = HIGH;
				shadersEnabled = true;
			default:
				performanceTier = MEDIUM;
				shadersEnabled = true;
		}
		refreshAllCameras();
	}

	public static function setReshader(enabled:Bool, ?contrast:Float = 1.08, ?brightness:Float = 0.01, ?saturation:Float = 1.15):Void
	{
		reshaderEnabled = enabled;

		// En gama baja solo permitimos reshader si el usuario lo fuerza explícitamente,
		// de lo contrario se mantiene apagado para cuidar los FPS.
		if (performanceTier == LOW && !enabled)
		{
			refreshAllCameras();
			return;
		}

		if (reshaderInstance == null)
		{
			reshaderInstance = new RetakeReshader();
			reshaderFilter = new ShaderFilter(reshaderInstance);
		}

		reshaderInstance.data.uContrast.value = [contrast];
		reshaderInstance.data.uBrightness.value = [brightness];
		reshaderInstance.data.uSaturation.value = [saturation];

		refreshAllCameras();
	}

	public static function setReshaderTint(r:Float, g:Float, b:Float):Void
	{
		if (reshaderInstance == null)
		{
			reshaderInstance = new RetakeReshader();
			reshaderFilter = new ShaderFilter(reshaderInstance);
		}
		reshaderInstance.data.uTintR.value = [r];
		reshaderInstance.data.uTintG.value = [g];
		reshaderInstance.data.uTintB.value = [b];
	}

	public static function attachCamera(cam:FlxCamera):Void
	{
		if (cam == null) return;
		if (appliedCameras.indexOf(cam) == -1)
		{
			appliedCameras.push(cam);
		}
		applyToCamera(cam);
	}

	public static function clearCameras():Void
	{
		appliedCameras = [];
	}

	public static function refreshAllCameras():Void
	{
		if (FlxG.cameras != null && FlxG.cameras.list != null)
		{
			for (cam in FlxG.cameras.list)
			{
				if (cam != null && appliedCameras.indexOf(cam) == -1)
				{
					appliedCameras.push(cam);
				}
				applyToCamera(cam);
			}
		}
	}

	private static function applyToCamera(cam:FlxCamera):Void
	{
		if (cam == null) return;

		var filters = cam.filters != null ? cam.filters.copy() : [];

		// Quitar instancia previa del reshader para no duplicarla
		if (reshaderFilter != null)
		{
			filters.remove(reshaderFilter);
		}

		// Solo aplicar reshader si está activo y no estamos en modo sin shaders forzado
		if (reshaderEnabled && reshaderFilter != null)
		{
			// En gama baja reducimos calidad visual de cámara si es necesario
			if (performanceTier == LOW)
			{
				cam.antialiasing = false;
			}
			filters.push(reshaderFilter);
		}

		cam.filters = filters;
	}
}
