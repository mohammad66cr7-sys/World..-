using System;
using UnityEngine;

namespace IronShadow
{
    public enum MissionObjectiveType { ReachMarker, DisableTrainingDrones, InspectControlPanels, GuideCommunity }

    [Serializable]
    public sealed class MissionDefinition
    {
        public string id;
        public string title;
        [TextArea] public string briefing;
        public int rewardXp;
        public MissionObjectiveType objective;
        public int requiredInteractions;
    }

    public static class MissionCatalog
    {
        public static readonly MissionDefinition[] All =
        {
            new MissionDefinition { id="training_sector", title="Training Sector", briefing="Reach the marked destination in the training area.", rewardXp=100, objective=MissionObjectiveType.ReachMarker },
            new MissionDefinition { id="drone_sweep", title="Signal Sweep", briefing="Tag the three training beacons, then reach the destination.", rewardXp=150, objective=MissionObjectiveType.DisableTrainingDrones, requiredInteractions=3 },
            new MissionDefinition { id="evac_route", title="Evacuation Route", briefing="Cross Greybridge and reach the community evacuation marker.", rewardXp=200, objective=MissionObjectiveType.ReachMarker },
            new MissionDefinition { id="power_grid", title="Power Grid", briefing="Inspect three civic control stations, then return to the destination.", rewardXp=250, objective=MissionObjectiveType.InspectControlPanels, requiredInteractions=3 },
            new MissionDefinition { id="safe_passage", title="Safe Passage", briefing="Speak with three residents and guide the community group to the designated meeting point.", rewardXp=300, objective=MissionObjectiveType.GuideCommunity, requiredInteractions=3 }
        };

        public static MissionDefinition Get(int index) => All[Mathf.Clamp(index, 0, All.Length - 1)];
    }

    public sealed class MissionRuntime : MonoBehaviour
    {
        public int SelectedMission { get; private set; }
        public int InteractionCount { get; private set; }
        public bool IsComplete { get; private set; }
        public event Action<MissionDefinition, int> ProgressChanged;
        public event Action<MissionDefinition> Completed;
        public MissionDefinition Current => MissionCatalog.Get(SelectedMission);
        private CampaignProgress campaign;

        private void Start()
        {
            campaign = FindFirstObjectByType<CampaignProgress>();
            int requested = campaign != null ? campaign.Data.selectedMission : 0;
            StartMission(requested);
        }

        public void StartMission(int index)
        {
            SelectedMission = Mathf.Clamp(index, 0, MissionCatalog.All.Length - 1);
            InteractionCount = 0;
            IsComplete = false;
            ProgressChanged?.Invoke(Current, InteractionCount);
        }

        public void RegisterObjectiveInteraction()
        {
            if (IsComplete || Current.requiredInteractions <= 0) return;
            InteractionCount = Mathf.Min(Current.requiredInteractions, InteractionCount + 1);
            AudioDirector.PlayObjective();
            ProgressChanged?.Invoke(Current, InteractionCount);
        }

        public bool CanCompleteAtDestination() =>
            !IsComplete && InteractionCount >= Current.requiredInteractions;

        public void CompleteAtDestination()
        {
            if (!CanCompleteAtDestination()) return;
            IsComplete = true;
            if (campaign != null) campaign.CompleteMission(SelectedMission);
            AudioDirector.PlayMissionComplete();
            Completed?.Invoke(Current);
        }
    }
}