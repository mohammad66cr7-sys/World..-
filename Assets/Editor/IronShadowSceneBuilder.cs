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

            EditorSceneManager.SaveScene(scene, "Assets/Scenes/Greybridge_Prototype.unity");
            AssetDatabase.SaveAssets();
            Debug.Log("Iron Shadow starter scene created.");
        }
    }
}
#endif
