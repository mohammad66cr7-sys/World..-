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
        public int upgradePoints;
        public int[] operatorUpgradeLevels = new int[3];
        public bool[] achievements = new bool[5];
        public bool[] completedMissions = new bool[5];
    }

    public sealed class CampaignProgress : MonoBehaviour
    {
        public CampaignSaveData Data { get; private set; } = new CampaignSaveData();
        private const string SaveKey = "iron_shadow_campaign_v2";
        private const string LegacySaveKey = "iron_shadow_campaign_v1";
        public event Action ProgressUpdated;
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
            Data.selectedMission = index; Save(); return true;
        }

        public int SelectedOperator => Mathf.Clamp(PlayerPrefs.GetInt("iron_shadow_operator", 0), 0, 2);
        public int GetOperatorUpgrade(int operatorIndex)
        {
            EnsureArrays();
            return Data.operatorUpgradeLevels[Mathf.Clamp(operatorIndex, 0, 2)];
        }

        public bool UpgradeSelectedOperator()
        {
            EnsureArrays();
            if (Data.upgradePoints <= 0) return false;
            int index = SelectedOperator;
            if (Data.operatorUpgradeLevels[index] >= 5) return false;
            Data.operatorUpgradeLevels[index]++;
            Data.upgradePoints--;
            Save(); ProgressUpdated?.Invoke(); return true;
        }

        public void UnlockAchievement(int index)
        {
            EnsureArrays();
            if (index < 0 || index >= Data.achievements.Length || Data.achievements[index]) return;
            Data.achievements[index] = true;
            Save(); ProgressUpdated?.Invoke();
        }

        public int AchievementCount
        {
            get { EnsureArrays(); int count = 0; foreach (bool unlocked in Data.achievements) if (unlocked) count++; return count; }
        }

        public void AddExperience(int amount)
        {
            Data.experience = Mathf.Max(0, Data.experience + amount);
            Data.operatorLevel = 1 + Data.experience / 500;
            Save(); ProgressUpdated?.Invoke();
        }

        public void CompleteMission(int index)
        {
            if (index < 0 || index >= Data.completedMissions.Length || Data.completedMissions[index]) return;
            Data.completedMissions[index] = true;
            Data.upgradePoints++;
            AddExperience(MissionCatalog.Get(index).rewardXp);
            UnlockAchievement(0);
            if (index == 4) UnlockAchievement(1);
            bool allComplete = true;
            foreach (bool completed in Data.completedMissions) allComplete &= completed;
            if (allComplete) UnlockAchievement(2);
            if (Data.experience >= 500) UnlockAchievement(3);
            if (Data.experience >= 1000) UnlockAchievement(4);
            Save();
        }

        public void Save()
        {
            PlayerPrefs.SetString(SaveKey, JsonUtility.ToJson(Data));
            PlayerPrefs.Save();
        }

        private void EnsureArrays()
        {
            if (Data.completedMissions == null) Data.completedMissions = new bool[MissionCatalog.All.Length];
            if (Data.achievements == null) Data.achievements = new bool[5];
            if (Data.operatorUpgradeLevels == null) Data.operatorUpgradeLevels = new int[3];
            if (Data.completedMissions.Length != MissionCatalog.All.Length)
                Array.Resize(ref Data.completedMissions, MissionCatalog.All.Length);
            if (Data.achievements.Length != 5) Array.Resize(ref Data.achievements, 5);
            if (Data.operatorUpgradeLevels.Length != 3) Array.Resize(ref Data.operatorUpgradeLevels, 3);
        }

        public void Load()
        {
            string savedJson = PlayerPrefs.HasKey(SaveKey) ? PlayerPrefs.GetString(SaveKey) : (PlayerPrefs.HasKey(LegacySaveKey) ? PlayerPrefs.GetString(LegacySaveKey) : null);
            if (!string.IsNullOrEmpty(savedJson)) Data = JsonUtility.FromJson<CampaignSaveData>(savedJson) ?? new CampaignSaveData();
            EnsureArrays();
            Save();
            Data.selectedMission = Mathf.Clamp(Data.selectedMission, 0, MissionCatalog.All.Length - 1);
        }
    }
}