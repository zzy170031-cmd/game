namespace FrostlineSimCheck.Simulation;

public sealed class CrisisClock
{
    private readonly Queue<(BlizzardPhase Phase, int Ticks)> phases = new(new[]
    {
        (BlizzardPhase.Warning, 10),
        (BlizzardPhase.Escalation, 20),
        (BlizzardPhase.Peak, 20),
        (BlizzardPhase.Recovery, 10)
    });

    private int ticksRemaining;

    public CrisisClock()
    {
        Advance();
    }

    public BlizzardPhase Phase { get; private set; }
    public bool Complete => Phase == BlizzardPhase.Complete;
    public double ColdPenalty => Phase switch
    {
        BlizzardPhase.Warning => 0.2,
        BlizzardPhase.Escalation => 0.7,
        BlizzardPhase.Peak => 1.4,
        BlizzardPhase.Recovery => 0.3,
        _ => 0
    };

    public double RouteRiskPenalty => Phase switch
    {
        BlizzardPhase.Escalation => 0.1,
        BlizzardPhase.Peak => 0.3,
        _ => 0
    };

    public void Tick()
    {
        if (Complete)
        {
            return;
        }

        ticksRemaining--;
        if (ticksRemaining <= 0)
        {
            Advance();
        }
    }

    private void Advance()
    {
        if (phases.Count == 0)
        {
            Phase = BlizzardPhase.Complete;
            ticksRemaining = 0;
            return;
        }

        var next = phases.Dequeue();
        Phase = next.Phase;
        ticksRemaining = next.Ticks;
    }
}
