using System.Collections.Generic;

namespace RotaZeka.Domain.Entities
{
    public class City
    {
        public int Id { get; set; }

        public string Name { get; set; } = string.Empty;

        public string PlateCode { get; set; } = string.Empty;

        // Navigation property
        public ICollection<Place> Places { get; set; } = new List<Place>();
    }
}