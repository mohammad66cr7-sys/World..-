using UnityEngine;

namespace IronShadow
{
    [RequireComponent(typeof(Collider))]
    public sealed class MissionMarker : MonoBehaviour
    {
        [SerializeField] private bool destination;
        [SerializeField] private int activeMissionIndex = -1;
        private bool activated;
        private int lastMission = -1;

        public void Configure(bool isDestination, int missionIndex = -1)
        {
            destination = isDestination;
            activeMissionIndex = missionIndex;
        }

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
            if (!destination && activeMissionIndex >= 0 && runtime.SelectedMission != activeMissionIndex) return;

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