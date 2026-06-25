namespace Frostline.Core.ExternalMap
{
    [System.Serializable]
    public sealed class TransportLineState
    {
        public string Id;
        public string NodeId;
        public int AssignedWorkers;
        public float FuelCost;
        public float Capacity;
        public float EtaSeconds;
        public bool Active;
        public bool Disrupted;
    }
}
