using Frostline.Core.ResourceFlow;
using Frostline.Core.SimulationCore;
using UnityEngine;

namespace Frostline.Core.HeatCore
{
    public sealed class HeatCoreController : MonoBehaviour
    {
        [SerializeField] private ResourceStockpile stockpile;
        [SerializeField] private float fuelPerTick = 1f;
        [SerializeField] private float heatOutput = 5f;

        public bool Online { get; private set; } = true;
        public float HeatOutput => Online ? heatOutput : 0f;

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
            if (stockpile == null)
            {
                Online = false;
                return;
            }

            Online = stockpile.TryConsume(ResourceType.Fuel, fuelPerTick * tick.DeltaSeconds);
        }
    }
}
