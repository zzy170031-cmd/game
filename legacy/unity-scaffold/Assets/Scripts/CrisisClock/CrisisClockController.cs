using Frostline.Core.SimulationCore;
using UnityEngine;

namespace Frostline.Core.CrisisClock
{
    public sealed class CrisisClockController : MonoBehaviour
    {
        [SerializeField] private BlizzardPhase phase = BlizzardPhase.Calm;
        [SerializeField] private float phaseTimeRemaining = 300f;

        public BlizzardPhase Phase => phase;
        public float PhaseTimeRemaining => phaseTimeRemaining;
        public float TemperaturePenalty => phase == BlizzardPhase.Peak ? 8f : phase == BlizzardPhase.Escalation ? 4f : 0f;
        public float RouteRiskPenalty => phase == BlizzardPhase.Peak ? 0.35f : phase == BlizzardPhase.Escalation ? 0.15f : 0f;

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
            phaseTimeRemaining -= tick.DeltaSeconds;
            if (phaseTimeRemaining > 0f)
            {
                return;
            }

            AdvancePhase();
        }

        private void AdvancePhase()
        {
            phase = phase switch
            {
                BlizzardPhase.Calm => BlizzardPhase.Warning,
                BlizzardPhase.Warning => BlizzardPhase.Escalation,
                BlizzardPhase.Escalation => BlizzardPhase.Peak,
                BlizzardPhase.Peak => BlizzardPhase.Recovery,
                BlizzardPhase.Recovery => BlizzardPhase.Complete,
                _ => BlizzardPhase.Complete
            };

            phaseTimeRemaining = phase == BlizzardPhase.Peak ? 180f : 300f;
        }
    }
}
