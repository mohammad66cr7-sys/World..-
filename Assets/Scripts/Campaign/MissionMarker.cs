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
        private Vector3 baseScale;
        private Renderer markerRenderer;
        private float pulseOffset;

        public void Configure(bool isDestination, int missionIndex = -1)
        {
            destination = isDestination;
            activeMissionIndex = missionIndex;
        }

        private void Awake()
        {
            baseScale = transform.localScale;
            markerRenderer = GetComponent<Renderer>();
            pulseOffset = Random.Range(0f, 6.28f);
        }

        private void Update()
        {
            float pulse = 1f + Mathf.Sin(Time.time * 2.2f + pulseOffset) * 0.075f;
            transform.localScale = new Vector3(baseScale.x * pulse, baseScale.y, baseScale.z * pulse);
            if (markerRenderer != null)
            {
                Color c = markerRenderer.material.color;
                float glow = 0.82f + Mathf.Sin(Time.time * 2.2f + pulseOffset) * 0.18f;
                markerRenderer.material.color = c * glow;
            }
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