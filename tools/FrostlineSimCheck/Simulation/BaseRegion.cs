namespace FrostlineSimCheck.Simulation;

public sealed class BaseRegion
{
    public required string Name { get; init; }
    public double TemperatureC { get; set; }
    public double OxygenPercent { get; set; }
    public int Residents { get; set; }
    public bool HasPower { get; set; }
    public bool Reachable { get; set; } = true;

    public bool IsCritical => Residents > 0;
}
