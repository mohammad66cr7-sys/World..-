using UnityEngine;

namespace IronShadow
{
    public sealed class WorldEnvironmentCycle : MonoBehaviour
    {
        [SerializeField] private Light sun;
        [SerializeField] private ParticleSystem rain;
        [SerializeField, Min(30f)] private float fullDayDuration = 360f;
        [SerializeField, Min(20f)] private float weatherChangeInterval = 95f;
        private float dayClock;
        private float weatherClock;
        private bool raining;

        public void Configure(Light directionalLight, ParticleSystem rainEffect)
        {
            sun = directionalLight;
            rain = rainEffect;
        }

        private void Update()
        {
            dayClock += Time.deltaTime;
            weatherClock += Time.deltaTime;
            float phase = (dayClock % fullDayDuration) / fullDayDuration;
            float daylight = Mathf.Clamp01(Mathf.Sin((phase - 0.25f) * Mathf.PI * 2f) * 0.5f + 0.5f);
            float warmth = Mathf.Clamp01(1f - Mathf.Abs(phase - 0.25f) * 2f);
            RenderSettings.ambientLight = Color.Lerp(new Color(0.055f, 0.075f, 0.12f), new Color(0.58f, 0.62f, 0.68f), daylight);
            RenderSettings.fogColor = Color.Lerp(new Color(0.07f, 0.09f, 0.15f), new Color(0.48f, 0.54f, 0.62f), daylight);
            if (sun != null)
            {
                sun.intensity = Mathf.Lerp(0.12f, 1.15f, daylight);
                sun.color = Color.Lerp(new Color(0.38f, 0.48f, 0.72f), new Color(1f, 0.91f, 0.76f), warmth);
                sun.transform.rotation = Quaternion.Euler(phase * 360f - 90f, 28f, 0f);
            }

            if (weatherClock >= weatherChangeInterval)
            {
                weatherClock = 0f;
                raining = !raining;
                if (rain != null)
                {
                    var emission = rain.emission;
                    emission.rateOverTime = raining ? 420f : 0f;
                    if (raining) rain.Play();
                    else rain.Stop(true, ParticleSystemStopBehavior.StopEmitting);
                }
                RenderSettings.fogEndDistance = raining ? 72f : 125f;
            }
        }
    }
}