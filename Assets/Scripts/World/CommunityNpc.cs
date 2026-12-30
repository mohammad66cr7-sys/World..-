using UnityEngine;

namespace IronShadow
{
    [RequireComponent(typeof(Collider))]
    public sealed class CommunityNpc : MonoBehaviour
    {
        [SerializeField] private string displayName = "GREYBRIDGE RESIDENT";
        [SerializeField, TextArea] private string[] dialogue =
        {
            "The community centre is still open. People are waiting for a safe route.",
            "The civic hall has supplies and a clear meeting point.",
            "Thank you for checking on everyone. We can move when the route is ready."
        };
        [SerializeField] private bool canRecruitCompanion;
        private bool nearby;
        private bool talking;
        private int line;
        private bool conversationCompleted;
        private MissionRuntime mission;

        public void Configure(string name, string[] lines, bool recruit)
        {
            displayName = name;
            dialogue = lines;
            canRecruitCompanion = recruit;
            var trigger = GetComponent<Collider>();
            if (trigger != null) trigger.isTrigger = true;
        }

        private void Awake() => mission = FindFirstObjectByType<MissionRuntime>();

        private void OnTriggerEnter(Collider other)
        {
            if (other.GetComponent<CharacterController>() != null) nearby = true;
        }

        private void OnTriggerExit(Collider other)
        {
            if (other.GetComponent<CharacterController>() != null)
            {
                nearby = false;
                talking = false;
            }
        }

        private void OnGUI()
        {
            if (!nearby) return;
            float width = Mathf.Min(420f, Screen.width - 32f);
            Rect panel = new Rect((Screen.width - width) * 0.5f, Screen.height - 170f, width, 145f);
            GUI.Box(panel, GUIContent.none);
            if (!talking)
            {
                GUI.Label(new Rect(panel.x + 14f, panel.y + 12f, width - 28f, 28f), displayName);
                if (GUI.Button(new Rect(panel.x + 14f, panel.y + 65f, width - 28f, 48f), "TALK"))
                {
                    talking = true;
                    line = 0;
                }
                return;
            }

            GUI.Label(new Rect(panel.x + 14f, panel.y + 10f, width - 28f, 24f), displayName);
            string text = dialogue != null && dialogue.Length > 0 ? dialogue[Mathf.Clamp(line, 0, dialogue.Length - 1)] : "Stay safe out there.";
            GUI.Label(new Rect(panel.x + 14f, panel.y + 38f, width - 28f, 55f), text);
            string action = line < dialogue.Length - 1 ? "NEXT" : (canRecruitCompanion ? "JOIN THE TEAM" : "FINISH");
            if (GUI.Button(new Rect(panel.x + 14f, panel.y + 96f, width - 28f, 36f), action))
            {
                if (line < dialogue.Length - 1) line++;
                else
                {
                    if (!conversationCompleted && mission != null && mission.SelectedMission == 4) mission.RegisterObjectiveInteraction();
                    conversationCompleted = true;
                    if (canRecruitCompanion)
                    {
                        var companion = FindFirstObjectByType<CommunityCompanion>();
                        if (companion != null) companion.SetFollowing(true);
                    }
                    talking = false;
                }
            }
        }
    }

    public sealed class CommunityCompanion : MonoBehaviour
    {
        [SerializeField] private Transform player;
        [SerializeField] private float followDistance = 2.2f;
        [SerializeField] private float moveSpeed = 3.2f;
        private bool following;

        public void Configure(Transform target) => player = target;
        public void SetFollowing(bool value) => following = value;

        private void Update()
        {
            if (!following || player == null) return;
            Vector3 offset = player.position - player.forward * followDistance - player.right * 1.2f;
            offset.y = transform.position.y;
            Vector3 delta = offset - transform.position;
            if (delta.magnitude > 0.35f)
            {
                transform.position = Vector3.MoveTowards(transform.position, offset, moveSpeed * Time.deltaTime);
                Vector3 look = player.position - transform.position;
                look.y = 0f;
                if (look.sqrMagnitude > 0.01f)
                    transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(look), 7f * Time.deltaTime);
            }
        }
    }
}