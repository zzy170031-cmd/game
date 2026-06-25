namespace FrostlineSimCheck.Simulation;

public sealed class SurvivalScenario
{
    private readonly Random random = new(7);
    private readonly ResourceLedger resources = new();
    private readonly List<BaseRegion> regions = new();
    private readonly CrisisClock crisis = new();
    private readonly HeatCore heatCore = new();
    private readonly List<TransportLine> lines = new();

    public SurvivalScenario()
    {
        resources
            .Add(ResourceType.Fuel, 170)
            .Add(ResourceType.Food, 115)
            .Add(ResourceType.Oxygen, 70)
            .Add(ResourceType.Parts, 12);

        regions.Add(new BaseRegion { Name = "Core Hall", TemperatureC = 14, OxygenPercent = 85, Residents = 8, HasPower = true });
        regions.Add(new BaseRegion { Name = "Workshop", TemperatureC = 9, OxygenPercent = 80, Residents = 4, HasPower = true });
        regions.Add(new BaseRegion { Name = "Depot", TemperatureC = 6, OxygenPercent = 74, Residents = 2, HasPower = false });

        lines.Add(new TransportLine { Name = "Ice Road Alpha", ResourceType = ResourceType.Fuel, DeliveredAmount = 34, TripTicks = 8, FuelCost = 5, BaseRisk = 0.08 });
        lines.Add(new TransportLine { Name = "Depot Run Beta", ResourceType = ResourceType.Food, DeliveredAmount = 22, TripTicks = 10, FuelCost = 4, BaseRisk = 0.12 });
    }

    public ScenarioResult Run()
    {
        var ticks = 0;
        var failure = "";

        while (!crisis.Complete && ticks < 90)
        {
            ticks++;
            heatCore.Tick(resources, regions);

            foreach (var line in lines)
            {
                line.Tick(resources, crisis, random);
            }

            foreach (var region in regions)
            {
                region.TemperatureC -= 0.6 + crisis.ColdPenalty;
                region.OxygenPercent -= region.Residents * 0.05;
            }

            var residents = regions.Sum(r => r.Residents);
            if (!resources.Consume(ResourceType.Food, residents * 0.13))
            {
                failure = "food shortage";
                break;
            }

            if (!resources.Consume(ResourceType.Oxygen, residents * 0.04))
            {
                failure = "oxygen reserve depleted";
                break;
            }

            if (!heatCore.Online)
            {
                failure = "heat core offline";
                break;
            }

            var coldCritical = regions.FirstOrDefault(r => r.IsCritical && r.TemperatureC < -8);
            if (coldCritical is not null)
            {
                failure = $"critical cold in {coldCritical.Name}";
                break;
            }

            var oxygenCritical = regions.FirstOrDefault(r => r.IsCritical && r.OxygenPercent < 45);
            if (oxygenCritical is not null)
            {
                failure = $"oxygen collapse in {oxygenCritical.Name}";
                break;
            }

            crisis.Tick();
        }

        var survived = string.IsNullOrEmpty(failure) && crisis.Complete;
        return new ScenarioResult
        {
            Survived = survived,
            Reason = survived ? "survived blizzard cycle" : failure,
            Ticks = ticks,
            Fuel = resources.Get(ResourceType.Fuel),
            Food = resources.Get(ResourceType.Food),
            OxygenReserve = resources.Get(ResourceType.Oxygen),
            Deliveries = lines.Sum(l => l.Deliveries),
            Disruptions = lines.Sum(l => l.Disruptions)
        };
    }
}
