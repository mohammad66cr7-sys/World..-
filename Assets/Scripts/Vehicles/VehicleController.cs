using UnityEngine;
using UnityEngine.InputSystem;

namespace IronShadow
{
    [RequireComponent(typeof(Rigidbody))]
    public sealed class VehicleController : MonoBehaviour
    {
        [SerializeField] private float acceleration = 11f;
        [SerializeField] private float reverseSpeed = 4f;
        [SerializeField] private float steeringSpeed = 85f;
        [SerializeField] private float maxSpeed = 13f;
        private Rigidbody body;
        private Transform driver;
        private ThirdPersonMover mover;
        private FollowCamera followCamera;
        private MobileInput mobileInput;
        private bool driving;
        private float throttle;
        private float steering;

        public void Configure(Transform player, FollowCamera cameraRig, MobileInput input)
        {
            driver = player;
            mover = player != null ? player.GetComponent<ThirdPersonMover>() : null;
            followCamera = cameraRig;
            mobileInput = input;
        }

        private void Awake()
        {
            body = GetComponent<Rigidbody>();
            body.mass = 1100f;
            body.drag = 1.2f;
            body.angularDrag = 3f;
            body.constraints = RigidbodyConstraints.FreezeRotationX | RigidbodyConstraints.FreezeRotationZ;
            body.interpolation = RigidbodyInterpolation.Interpolate;
        }

        private void Update()
        {
            if (driver == null) return;
            if (Keyboard.current != null)
            {
                if (Keyboard.current.eKey.wasPressedThisFrame && NearVehicle()) ToggleDriving();
                if (driving)
                {
                    throttle = (Keyboard.current.wKey.isPressed ? 1f : 0f) - (Keyboard.current.sKey.isPressed ? 1f : 0f);
                    steering = (Keyboard.current.dKey.isPressed ? 1f : 0f) - (Keyboard.current.aKey.isPressed ? 1f : 0f);
                }
            }
            if (driving && mobileInput != null)
            {
                Vector2 move = mobileInput.Move;
                throttle = Mathf.Abs(move.y) > 0.08f ? move.y : throttle;
                steering = Mathf.Abs(move.x) > 0.08f ? move.x : steering;
            }
            if (!driving) { throttle = 0f; steering = 0f; }
        }

        private void FixedUpdate()
        {
            if (!driving) return;
            float speed = Vector3.Dot(body.velocity, transform.forward);
            float force = throttle >= 0f ? acceleration : acceleration * 0.65f;
            if (Mathf.Abs(speed) < maxSpeed || Mathf.Sign(throttle) != Mathf.Sign(speed))
                body.AddForce(transform.forward * throttle * force, ForceMode.Acceleration);
            float steerFactor = Mathf.Clamp01(Mathf.Abs(speed) / 2f);
            if (steerFactor > 0.01f)
            {
                float direction = speed >= 0f ? 1f : -1f;
                Quaternion turn = Quaternion.Euler(0f, steering * steeringSpeed * steerFactor * direction * Time.fixedDeltaTime, 0f);
                body.MoveRotation(body.rotation * turn);
            }
            Vector3 planar = new Vector3(body.velocity.x, 0f, body.velocity.z);
            if (planar.magnitude > maxSpeed) body.velocity = new Vector3(planar.normalized.x * maxSpeed, body.velocity.y, planar.normalized.z * maxSpeed);
        }

        private bool NearVehicle() => Vector3.Distance(driver.position, transform.position) < 4f;

        private void ToggleDriving()
        {
            driving = !driving;
            if (mover != null) mover.enabled = !driving;
            if (driving)
            {
                driver.gameObject.SetActive(false);
                followCamera.SetTarget(transform);
            }
            else
            {
                driver.position = transform.position + transform.right * 1.8f + Vector3.up * 0.2f;
                driver.gameObject.SetActive(true);
                followCamera.SetTarget(driver);
                body.velocity = Vector3.zero;
            }
        }

        private void OnGUI()
        {
            if (driver == null) return;
            bool near = NearVehicle();
            if (!driving && near)
            {
                Rect r = new Rect(Screen.width - 170f, Screen.height - 115f, 145f, 48f);
                if (GUI.Button(r, "ENTER VEHICLE")) ToggleDriving();
            }
            else if (driving)
            {
                Rect r = new Rect(Screen.width - 170f, Screen.height - 115f, 145f, 48f);
                if (GUI.Button(r, "EXIT VEHICLE")) ToggleDriving();
                GUI.Label(new Rect(18f, Screen.height - 55f, 240f, 30f), "DRIVE  //  LEFT JOYSTICK");
            }
        }
    }
}