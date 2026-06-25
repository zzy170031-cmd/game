namespace Frostline.Core.SimulationCore
{
    public readonly struct SimulationTick
    {
        public SimulationTick(int index, float deltaSeconds)
        {
            Index = index;
            DeltaSeconds = deltaSeconds;
        }

        public int Index { get; }
        public float DeltaSeconds { get; }
    }
}
