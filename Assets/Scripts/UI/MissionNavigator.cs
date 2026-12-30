using UnityEngine;

namespace IronShadow
{
    public sealed class MissionNavigator : MonoBehaviour
    {
        [SerializeField] private Transform player;
        [SerializeField] private MissionRuntime mission;
        [SerializeField] private float mapRange = 65f;
        private Transform destination;
        private Transform[] beacons;
        private Transform[] stations;
        private Transform[] community;
        private GUIStyle titleStyle;
        private GUIStyle infoStyle;

        private void Awake()
        {
            if (mission == null) mission = FindFirstObjectByType<MissionRuntime>();
            if (player == null)
            {
                var found = GameObject.Find("Player_Operator");
                if (found != null) player = found.transform;
            }
            destination = FindNamed("Mission_Destination");
            beacons = FindMany("Signal_Beacon_");
            stations = FindMany("Control_Station_");
            community = FindMany("Community_Member_");
        }

        private Transform FindNamed(string name)
        {
            var found = GameObject.Find(name);
            return found != null ? found.transform : null;
        }

        private Transform[] FindMany(string prefix)
        {
            var all = FindObjectsByType<Transform>(FindObjectsSortMode.None);
            var matches = new System.Collections.Generic.List<Transform>();
            foreach (var item in all)
                if (item.name.StartsWith(prefix) && !item.name.EndsWith("_Inspect_Area") && !item.name.EndsWith("_Talk_Area"))
                    matches.Add(item);
            matches.Sort((a, b) => string.CompareOrdinal(a.name, b.name));
            return matches.ToArray();
        }

        private Transform CurrentTarget()
        {
            if (mission == null) return destination;
            int index = mission.SelectedMission;
            if (index == 1 && beacons.Length > 0)
                return mission.InteractionCount < beacons.Length ? beacons[mission.InteractionCount] : destination;
            if (index == 3 && stations.Length > 0)
                return mission.InteractionCount < stations.Length ? stations[mission.InteractionCount] : destination;
            if (index == 4 && community.Length > 0)
                return mission.InteractionCount < community.Length ? community[mission.InteractionCount] : destination;
            return destination;
        }

        private void OnGUI()
        {
            if (player == null || mission == null || mission.IsComplete) return;
            Transform target = CurrentTarget();
            if (target == null) return;
            if (titleStyle == null)
            {
                titleStyle = new GUIStyle(GUI.skin.label) { fontSize = 13, fontStyle = FontStyle.Bold, normal = { textColor = Color.white } };
                infoStyle = new GUIStyle(GUI.skin.label) { fontSize = 12, normal = { textColor = Color.white } };
            }

            Vector3 delta = target.position - player.position;
            float distance = new Vector2(delta.x, delta.z).magnitude;
            float bearing = Mathf.Atan2(delta.x, delta.z) * Mathf.Rad2Deg - player.eulerAngles.y;
            float radians = bearing * Mathf.Deg2Rad;
            float radius = 42f;
            float px = Mathf.Sin(radians) * radius;
            float py = -Mathf.Cos(radians) * radius;
            float size = Mathf.Clamp(Screen.width * 0.27f, 118f, 154f);
            Rect map = new Rect(Screen.width - size - 14f, 14f, size, size);
            GUI.Box(map, GUIContent.none);
            GUI.Label(new Rect(map.x + 8f, map.y + 4f, size - 16f, 20f), "GREYBRIDGE MAP", titleStyle);
            float cx = map.center.x;
            float cy = map.y + size * 0.58f;
            GUI.Box(new Rect(cx - 2f, cy - 2f, 4f, 4f), GUIContent.none);
            float scale = Mathf.Min(1f, mapRange / Mathf.Max(mapRange, distance));
            GUI.Box(new Rect(cx + px * scale - 4f, cy + py * scale - 4f, 8f, 8f), GUIContent.none);
            GUI.Label(new Rect(map.x + 8f, map.y + size - 24f, size - 16f, 20f), "TARGET  " + Mathf.RoundToInt(distance) + " m", infoStyle);
            GUI.Label(new Rect(14f, Screen.height - 88f, 260f, 24f), "WAYPOINT  " + Mathf.RoundToInt(distance) + " m", titleStyle);
        }
    }
}