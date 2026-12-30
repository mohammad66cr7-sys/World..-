using UnityEngine;

namespace IronShadow
{
    public sealed class MissionHud : MonoBehaviour
    {
        [SerializeField] private MissionRuntime mission;
        [SerializeField] private CampaignProgress campaign;
        private GUIStyle titleStyle;
        private GUIStyle bodyStyle;
        private GUIStyle panelStyle;

        private void Awake()
        {
            if (mission == null) mission = FindFirstObjectByType<MissionRuntime>();
            if (campaign == null) campaign = FindFirstObjectByType<CampaignProgress>();
        }

        private void EnsureStyles()
        {
            if (titleStyle != null) return;
            titleStyle = new GUIStyle(GUI.skin.label) { fontSize = 20, fontStyle = FontStyle.Bold, normal = { textColor = Color.white } };
            bodyStyle = new GUIStyle(GUI.skin.label) { fontSize = 14, normal = { textColor = Color.white }, wordWrap = true };
            panelStyle = new GUIStyle(GUI.skin.box);
        }

        private void OnGUI()
        {
            if (mission == null || campaign == null) return;
            EnsureStyles();
            float scale = Mathf.Clamp(Screen.width / 420f, 0.8f, 1.35f);
            Matrix4x4 old = GUI.matrix;
            GUI.matrix = Matrix4x4.TRS(Vector3.zero, Quaternion.identity, new Vector3(scale, scale, 1f));
            float width = 310f;
            float height = 142f;
            GUI.Box(new Rect(12f, 12f, width, height), GUIContent.none, panelStyle);
            GUI.Label(new Rect(26f, 20f, width - 28f, 28f), "OPERATION: IRON SHADOW", titleStyle);
            GUI.Label(new Rect(26f, 52f, width - 28f, 24f), mission.Current.title, bodyStyle);
            string progress = mission.IsComplete
                ? "MISSION COMPLETE - Return to the campaign menu"
                : mission.Current.requiredInteractions > 0
                    ? "Objectives: " + mission.InteractionCount + " / " + mission.Current.requiredInteractions
                    : "Reach the destination marker";
            GUI.Label(new Rect(26f, 78f, width - 28f, 22f), progress, bodyStyle);
            GUI.Label(new Rect(26f, 101f, width - 28f, 22f),
                "XP " + campaign.Data.experience + "   Operator Lv. " + campaign.Data.operatorLevel + "   Achievements " + campaign.AchievementCount + "/5", bodyStyle);
            GUI.matrix = old;
        }
    }
}