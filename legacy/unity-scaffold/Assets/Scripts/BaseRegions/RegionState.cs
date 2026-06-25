namespace Frostline.Core.BaseRegions
{
    [System.Serializable]
    public sealed class RegionState
    {
        public string Id;
        public string DisplayName;
        public float TemperatureCelsius;
        public float OxygenPercent;
        public bool HasPowerCoverage;
        public bool HasInventoryAccess;
        public bool Reachable;
        public int Residents;
    }
}
