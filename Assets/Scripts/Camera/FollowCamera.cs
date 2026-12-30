using UnityEngine;

namespace IronShadow
{
    public sealed class FollowCamera : MonoBehaviour
    {
        [SerializeField] private Transform target;
        [SerializeField] private MobileInput mobileInput;
        [SerializeField] private Vector3 offset = new Vector3(0f, 3.6f, -5.5f);
        [SerializeField] private float smooth = 8f;
        [SerializeField] private float lookSensitivity = 0.12f;
        [SerializeField] private float minPitch = -12f;
        [SerializeField] private float maxPitch = 55f;
        private float yaw;
        private float pitch = 18f;

        public void SetTarget(Transform value) => target = value;

        private void Awake()
        {
            if (mobileInput == null) mobileInput = FindFirstObjectByType<MobileInput>();
            if (target != null) yaw = target.eulerAngles.y;
        }

        private void LateUpdate()
        {
            if (target == null) return;
            if (mobileInput != null)
            {
                Vector2 look = mobileInput.LookDelta;
                yaw += look.x * lookSensitivity;
                pitch = Mathf.Clamp(pitch - look.y * lookSensitivity, minPitch, maxPitch);
            }
            Quaternion orbit = Quaternion.Euler(pitch, yaw, 0f);
            Vector3 desired = target.position + orbit * offset;
            transform.position = Vector3.Lerp(transform.position, desired, smooth * Time.deltaTime);
            transform.rotation = Quaternion.LookRotation(target.position + Vector3.up * 1.25f - transform.position);
        }
    }
}