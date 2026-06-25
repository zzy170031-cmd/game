using UnityEngine;

namespace Frostline.Core.SimulationCore
{
    public sealed class SimulationController : MonoBehaviour
    {
        [SerializeField] private float secondsPerTick = 1f;
        [SerializeField] private int speedMultiplier = 1;

        private float accumulator;
        private int tickIndex;
        private bool paused;

        public bool Paused => paused;
        public int TickIndex => tickIndex;

        private void Update()
        {
            if (paused)
            {
                return;
            }

            accumulator += Time.deltaTime * Mathf.Max(1, speedMultiplier);
            while (accumulator >= secondsPerTick)
            {
                accumulator -= secondsPerTick;
                Step(secondsPerTick);
            }
        }

        public void SetPaused(bool value)
        {
            paused = value;
        }

        public void SetSpeed(int multiplier)
        {
            speedMultiplier = Mathf.Clamp(multiplier, 1, 4);
        }

        public void Step(float deltaSeconds)
        {
            tickIndex++;
            var tick = new SimulationTick(tickIndex, deltaSeconds);
            SimulationEvents.RaiseTick(tick);
        }
    }
}
