using UnityEngine;
using UnityEngine.InputSystem;

namespace IronShadow
{
    public sealed class GameMenu : MonoBehaviour
    {
        private static readonly string[] Operators = { "ALEX", "NOVA", "MORGAN" };
        private MissionRuntime mission;
        private CampaignProgress campaign;
        private int selectedOperator;
        private bool visible = true;
        private bool settingsOpen;
        private bool completionShown;
        private GUIStyle heading;
        private GUIStyle body;
        private GUIStyle button;

        private void Awake()
        {
            mission = FindFirstObjectByType<MissionRuntime>();
            campaign = FindFirstObjectByType<CampaignProgress>();
            selectedOperator = Mathf.Clamp(PlayerPrefs.GetInt("iron_shadow_operator", 0), 0, Operators.Length - 1);
            Time.timeScale = 0f;
        }

        private void Update()
        {
            if (mission != null && mission.IsComplete && !completionShown)
            {
                completionShown = true;
                visible = true;
                settingsOpen = false;
                Time.timeScale = 0f;
            }
            if (Keyboard.current != null && Keyboard.current.escapeKey.wasPressedThisFrame)
            {
                visible = !visible;
                settingsOpen = false;
                Time.timeScale = visible ? 0f : 1f;
            }
        }

        private void Styles()
        {
            if (heading != null) return;
            heading = new GUIStyle(GUI.skin.label) { fontSize = 25, fontStyle = FontStyle.Bold, alignment = TextAnchor.MiddleCenter };
            heading.normal.textColor = new Color(0.88f, 0.72f, 0.38f);
            body = new GUIStyle(GUI.skin.label) { fontSize = 15, wordWrap = true, alignment = TextAnchor.MiddleCenter };
            body.normal.textColor = Color.white;
            button = new GUIStyle(GUI.skin.button) { fontSize = 15, fixedHeight = 42 };
        }

        private void OnGUI()
        {
            if (!visible) return;
            Styles();
            float w = Mathf.Min(440f, Screen.width - 32f);
            float h = settingsOpen ? 300f : Mathf.Min(590f, Screen.height - 24f);
            Rect panel = new Rect((Screen.width - w) * 0.5f, (Screen.height - h) * 0.5f, w, h);
            GUI.Box(panel, GUIContent.none);
            GUILayout.BeginArea(new Rect(panel.x + 22f, panel.y + 18f, panel.width - 44f, panel.height - 36f));
            GUILayout.Label("OPERATION: IRON SHADOW", heading);
            GUILayout.Space(8f);
            if (settingsOpen)
            {
                GUILayout.Label("SETTINGS", heading);
                GUILayout.Label("Controls: left side to move, right side to look, lower-right tap to jump. ESC opens or closes this menu.", body);
                GUILayout.Space(18f);
                if (GUILayout.Button("BACK", button)) { AudioDirector.PlayUi(); settingsOpen = false; }
            }
            else
            {
                GUILayout.Label("GREYBRIDGE // CAMPAIGN", body);
                GUILayout.Space(12f);
                GUILayout.Label("OPERATOR", body);
                GUILayout.BeginHorizontal();
                if (GUILayout.Button("<", button)) ChangeOperator(-1);
                GUILayout.Label(Operators[selectedOperator], body, GUILayout.Height(42f));
                if (GUILayout.Button(">", button)) ChangeOperator(1);
                GUILayout.EndHorizontal();
                GUILayout.Space(12f);
                GUILayout.Label(mission != null && mission.IsComplete ? "MISSION COMPLETE" : "MISSION", body);
                if (mission != null && campaign != null)
                {
                    int index = mission.SelectedMission;
                    GUILayout.Label(MissionCatalog.Get(index).title, heading);
                    GUILayout.Label(MissionCatalog.Get(index).briefing, body, GUILayout.Height(48f));
                    GUILayout.BeginHorizontal();
                    GUI.enabled = index > 0 && campaign.IsUnlocked(index - 1);
                    if (GUILayout.Button("PREVIOUS", button)) SelectMission(index - 1);
                    GUI.enabled = campaign.IsUnlocked(Mathf.Min(index + 1, MissionCatalog.All.Length - 1)) && index < MissionCatalog.All.Length - 1;
                    if (GUILayout.Button("NEXT", button)) SelectMission(index + 1);
                    GUI.enabled = true;
                    GUILayout.EndHorizontal();
                }
                GUILayout.Space(12f);
                if (GUILayout.Button("START MISSION", button))
                {
                    AudioDirector.PlayUi();
                    if (campaign != null && mission != null)
                    {
                        campaign.SelectMission(mission.SelectedMission);
                        mission.StartMission(mission.SelectedMission);
                        completionShown = false;
                    }
                    visible = false;
                    Time.timeScale = 1f;
                }
                if (GUILayout.Button("SETTINGS", button)) { AudioDirector.PlayUi(); settingsOpen = true; }
                if (campaign != null) { int level = campaign.GetOperatorUpgrade(campaign.SelectedOperator); GUILayout.Label("OPERATOR UPGRADE  //  RANK " + level + "/5  //  POINTS " + campaign.Data.upgradePoints, body); if (GUILayout.Button("UPGRADE SELECTED OPERATOR", button)) { AudioDirector.PlayUi(); campaign.UpgradeSelectedOperator(); } GUILayout.Label("ACHIEVEMENTS  " + campaign.AchievementCount + " / 5", body); } GUILayout.Label("ESC  //  PAUSE", body);
            }
            GUILayout.EndArea();
        }

        private void ChangeOperator(int direction)
        {
            selectedOperator = (selectedOperator + direction + Operators.Length) % Operators.Length;
            PlayerPrefs.SetInt("iron_shadow_operator", selectedOperator);
            PlayerPrefs.Save();
        }

        private void SelectMission(int index)
        {
            if (campaign == null || mission == null || !campaign.SelectMission(index)) return;
            mission.StartMission(index);
        }

        private void OnDestroy() => Time.timeScale = 1f;
    }
}