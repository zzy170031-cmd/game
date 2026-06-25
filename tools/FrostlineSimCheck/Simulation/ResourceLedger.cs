namespace FrostlineSimCheck.Simulation;

public sealed class ResourceLedger
{
    private readonly Dictionary<ResourceType, double> amounts = new();

    public ResourceLedger Add(ResourceType type, double amount)
    {
        amounts[type] = Math.Max(0, Get(type) + amount);
        return this;
    }

    public double Get(ResourceType type) => amounts.TryGetValue(type, out var value) ? value : 0;

    public bool Consume(ResourceType type, double amount)
    {
        if (Get(type) < amount)
        {
            return false;
        }

        amounts[type] -= amount;
        return true;
    }
}
