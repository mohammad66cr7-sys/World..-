using UnityEngine;

namespace IronShadow
{
    [RequireComponent(typeof(Collider))]
    public sealed class InteriorPortal : MonoBehaviour
    {
        [SerializeField] private Transform destination;
        [SerializeField] private string prompt = "ENTER";
        private bool playerNearby;

        public void Configure(Transform target, string label)
        {
            destination = target;
            prompt = label;
            var trigger = GetComponent<Collider>();
            if (trigger != null) trigger.isTrigger = true;
        }

        private void OnTriggerEnter(Collider other)
        {
            if (other.GetComponent<CharacterController>() != null) playerNearby = true;
        }

        private void OnTriggerExit(Collider other)
        {
            if (other.GetComponent<CharacterController>() != null) playerNearby = false;
        }

        private void OnGUI()
        {
            if (!playerNearby || destination == null) return;
            Rect button = new Rect(Screen.width * 0.5f - 85f, Screen.height - 110f, 170f, 48f);
            if (GUI.Button(button, prompt)) TeleportPlayer();
        }

        private void TeleportPlayer()
        {
            AudioDirector.PlayUi();
            var player = FindFirstObjectByType<ThirdPersonMover>();
            if (player == null) return;
            var controller = player.GetComponent<CharacterController>();
            if (controller != null) controller.enabled = false;
            player.transform.SetPositionAndRotation(destination.position, destination.rotation);
            if (controller != null) controller.enabled = true;
            playerNearby = false;
        }
    }
}