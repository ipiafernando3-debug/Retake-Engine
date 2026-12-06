// Ejemplo dentro de tu bucle donde cargas cada semana en WeekData.hx:
var isBaseWeek:Bool = !isFromModFolder; // true si pertenece al juego base de FNF
if (backend.RetakeModFilter.shouldHideWeek(weekName, isBaseWeek))
{
	continue; // Salta la semana base de FNF para dejar solo las del mod
}
