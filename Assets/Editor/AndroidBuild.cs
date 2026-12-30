#if UNITY_EDITOR
using System;
using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;

namespace IronShadow.Editor
{
    public static class AndroidBuild
    {
        public static void Build()
        {
            const string scenePath = "Assets/Scenes/Greybridge_Prototype.unity";
            Directory.CreateDirectory("Assets/Scenes");
            IronShadowSceneBuilder.Build();
            if (!File.Exists(scenePath))
                throw new Exception("Starter scene was not generated: " + scenePath);

            EditorBuildSettings.scenes = new[]
            {
                new EditorBuildSettingsScene(scenePath, true)
            };

            PlayerSettings.companyName = "Iron Shadow Studio";
            PlayerSettings.productName = "OPERATION: IRON SHADOW";
            PlayerSettings.applicationIdentifier = "com.mohammad.ironshadow";
            PlayerSettings.bundleVersion = "1.0.0";
            PlayerSettings.Android.bundleVersionCode = 1;
            PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevelச்ச;
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
            PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android, ScriptingImplementation.IL2CPP);
            EditorUserBuildSettings.buildAppBundle = false;
            EditorUserBuildSettings.androidBuildSystem = AndroidBuildSystem.Gradle;

            Directory.CreateDirectory("Builds/Android");
            var options = new BuildPlayerOptions
            {
                scenes = new[] { scenePath },
                locationPathName = "Builds/Android/Operation-Iron-Shadow.apk",
                target = BuildTarget.Android,
                options = BuildOptions.None
            };
            BuildReport report = BuildPipeline.BuildPlayer(options);
            if (report.summary.result != BuildResult.Succeeded)
                throw new Exception("Android build failed: " + report.summary.result +
                    ", errors: " + report.summary.totalErrors);
            Debug.Log("Final Android APK created: " + options.locationPathName);
        }
    }
}
#endif
