namespace FrostlineSimCheck.Simulation;

public sealed class HeatCore
{
    public double FuelPerTick { get; init; } = 2.0;
    public double HeatPerTick { get; init; } = 1.6;
    public bool Online { get; private set; } = true;

    public void Tick(ResourceLedger resources, IReadOnlyList<BaseRegion> regions)
    {
        Online = resources.Consume(ResourceType.Fuel, FuelPerTick);
        if (!Online)
        {
            return;
        }

        foreach (var region in regions.Where(r => r.Reachable))
        {
            region.TemperatureC += HeatPerTick;
        }
    }
}
