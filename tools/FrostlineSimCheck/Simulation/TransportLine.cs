namespace FrostlineSimCheck.Simulation;

public sealed class TransportLine
{
    public required string Name { get; init; }
    public ResourceType ResourceType { get; init; }
    public double DeliveredAmount { get; init; }
    public int TripTicks { get; init; }
    public double FuelCost { get; init; }
    public double BaseRisk { get; init; }

    private int eta;

    public int Deliveries { get; private set; }
    public int Disruptions { get; private set; }

    public void Tick(ResourceLedger resources, CrisisClock crisis, Random random)
    {
        if (eta > 0)
        {
            eta--;
            if (eta == 0)
            {
                var risk = Math.Clamp(BaseRisk + crisis.RouteRiskPenalty, 0, 0.95);
                if (random.NextDouble() < risk)
                {
                    Disruptions++;
                }
                else
                {
                    resources.Add(ResourceType, DeliveredAmount);
                    Deliveries++;
                }
            }
            return;
        }

        if (resources.Consume(ResourceType.Fuel, FuelCost))
        {
            eta = TripTicks;
        }
    }
}
