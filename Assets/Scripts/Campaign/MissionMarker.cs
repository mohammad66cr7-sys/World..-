using UnityEngine;

namespace IronShadow
{
    [RequireComponent(typeof(Collider))]
    public sealed class MissionMarker : MonoBehaviour
    {
        [SerializeField] private bool destination;
        private bool activated;

        public void Configure(bool isDestination) => destination = isDestination;

        private void Reset()
        {
            var trigger = GetComponent<Collider>();
            trigger.isTrigger = true;
        }

        private void OnTriggerEnter(Collider other)
        {
            if (activated || !other.GetComponent<CharacterController>()) return;
            var runtime = FindFirstObjectByType<MissionRuntime>();
            if (runtime == null) return;

            activated = true;
            if (destination) runtime.CompleteAtDestination();
            else runtime.RegisterObjectiveInteraction();
        }
    }
}