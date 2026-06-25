using System;

namespace Frostline.Core.SimulationCore
{
    public static class SimulationEvents
    {
        public static event Action<SimulationTick> Tick;

        public static void RaiseTick(SimulationTick tick)
        {
            Tick?.Invoke(tick);
        }
    }
}
