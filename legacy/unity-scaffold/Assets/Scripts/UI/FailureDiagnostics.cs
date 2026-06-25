using UnityEngine;

namespace Frostline.Core.UI
{
    public sealed class FailureDiagnostics : MonoBehaviour
    {
        [SerializeField] private FailureReason currentReason;
        [SerializeField] private string explanation = "No failure detected.";

        public FailureReason CurrentReason => currentReason;
        public string Explanation => explanation;

        public void SetFailure(FailureReason reason, string detail)
        {
            currentReason = reason;
            explanation = string.IsNullOrWhiteSpace(detail) ? reason.ToString() : detail;
            Debug.LogWarning($"Failure diagnostic: {currentReason} - {explanation}");
        }
    }
}
