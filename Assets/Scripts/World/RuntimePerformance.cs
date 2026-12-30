using UnityEngine;

namespace IronShadow
{
    [DisallowMultipleComponent]
    public sealed class RuntimePerformance : MonoBehaviour
    {
        private void Awake()
        {
            Application.targetFrameRate = 60;
            QualitySettings.vSyncCount = 0;
            QualitySettings.shadowDistance = 42f;
            QualitySettings.shadowResolution = ShadowResolution.Medium;
            QualitySettings.shadowCascades = 2;
            QualitySettings.antiAliasing = 2;
            Screen.sleepTimeout = SleepTimeout.NeverSleep;
        }
    }
}