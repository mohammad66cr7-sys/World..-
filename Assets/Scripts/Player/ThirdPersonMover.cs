using UnityEngine;
using UnityEngine.InputSystem;

namespace IronShadow
{
    [RequireComponent(typeof(CharacterController))]
    public sealed class ThirdPersonMover : MonoBehaviour
    {
        [SerializeField] private float moveSpeed = 4.5f;
        [SerializeField] private float sprintSpeed = 6.2f;
        [SerializeField] private float gravity = -20f;
        [SerializeField] private float jumpHeight = 1.15f;
        [SerializeField] private Transform cameraTransform;
        [SerializeField] private MobileInput mobileInput;
        private CharacterController controller;
        private float verticalVelocity;
        private CampaignProgress campaign;

        private void Awake()
        {
            controller = GetComponent<CharacterController>();
            if (cameraTransform == null && Camera.main != null) cameraTransform = Camera.main.transform;
            if (mobileInput == null) mobileInput = FindFirstObjectByType<MobileInput>();
            campaign = FindFirstObjectByType<CampaignProgress>();
        }

        private void Update()
        {
            Vector2 input = mobileInput != null ? mobileInput.Move : Vector2.zero;
            bool sprint = false;
            if (Keyboard.current != null)
            {
                if (Keyboard.current.aKey.isPressed) input.x -= 1f;
                if (Keyboard.current.dKey.isPressed) input.x += 1f;
                if (Keyboard.current.wKey.isPressed) input.y += 1f;
                if (Keyboard.current.sKey.isPressed) input.y -= 1f;
                sprint = Keyboard.current.leftShiftKey.isPressed;
                if (Keyboard.current.spaceKey.wasPressedThisFrame) TryJump();
            }
            input = Vector2.ClampMagnitude(input, 1f);
            Vector3 forward = cameraTransform != null ? cameraTransform.forward : Vector3.forward;
            Vector3 right = cameraTransform != null ? cameraTransform.right : Vector3.right;
            forward.y = 0f; right.y = 0f; forward.Normalize(); right.Normalize();
            Vector3 move = forward * input.y + right * input.x;
            if (controller.isGrounded && verticalVelocity < 0f) verticalVelocity = -2f;
            if (mobileInput != null && mobileInput.ConsumeJump()) TryJump();
            verticalVelocity += gravity * Time.deltaTime;
            int upgrade = campaign != null ? campaign.GetOperatorUpgrade(campaign.SelectedOperator) : 0;
            float multiplier = 1f + upgrade * 0.045f;
            float speed = (sprint ? sprintSpeed : moveSpeed) * multiplier;
            controller.Move((move * speed + Vector3.up * verticalVelocity) * Time.deltaTime);
            if (move.sqrMagnitude > 0.001f)
                transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(move), 12f * Time.deltaTime);
        }

        private void TryJump()
        {
            if (controller.isGrounded) verticalVelocity = Mathf.Sqrt(jumpHeight * -2f * gravity);
        }
    }
}