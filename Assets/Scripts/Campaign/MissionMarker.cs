using UnityEngine;

namespace IronShadow
{
    [RequireComponent(typeof(Collider))]
    public sealed class MissionMarker : MonoBehaviour
    {
        [SerializeField] private bool destination;
        private bool activated;
        private int lastMission = -1;

        public void Configure(bool isDestination) => destination = isDestination;

        private void OnTriggerEnter(Collider other)
        {
            if (!other.GetComponent<CharacterController>()) return;
            var runtime = FindFirstObjectByType<MissionRuntime>();
            if (runtime == null) return;

            if (lastMission != runtime.SelectedMission)
            {
                lastMission = runtime.SelectedMission;
                activated = false;
            }
            if (activated) return;

            if (destination)
            {
                if (!runtime.CanCompleteAtDestination()) return;
                runtime.CompleteAtDestination();
                activated = true;
            }
            else
            {
                runtime.RegisterObjectiveInteraction();
                activated = true;
            }
        }
    }
}