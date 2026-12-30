using UnityEngine;
using UnityEngine.InputSystem;

namespace IronShadow
{
    // Screen-left drag moves the operator; screen-right drag orbits the camera.
    // Two fingers are supported independently so movement and looking can happen together.
    public sealed class MobileInput : MonoBehaviour
    {
        public Vector2 Move { get; private set; }
        public Vector2 LookDelta { get; private set; }
        public bool JumpPressed { get; private set; }
        public bool CameraTogglePressed { get; private set; }
        [SerializeField, Range(0.1f, 0.45f)] private float joystickRadius = 0.22f;
        private int moveFinger = -1;
        private int lookFinger = -1;
        private Vector2 moveOrigin;

        private void Update()
        {
            LookDelta = Vector2.zero;
            JumpPressed = false;
            CameraTogglePressed = false;
            if (Touchscreen.current == null) return;

            foreach (var touch in Touchscreen.current.touches)
            {
                if (!touch.press.isPressed)
                {
                    int id = touch.touchId.ReadValue();
                    if (id == moveFinger) { moveFinger = -1; Move = Vector2.zero; }
                    if (id == lookFinger) lookFinger = -1;
                    continue;
                }

                int finger = touch.touchId.ReadValue();
                Vector2 position = touch.position.ReadValue();
                Vector2 delta = touch.delta.ReadValue();
                bool began = touch.phase.ReadValue() == UnityEngine.InputSystem.TouchPhase.Began;
                if (began && position.x < Screen.width * 0.48f && moveFinger < 0)
                {
                    moveFinger = finger;
                    moveOrigin = position;
                }
                else if (began && position.x >= Screen.width * 0.48f && lookFinger < 0)
                {
                    lookFinger = finger;
                }

                if (finger == moveFinger)
                {
                    Vector2 scale = Vector2.one * Mathf.Max(1f, Screen.height * joystickRadius);
                    Move = Vector2.ClampMagnitude((position - moveOrigin) / scale, 1f);
                }
                else if (finger == lookFinger)
                {
                    LookDelta += delta;
                }
            }
        }

        public void RequestJump() => JumpPressed = true;
        public void RequestCameraToggle() => CameraTogglePressed = true;
    }
}