using System.Collections.Generic;
using UnityEngine;

namespace Frostline.Core.ResourceFlow
{
    public sealed class ResourceStockpile : MonoBehaviour
    {
        [SerializeField] private List<ResourceAmount> startingResources = new();
        private readonly Dictionary<ResourceType, float> amounts = new();

        private void Awake()
        {
            foreach (var resource in startingResources)
            {
                amounts[resource.Type] = resource.Amount;
            }
        }

        public float Get(ResourceType type)
        {
            return amounts.TryGetValue(type, out var value) ? value : 0f;
        }

        public void Add(ResourceType type, float amount)
        {
            amounts[type] = Mathf.Max(0f, Get(type) + amount);
        }

        public bool TryConsume(ResourceType type, float amount)
        {
            var current = Get(type);
            if (current < amount)
            {
                return false;
            }

            amounts[type] = current - amount;
            return true;
        }
    }
}
