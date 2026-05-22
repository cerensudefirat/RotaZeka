using Microsoft.EntityFrameworkCore;
using Microsoft.VisualBasic.FileIO;
using RotaZeka.Domain.Entities;
using RotaZeka.Domain.Enums;
using System.Globalization;

namespace RotaZeka.Infrastructure.Data.Seed
{
    public static class DbSeeder
    {
        public static async Task SeedAsync(AppDbContext context)
        {
            if (await context.Cities.AnyAsync())
                return;

            var basePath = AppContext.BaseDirectory;
            var filePath = Path.Combine(basePath, "Data", "Seed", "final_mekanlar.csv");

            if (!File.Exists(filePath))
                throw new FileNotFoundException("CSV not found", filePath);

            var cities = new Dictionary<string, City>(StringComparer.OrdinalIgnoreCase);

            // Seed sırasında oluşturulan Place'leri tutalım ki sonra Top5/Top20 setleyelim
            var allPlaces = new List<(Place place, double popularity)>();

            using var parser = new TextFieldParser(filePath);
            parser.SetDelimiters("|", ";", ",");   // sende böyleydi, kalsın
            parser.HasFieldsEnclosedInQuotes = true;
            parser.TrimWhiteSpace = true;

            int row = 0;

            while (!parser.EndOfData)
            {
                row++;
                var f = parser.ReadFields();
                if (f is null || f.Length == 0) continue;

                // Header kontrolü (row==1 yeterli)
                if (row == 1) continue;

                // ekstra güvenlik: ilk kolon "ID" ise header say
                if (f.Length > 0 && f[0].Trim().Equals("ID", StringComparison.OrdinalIgnoreCase))
                    continue;

                try
                {
                    // Beklenen kolon sayısı: en az 7
                    // 0: Id, 1: PlaceName, 2: City, 3: Category(TR), 4: Tags, 5: Lat, 6: Lng, 7: Popularity (ops)
                    if (f.Length < 7)
                        continue;

                    var placeName = f[1];
                    var cityName = f[2];
                    var categoryTr = f[3];
                    var tags = f.Length > 4 ? f[4] : "";

                    var latText = f[5].Replace(',', '.');
                    var lngText = f[6].Replace(',', '.');

                    if (!double.TryParse(latText, NumberStyles.Float, CultureInfo.InvariantCulture, out var latitude))
                        throw new FormatException($"Latitude parse failed: '{f[5]}'");

                    if (!double.TryParse(lngText, NumberStyles.Float, CultureInfo.InvariantCulture, out var longitude))
                        throw new FormatException($"Longitude parse failed: '{f[6]}'");

                    // Popularity parse (varsa)
                    double popularity = 0;
                    if (f.Length > 7)
                    {
                        var popText = (f[7] ?? "").Trim().Replace(',', '.');
                        double.TryParse(popText, NumberStyles.Float, CultureInfo.InvariantCulture, out popularity);
                    }

                    var category = MapTrCategoryToEnum(categoryTr);

                    if (!cities.TryGetValue(cityName, out var city))
                    {
                        city = new City
                        {
                            Name = cityName,
                            PlateCode = "00"
                        };
                        cities.Add(cityName, city);
                        context.Cities.Add(city);
                    }

                    var place = new Place
                    {
                        Name = placeName,
                        Latitude = latitude,
                        Longitude = longitude,
                        Category = category,
                        ShortDescription = tags,

                        // şimdilik false; aşağıda şehir bazlı setleyeceğiz
                        IsTop5 = false,
                        IsTop20 = false,

                        City = city
                    };

                    context.Places.Add(place);
                    allPlaces.Add((place, popularity));
                }
                catch (Exception ex)
                {
                    var raw = string.Join(" | ", f);
                    throw new Exception($"CSV seed error at row {row}. Raw fields: {raw}", ex);
                }
            }

            // ✅ Top5 / Top20 flag setleme (şehir bazlı)
            // Popularity varsa ona göre, yoksa eklenme sırası (list order) zaten stabil.
            foreach (var group in allPlaces.GroupBy(x => x.place.City))
            {
                var ordered = group
                    .OrderByDescending(x => x.popularity) // popularity 0 ise hepsi eşit olur
                    .ThenBy(x => x.place.Name)            // eşitlikte stabil kalsın
                    .ToList();

                for (int i = 0; i < ordered.Count; i++)
                {
                    if (i < 5) ordered[i].place.IsTop5 = true;
                    if (i < 20) ordered[i].place.IsTop20 = true;
                }
            }

            await context.SaveChangesAsync();
        }

        private static PlaceCategory MapTrCategoryToEnum(string categoryTr)
        {
            var c = (categoryTr ?? "").Trim().ToLowerInvariant();

            return c switch
            {
                "doğa" or "doga" => PlaceCategory.Doga,
                "kültür" or "kultur" => PlaceCategory.Kultur,
                "tarih" => PlaceCategory.Tarih,
                "yemek" => PlaceCategory.Yemek,
                "alışveriş" or "alisveris" => PlaceCategory.Alisveris,
                "eğlence" or "eglence" => PlaceCategory.Eglence,
                _ => PlaceCategory.Kultur
            };
        }
    }
}