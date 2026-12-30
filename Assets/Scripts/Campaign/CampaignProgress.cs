using System;
using UnityEngine;

namespace IronShadow
{
    [Serializable]
    public sealed class CampaignSaveData
    {
        public int selectedMission;
        public int experience;
        public int operatorLevel = 1;
        public bool[] completedMissions = new bool[5];
    }

    public sealed class CampaignProgress : MonoBehaviour
    {
        public CampaignSaveData Data { get; private set; } = new CampaignSaveData();
        private const string SaveKey = "iron_shadow_campaign_v1";

        private void Awake() => Load();

        public void AddExperience(int amount)
        {
            Data.experience = Mathf.Max(0, Data.experience + amount);
            Save();
        }

        public void CompleteMission(int index)
        {
            if (index < 0 || index >= Data.completedMissions.Length) return;
            Data.completedMissions[index] = true;
            Save();
        }

        public void Save() => PlayerPrefs.SetString(SaveKey, JsonUtility.ToJson(Data));

        public void Load()
        {
            if (PlayerPrefs.HasKey(SaveKey))
                Data = JsonUtility.FromJson<CampaignSaveData>(PlayerPrefs.GetString(SaveKey)) ?? new CampaignSaveData();
        }
    }
}
