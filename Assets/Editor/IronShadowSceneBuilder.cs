#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using System.IO;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace IronShadow.Editor
{
    public static class IronShadowSceneBuilder
    {
        private static readonly Dictionary<int, Material> MaterialCache = new Dictionary<int, Material>();
        [MenuItem("Iron Shadow/Build Starter Scene")]
        public static void Build()
        {
            foreach (var entry in MaterialCache) if (entry.Value != null) Object.DestroyImmediate(entry.Value);
            MaterialCache.Clear();
            Directory.CreateDirectory("Assets/Scenes");
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
            ground.name = "Greybridge_Ground";
            ground.transform.localScale = new Vector3(12f, 1f, 12f);

            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
            RenderSettings.ambientLight = new Color(0.48f, 0.52f, 0.58f);
            RenderSettings.fog = true;
            RenderSettings.fogColor = new Color(0.48f, 0.54f, 0.62f);
            RenderSettings.fogMode = FogMode.Linear;
            RenderSettings.fogStartDistance = 45f;
            RenderSettings.fogEndDistance = 125f;
            CreateCityEnvironment();
            CreateBuildingInterior();

            var player = new GameObject("Player_Operator");
            player.transform.position = new Vector3(0f, 1f, 0f);
            var capsule = player.AddComponent<CharacterController>();
            capsule.height = 1.8f; capsule.radius = 0.38f;
            player.AddComponent<IronShadow.ThirdPersonMover>();
            CreateCompanion(player.transform);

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
            var rainObject = new GameObject("Greybridge_Rain");
            var rain = rainObject.AddComponent<ParticleSystem>();
            var main = rain.main;
            main.startLifetime = 1.8f; main.startSpeed = 18f; main.startSize = 0.045f;
            main.maxParticles = 1800; main.simulationSpace = ParticleSystemSimulationSpace.World;
            var emission = rain.emission; emission.rateOverTime = 0f;
            var shape = rain.shape; shape.shapeType = ParticleSystemShapeType.Box; shape.scale = new Vector3(55f, 1f, 70f);
            rainObject.transform.position = new Vector3(0f, 18f, 24f);

            var systems = new GameObject("GameSystems");
            systems.AddComponent<IronShadow.MobileInput>();
            systems.AddComponent<IronShadow.CampaignProgress>();
            systems.AddComponent<IronShadow.MissionRuntime>();
            systems.AddComponent<IronShadow.MissionHud>();
            systems.AddComponent<IronShadow.GameMenu>();
            systems.AddComponent<IronShadow.MissionNavigator>();
            systems.AddComponent<IronShadow.WorldEnvironmentCycle>().Configure(light, rain);
            systems.AddComponent<IronShadow.AudioDirector>();
            systems.AddComponent<IronShadow.RuntimePerformance>();
            CreateVehicle(player.transform, follow, systems.GetComponent<IronShadow.MobileInput>());

            // Mission 1: visit three signal beacons.
            CreateMarker("Signal_Beacon_A", new Vector3(-5f, 1f, 8f), false, 1);
            CreateMarker("Signal_Beacon_B", new Vector3(0f, 1f, 12f), false, 1);
            CreateMarker("Signal_Beacon_C", new Vector3(5f, 1f, 8f), false, 1);

            // Mission 3: inspect three civic control stations.
            CreateControlStation("Control_Station_A", new Vector3(-7f, 1f, 28f), 3);
            CreateControlStation("Control_Station_B", new Vector3(0f, 1f, 34f), 3);
            CreateControlStation("Control_Station_C", new Vector3(7f, 1f, 28f), 3);

            // Mission 4: meet three community members at the safe route.
            CreateCommunityMember("Community_Member_A", new Vector3(-3f, 1f, 39f), 4);
            CreateCommunityMember("Community_Member_B", new Vector3(3f, 1f, 43f), 4);
            CreateCommunityMember("Community_Member_C", new Vector3(-3f, 1f, 47f), 4);

            CreateMarker("Mission_Destination", new Vector3(0f, 1f, 55f), true);

            EditorSceneManager.SaveScene(scene, "Assets/Scenes/Greybridge_Prototype.unity");
            AssetDatabase.SaveAssets();
            Debug.Log("Iron Shadow starter scene created.");
        }



        private static void CreateVehicle(Transform player, IronShadow.FollowCamera cameraRig, IronShadow.MobileInput mobileInput)
        {
            var vehicle = new GameObject("Greybridge_Service_Vehicle");
            vehicle.transform.position = new Vector3(0f, 0.65f, 3.2f);
            var body = GameObject.CreatePrimitive(PrimitiveType.Cube);
            body.name = "Vehicle_Body";
            body.transform.SetParent(vehicle.transform, false);
            body.transform.localPosition = new Vector3(0f, 0.15f, 0f);
            body.transform.localScale = new Vector3(2.1f, 0.85f, 3.8f);
            body.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.12f, 0.24f, 0.29f));
            var cabin = GameObject.CreatePrimitive(PrimitiveType.Cube);
            cabin.name = "Vehicle_Cabin";
            cabin.transform.SetParent(vehicle.transform, false);
            cabin.transform.localPosition = new Vector3(0f, 0.82f, -0.15f);
            cabin.transform.localScale = new Vector3(1.55f, 0.75f, 1.8f);
            cabin.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.18f, 0.32f, 0.38f));
            Object.DestroyImmediate(cabin.GetComponent<Collider>());
            for (int side = -1; side <= 1; side += 2)
            {
                for (int axle = -1; axle <= 1; axle += 2)
                {
                    var wheel = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
                    wheel.name = "Vehicle_Wheel";
                    wheel.transform.SetParent(vehicle.transform, false);
                    wheel.transform.localPosition = new Vector3(side * 1.02f, -0.2f, axle * 1.18f);
                    wheel.transform.localRotation = Quaternion.Euler(0f, 0f, 90f);
                    wheel.transform.localScale = new Vector3(0.28f, 0.22f, 0.28f);
                    wheel.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.045f, 0.05f, 0.06f));
                    Object.DestroyImmediate(wheel.GetComponent<Collider>());
                }
            }
            var rb = vehicle.AddComponent<Rigidbody>();
            rb.centerOfMass = new Vector3(0f, -0.25f, 0f);
            var controller = vehicle.AddComponent<IronShadow.VehicleController>();
            controller.Configure(player, cameraRig, mobileInput);
        }



        private static void CreateCompanion(Transform player)
        {
            var companion = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            companion.name = "Community_Companion";
            companion.transform.position = player.position + new Vector3(-1.5f, 0f, -2f);
            companion.transform.localScale = new Vector3(0.72f, 0.9f, 0.72f);
            companion.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.22f, 0.48f, 0.42f));
            Object.DestroyImmediate(companion.GetComponent<Collider>());
            companion.AddComponent<IronShadow.CommunityCompanion>().Configure(player);
        }

        private static void CreateBuildingInterior()
        {
            var floorMat = MakeMaterial(new Color(0.22f, 0.24f, 0.27f));
            var wallMat = MakeMaterial(new Color(0.34f, 0.37f, 0.4f));
            var trimMat = MakeMaterial(new Color(0.68f, 0.49f, 0.23f));
            Vector3 center = new Vector3(36f, 0f, 12f);
            CreateBlock("Civic_Hall_Interior_Floor", center + new Vector3(0f, 0.05f, 0f), new Vector3(14f, 0.1f, 12f), floorMat);
            CreateBlock("Civic_Hall_Interior_Back_Wall", center + new Vector3(0f, 2.2f, 6f), new Vector3(14f, 4.4f, 0.25f), wallMat);
            CreateBlock("Civic_Hall_Interior_Left_Wall", center + new Vector3(-7f, 2.2f, 0f), new Vector3(0.25f, 4.4f, 12f), wallMat);
            CreateBlock("Civic_Hall_Interior_Right_Wall", center + new Vector3(7f, 2.2f, 0f), new Vector3(0.25f, 4.4f, 12f), wallMat);
            CreateBlock("Civic_Hall_Interior_Ceiling", center + new Vector3(0f, 4.4f, 0f), new Vector3(14f, 0.2f, 12f), wallMat);
            CreateBlock("Civic_Hall_Service_Desk", center + new Vector3(0f, 0.65f, 1.2f), new Vector3(4.2f, 1.2f, 0.8f), trimMat);
            for (int i = 0; i < 3; i++)
            {
                CreateBlock("Interior_Bench_" + i, center + new Vector3(-4f + i * 4f, 0.45f, -2.8f), new Vector3(2.2f, 0.35f, 0.65f), trimMat);
            }
            var outside = new GameObject("Civic_Hall_Outside_Return");
            outside.transform.position = new Vector3(-8.2f, 1f, 16f);
            var inside = new GameObject("Civic_Hall_Interior_Return");
            inside.transform.position = center + new Vector3(0f, 1f, -3.5f);
            CreatePortal("Civic_Hall_Entrance", new Vector3(-9.7f, 1f, 16f), inside.transform, "ENTER CIVIC HALL");
            CreatePortal("Civic_Hall_Exit", center + new Vector3(0f, 1f, -5.2f), outside.transform, "EXIT BUILDING");
        }

        private static void CreatePortal(string name, Vector3 position, Transform destination, string label)
        {
            var portal = new GameObject(name);
            portal.transform.position = position;
            var trigger = portal.AddComponent<BoxCollider>();
            trigger.isTrigger = true;
            trigger.size = new Vector3(2.2f, 2.4f, 1.6f);
            portal.AddComponent<IronShadow.InteriorPortal>().Configure(destination, label);
        }

        private static void CreateCityEnvironment()
        {
            var asphalt = MakeMaterial(new Color(0.12f, 0.14f, 0.17f));
            var sidewalk = MakeMaterial(new Color(0.34f, 0.36f, 0.38f));
            var concrete = MakeMaterial(new Color(0.42f, 0.45f, 0.48f));
            var glass = MakeMaterial(new Color(0.12f, 0.28f, 0.36f));
            var gold = MakeMaterial(new Color(0.72f, 0.52f, 0.22f));

            CreateBlock("Main_Road", new Vector3(0f, 0.035f, 25f), new Vector3(9f, 0.08f, 78f), asphalt);
            CreateBlock("West_Sidewalk", new Vector3(-5.3f, 0.08f, 25f), new Vector3(1.4f, 0.16f, 78f), sidewalk);
            CreateBlock("East_Sidewalk", new Vector3(5.3f, 0.08f, 25f), new Vector3(1.4f, 0.16f, 78f), sidewalk);

            float[] positions = { -8f, 3f, 16f, 29f, 42f };
            for (int i = 0; i < positions.Length; i++)
            {
                float z = positions[i];
                float westHeight = 8f + (i % 3) * 3f;
                float eastHeight = 10f + ((i + 1) % 3) * 2.5f;
                CreateBuilding("Greybridge_West_" + i, new Vector3(-14f, westHeight * 0.5f, z), new Vector3(8f, westHeight, 8f), concrete, glass);
                CreateBuilding("Greybridge_East_" + i, new Vector3(14f, eastHeight * 0.5f, z + 4f), new Vector3(8f, eastHeight, 8f), concrete, glass);
            }

            for (int i = 0; i < 6; i++)
            {
                float z = -4f + i * 10f;
                CreateStreetLamp(new Vector3(-6.1f, 0f, z), gold);
                CreateStreetLamp(new Vector3(6.1f, 0f, z + 4f), gold);
            }

            for (int i = 0; i < 7; i++)
            {
                float z = -10f + i * 10f;
                CreateTree(new Vector3(-9f, 0f, z));
                CreateTree(new Vector3(9f, 0f, z + 4f));
            }
        }

        private static void CreateBuilding(string name, Vector3 position, Vector3 scale, Material wall, Material windows)
        {
            var building = GameObject.CreatePrimitive(PrimitiveType.Cube);
            building.name = name;
            building.transform.position = position;
            building.transform.localScale = scale;
            building.GetComponent<Renderer>().sharedMaterial = wall;

            var facade = GameObject.CreatePrimitive(PrimitiveType.Cube);
            facade.name = name + "_Glass_Facade";
            facade.transform.position = position + new Vector3(0f, 0f, -scale.z * 0.501f);
            facade.transform.localScale = new Vector3(scale.x * 0.72f, scale.y * 0.78f, 0.04f);
            facade.GetComponent<Renderer>().sharedMaterial = windows;
            Object.DestroyImmediate(facade.GetComponent<Collider>());
        }

        private static void CreateStreetLamp(Vector3 position, Material metal)
        {
            var pole = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            pole.name = "Street_Lamp";
            pole.transform.position = position + Vector3.up * 2f;
            pole.transform.localScale = new Vector3(0.08f, 2f, 0.08f);
            pole.GetComponent<Renderer>().sharedMaterial = metal;
            var lamp = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            lamp.name = "Lamp_Light";
            lamp.transform.position = position + new Vector3(0f, 4.05f, 0f);
            lamp.transform.localScale = Vector3.one * 0.28f;
            lamp.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(1f, 0.78f, 0.42f));
            Object.DestroyImmediate(lamp.GetComponent<Collider>());
        }

        private static void CreateTree(Vector3 position)
        {
            var trunk = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            trunk.name = "Street_Tree_Trunk";
            trunk.transform.position = position + Vector3.up;
            trunk.transform.localScale = new Vector3(0.22f, 1f, 0.22f);
            trunk.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.28f, 0.19f, 0.12f));
            var crown = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            crown.name = "Street_Tree_Crown";
            crown.transform.position = position + Vector3.up * 2.6f;
            crown.transform.localScale = new Vector3(1.7f, 2.2f, 1.7f);
            crown.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.16f, 0.32f, 0.22f));
            Object.DestroyImmediate(crown.GetComponent<Collider>());
        }

        private static void CreateBlock(string name, Vector3 position, Vector3 scale, Material material)
        {
            var block = GameObject.CreatePrimitive(PrimitiveType.Cube);
            block.name = name;
            block.transform.position = position;
            block.transform.localScale = scale;
            block.GetComponent<Renderer>().sharedMaterial = material;
        }

        private static Material MakeMaterial(Color color)
        {
            int key = color.GetHashCode();
            Material cached;
            if (MaterialCache.TryGetValue(key, out cached) && cached != null) return cached;
            var shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null) shader = Shader.Find("Standard");
            var material = new Material(shader);
            material.color = color;
            MaterialCache[key] = material;
            return material;
        }

        private static void CreateMarker(string objectName, Vector3 position, bool destination, int missionIndex = -1)
        {
            var marker = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            marker.name = objectName;
            marker.transform.position = position;
            marker.transform.localScale = destination
                ? new Vector3(2.2f, 0.08f, 2.2f)
                : new Vector3(1.1f, 0.08f, 1.1f);
            Color markerColor = destination ? new Color(0.2f, 0.72f, 0.42f)
                : missionIndex == 1 ? new Color(0.18f, 0.62f, 0.9f)
                : missionIndex == 3 ? new Color(0.12f, 0.78f, 0.72f)
                : new Color(0.9f, 0.62f, 0.2f);
            marker.GetComponent<Renderer>().sharedMaterial = MakeMaterial(markerColor);

            var trigger = marker.GetComponent<Collider>();
            trigger.isTrigger = true;
            var script = marker.AddComponent<IronShadow.MissionMarker>();
            script.Configure(destination, missionIndex);
        }

        private static void CreateControlStation(string name, Vector3 position, int missionIndex)
        {
            var station = GameObject.CreatePrimitive(PrimitiveType.Cube);
            station.name = name;
            station.transform.position = position + Vector3.up * 0.9f;
            station.transform.localScale = new Vector3(1.1f, 1.8f, 0.55f);
            station.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.16f, 0.38f, 0.42f));
            CreateMarker(name + "_Inspect_Area", position, false, missionIndex);
        }

        private static void CreateCommunityMember(string name, Vector3 position, int missionIndex)
        {
            var person = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            person.name = name;
            person.transform.position = position + Vector3.up * 0.9f;
            person.transform.localScale = new Vector3(0.62f, 0.9f, 0.62f);
            person.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.68f, 0.55f, 0.39f));
            Object.DestroyImmediate(person.GetComponent<Collider>());
            var talkZone = person.AddComponent<SphereCollider>();
            talkZone.isTrigger = true;
            talkZone.radius = 2.5f;
            var npc = person.AddComponent<IronShadow.CommunityNpc>();
            string[] lines =
            {
                "The streets are unsettled, but our neighbours are staying together.",
                "The civic hall is our meeting point. Please check that the route is clear.",
                "Thank you for listening. We are ready to move when you are."
            };
            npc.Configure(name.Replace("_", " "), lines, name.EndsWith("_A"));
        }
    }
}
#endif
