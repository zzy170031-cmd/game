using System.Collections.Generic;
using Frostline.Core.SimulationCore;
using UnityEngine;

namespace Frostline.Core.BaseRegions
{
    public sealed class RegionSimulation : MonoBehaviour
    {
        [SerializeField] private List<RegionState> regions = new();
        [SerializeField] private float passiveHeatLossPerTick = 0.15f;
        [SerializeField] private float oxygenLossPerResidentPerTick = 0.05f;

        public IReadOnlyList<RegionState> Regions => regions;

        private void OnEnable()
        {
            SimulationEvents.Tick += OnTick;
        }

        private void OnDisable()
        {
            SimulationEvents.Tick -= OnTick;
        }

        private void OnTick(SimulationTick tick)
        {
            foreach (var region in regions)
            {
                region.TemperatureCelsius -= passiveHeatLossPerTick * tick.DeltaSeconds;
                region.OxygenPercent -= oxygenLossPerResidentPerTick * region.Residents * tick.DeltaSeconds;
                region.OxygenPercent = Mathf.Clamp(region.OxygenPercent, 0f, 100f);
            }
        }
    }
}
