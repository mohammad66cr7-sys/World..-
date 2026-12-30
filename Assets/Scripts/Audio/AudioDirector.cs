using UnityEngine;

namespace IronShadow
{
    [DisallowMultipleComponent]
    public sealed class AudioDirector : MonoBehaviour
    {
        public static AudioDirector Instance { get; private set; }
        [SerializeField, Range(0f, 1f)] private float musicVolume = 0.18f;
        [SerializeField, Range(0f, 1f)] private float effectsVolume = 0.55f;
        private AudioSource musicSource;
        private AudioSource effectsSource;
        private AudioClip ambience;
        private AudioClip click;
        private AudioClip objective;
        private AudioClip complete;

        private void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
            musicSource = gameObject.AddComponent<AudioSource>();
            effectsSource = gameObject.AddComponent<AudioSource>();
            musicSource.loop = true;
            musicSource.playOnAwake = false;
            musicSource.spatialBlend = 0f;
            effectsSource.playOnAwake = false;
            effectsSource.spatialBlend = 0f;
            ambience = CreateAmbientLoop();
            click = CreateTone("UI_Click", 660f, 0.055f, 0.22f);
            objective = CreateTone("Objective_Confirmed", 880f, 0.16f, 0.28f);
            complete = CreateTone("Mission_Complete", 523.25f, 0.48f, 0.32f);
            musicSource.clip = ambience;
            musicSource.volume = musicVolume;
            musicSource.Play();
        }

        public static void PlayUi()
        {
            if (Instance != null) Instance.Play(click: true);
        }

        public static void PlayObjective()
        {
            if (Instance != null) Instance.PlayObjectiveInternal();
        }

        public static void PlayMissionComplete()
        {
            if (Instance != null) Instance.PlayCompleteInternal();
        }

        private void Play(bool click)
        {
            effectsSource.PlayOneShot(this.click, effectsVolume);
        }

        private void PlayObjectiveInternal() => effectsSource.PlayOneShot(objective, effectsVolume);
        private void PlayCompleteInternal() => effectsSource.PlayOneShot(complete, effectsVolume);

        private AudioClip CreateAmbientLoop()
        {
            const int rate = 22050;
            const int seconds = 12;
            int count = rate * seconds;
            float[] samples = new float[count];
            float[] notes = { 110f, 164.81f, 220f, 164.81f };
            for (int i = 0; i < count; i++)
            {
                float time = i / (float)rate;
                int bar = Mathf.FloorToInt(time / 3f) % notes.Length;
                float fade = Mathf.Min(1f, i / 600f, (count - 1 - i) / 600f);
                float bed = Mathf.Sin(2f * Mathf.PI * notes[bar] * time) * 0.42f;
                float overtone = Mathf.Sin(2f * Mathf.PI * notes[bar] * 2f * time) * 0.12f;
                samples[i] = (bed + overtone) * fade * 0.12f;
            }
            var clip = AudioClip.Create("IronShadow_Original_Ambience", count, 1, rate, false);
            clip.SetData(samples, 0);
            return clip;
        }

        private AudioClip CreateTone(string name, float frequency, float duration, float amplitude)
        {
            const int rate = 22050;
            int count = Mathf.CeilToInt(rate * duration);
            float[] samples = new float[count];
            for (int i = 0; i < count; i++)
            {
                float t = i / (float)rate;
                float envelope = Mathf.Clamp01(Mathf.Min(t * 45f, (duration - t) * 14f));
                samples[i] = Mathf.Sin(2f * Mathf.PI * frequency * t) * envelope * amplitude;
            }
            var clip = AudioClip.Create(name, count, 1, rate, false);
            clip.SetData(samples, 0);
            return clip;
        }

        private void OnDestroy()
        {
            if (Instance == this) Instance = null;
            if (ambience != null) Destroy(ambience);
            if (click != null) Destroy(click);
            if (objective != null) Destroy(objective);
            if (complete != null) Destroy(complete);
        }
    }
}