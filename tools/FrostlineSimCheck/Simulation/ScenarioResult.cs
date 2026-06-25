namespace FrostlineSimCheck.Simulation;

public sealed class ScenarioResult
{
    public required bool Survived { get; init; }
    public required string Reason { get; init; }
    public required int Ticks { get; init; }
    public required double Fuel { get; init; }
    public required double Food { get; init; }
    public required double OxygenReserve { get; init; }
    public required int Deliveries { get; init; }
    public required int Disruptions { get; init; }
}
