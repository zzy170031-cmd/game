namespace Frostline.Core.Workers
{
    [System.Serializable]
    public sealed class WorkerState
    {
        public string Id;
        public WorkerRole Role;
        public string RegionId;
        public string CurrentTask;
        public float Health = 100f;
        public float ColdExposure;
        public float OxygenExposure;
    }
}
