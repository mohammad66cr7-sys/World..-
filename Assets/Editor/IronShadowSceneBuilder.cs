#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using System.IO;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace IronShadow.Editor
{
    public static class IronShadowSceneBuilder
    {
        [MenuItem("Iron Shadow/Build Starter Scene")]
        public static void Build()
        {
            Directory.CreateDirectory("Assets/Scenes");
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
            ground.name = "Greybridge_Ground";
            ground.transform.localScale = new Vector3(8f, 1f, 8f);

            var player = new GameObject("Player_Operator");
            player.transform.position = new Vector3(0f, 1f, 0f);
            var capsule = player.AddComponent<CharacterController>();
            capsule.height = 1.8f; capsule.radius = 0.38f;
            player.AddComponent<IronShadow.ThirdPersonMover>();

            var cameraObject = new GameObject("Main Camera");
            cameraObject.tag = "MainCamera";
            var camera = cameraObject.AddComponent<Camera>();
            cameraObject.AddComponent<AudioListener>();
            var follow = cameraObject.AddComponent<IronShadow.FollowCamera>();
            follow.SetTarget(player.transform);
            cameraObject.transform.position = new Vector3(0f, 4f, -6f);

            var lightObject = new GameObject("Directional Light");
            var light = lightObject.AddComponent<Light>();
            light.type = LightType.Directional;
            light.intensity = 1.1f;
            lightObject.transform.rotation = Quaternion.Euler(50f, -30f, 0f);

            var systems = new GameObject("GameSystems");
            systems.AddComponent<IronShadow.MobileInput>();
            systems.AddComponent<IronShadow.CampaignProgress>();
            systems.AddComponent<IronShadow.MissionRuntime>();

            CreateMarker("Objective_Beacon_A", new Vector3(-5f, 1f, 8f), false);
            CreateMarker("Objective_Beacon_B", new Vector3(0f, 1f, 12f), false);
            CreateMarker("Objective_Beacon_C", new Vector3(5f, 1f, 8f), false);
            CreateMarker("Mission_Destination", new Vector3(0f, 1f, 20f), true);

            EditorSceneManager.SaveScene(scene, "Assets/Scenes/Greybridge_Prototype.unity");
            AssetDatabase.SaveAssets();
            Debug.Log("Iron Shadow starter scene created.");
        }

        private static void CreateMarker(string objectName, Vector3 position, bool destination)
        {
            var marker = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            marker.name = objectName;
            marker.transform.position = position;
            marker.transform.localScale = destination
                ? new Vector3(1.8f, 0.08f, 1.8f)
                : new Vector3(0.8f, 0.08f, 0.8f);

            var trigger = marker.GetComponent<Collider>();
            trigger.isTrigger = true;
            var script = marker.AddComponent<IronShadow.MissionMarker>();
            var field = typeof(IronShadow.MissionMarker).GetField("destination",
                System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic);
            if (field != null) field.SetValue(script, destination);
        }
    }
}
#endif
