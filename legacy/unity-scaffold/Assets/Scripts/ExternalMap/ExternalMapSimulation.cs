using System.Collections.Generic;
using Frostline.Core.SimulationCore;
using UnityEngine;

namespace Frostline.Core.ExternalMap
{
    public sealed class ExternalMapSimulation : MonoBehaviour
    {
        [SerializeField] private List<ExternalNodeState> nodes = new();
        [SerializeField] private List<TransportLineState> lines = new();

        public IReadOnlyList<ExternalNodeState> Nodes => nodes;
        public IReadOnlyList<TransportLineState> Lines => lines;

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
            foreach (var line in lines)
            {
                if (!line.Active || line.Disrupted)
                {
                    continue;
                }

                line.EtaSeconds = Mathf.Max(0f, line.EtaSeconds - tick.DeltaSeconds);
            }
        }
    }
}
