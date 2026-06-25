using Frostline.Core.ResourceFlow;

namespace Frostline.Core.ExternalMap
{
    [System.Serializable]
    public sealed class ExternalNodeState
    {
        public string Id;
        public string DisplayName;
        public ResourceType ResourceType;
        public float Distance;
        public float WeatherRisk;
        public bool Discovered;
        public bool Controlled;
        public bool Depleted;
    }
}
