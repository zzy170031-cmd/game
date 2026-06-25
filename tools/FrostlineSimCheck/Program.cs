using FrostlineSimCheck.Simulation;

var result = new SurvivalScenario().Run();

Console.WriteLine("Frostline simulation check");
Console.WriteLine($"Survived: {result.Survived}");
Console.WriteLine($"Reason: {result.Reason}");
Console.WriteLine($"Ticks: {result.Ticks}");
Console.WriteLine($"Fuel: {result.Fuel:0.0}");
Console.WriteLine($"Food: {result.Food:0.0}");
Console.WriteLine($"Oxygen reserve: {result.OxygenReserve:0.0}");
Console.WriteLine($"Deliveries: {result.Deliveries}");
Console.WriteLine($"Disruptions: {result.Disruptions}");

if (!result.Survived)
{
    Console.Error.WriteLine("Scenario failed before completing the blizzard cycle.");
    return 1;
}

if (result.Deliveries < 2)
{
    Console.Error.WriteLine("Scenario did not exercise transport-line supply enough.");
    return 2;
}

return 0;
