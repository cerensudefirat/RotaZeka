using RotaZeka.Domain.Enums;

namespace RotaZeka.Domain.Entities
{
    public class Place
    {
        public int Id { get; set; }

        public string Name { get; set; } = string.Empty;

        public string ShortDescription { get; set; } = string.Empty;

        public double Latitude { get; set; }

        public double Longitude { get; set; }

        public bool IsTop5 { get; set; }

        public bool IsTop20 { get; set; }

        public PlaceCategory Category { get; set; }

        // Foreign key
        public int CityId { get; set; }

        // Navigation property
        public City City { get; set; } = null!;
    }
}