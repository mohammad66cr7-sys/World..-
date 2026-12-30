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

        public bool IsUnlocked(int index)
        {
            if (index < 0 || index >= MissionCatalog.All.Length) return false;
            if (index == 0) return true;
            return Data.completedMissions[index - 1];
        }

        public bool SelectMission(int index)
        {
            if (!IsUnlocked(index)) return false;
            Data.selectedMission = index;
            Save();
            return true;
        }

        public void AddExperience(int amount)
        {
            Data.experience = Mathf.Max(0, Data.experience + amount);
            Data.operatorLevel = 1 + Data.experience / 500;
            Save();
        }

        public void CompleteMission(int index)
        {
            if (index < 0 || index >= Data.completedMissions.Length || Data.completedMissions[index]) return;
            Data.completedMissions[index] = true;
            AddExperience(MissionCatalog.Get(index).rewardXp);
            Save();
        }

        public void Save()
        {
            PlayerPrefs.SetString(SaveKey, JsonUtility.ToJson(Data));
            PlayerPrefs.Save();
        }

        public void Load()
        {
            if (PlayerPrefs.HasKey(SaveKey))
                Data = JsonUtility.FromJson<CampaignSaveData>(PlayerPrefs.GetString(SaveKey)) ?? new CampaignSaveData();
            if (Data.completedMissions == null) Data.completedMissions = new bool[MissionCatalog.All.Length];
            else if (Data.completedMissions.Length != MissionCatalog.All.Length)
            {
                bool[] migrated = Data.completedMissions;
                Array.Resize(ref migrated, MissionCatalog.All.Length);
                Data.completedMissions = migrated;
            }
            Data.selectedMission = Mathf.Clamp(Data.selectedMission, 0, MissionCatalog.All.Length - 1);
        }
    }
}