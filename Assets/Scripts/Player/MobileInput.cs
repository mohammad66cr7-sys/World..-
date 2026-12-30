using UnityEngine;
using UnityEngine.InputSystem;

namespace IronShadow
{
    // Left-side drag moves; right-side drag rotates the camera; a lower-right tap jumps.
    public sealed class MobileInput : MonoBehaviour
    {
        public Vector2 Move { get; private set; }
        public Vector2 LookDelta { get; private set; }
        public bool JumpPressed { get; private set; }
        [SerializeField, Range(0.1f, 0.45f)] private float joystickRadius = 0.22f;
        private int moveFinger = -1;
        private int lookFinger = -1;
        private Vector2 moveOrigin;

        private void Update()
        {
            LookDelta = Vector2.zero;
            if (Touchscreen.current == null) return;
            foreach (var touch in Touchscreen.current.touches)
            {
                int finger = touch.touchId.ReadValue();
                if (!touch.press.isPressed)
                {
                    if (finger == moveFinger) { moveFinger = -1; Move = Vector2.zero; }
                    if (finger == lookFinger) lookFinger = -1;
                    continue;
                }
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
                    if (position.y > Screen.height * 0.72f && position.x > Screen.width * 0.78f)
                        JumpPressed = true;
                    else lookFinger = finger;
                }
                if (finger == moveFinger)
                {
                    float radius = Mathf.Max(1f, Screen.height * joystickRadius);
                    Move = Vector2.ClampMagnitude((position - moveOrigin) / radius, 1f);
                }
                else if (finger == lookFinger) LookDelta += delta;
            }
        }

        public bool ConsumeJump()
        {
            bool pressed = JumpPressed;
            JumpPressed = false;
            return pressed;
        }
    }
}