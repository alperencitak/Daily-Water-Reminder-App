import '../content/bilingual.dart';
import 'models.dart';

/// A city the weather can be asked for. Coordinates are rounded to 11 km.
class Place {
  const Place(this.name, this.lat, this.lon);

  final Bi name;
  final double lat;
  final double lon;

  /// Written to storage.
  String get id => name.en;

  static Place? of(String? id) => places.where((p) => p.id == id).firstOrNull;
}

/// Every province of Türkiye and the large cities elsewhere.
const places = [
  Place(Bi('Adana', 'Adana'), 37.0, 35.3),
  Place(Bi('Adıyaman', 'Adıyaman'), 37.8, 38.3),
  Place(Bi('Afyonkarahisar', 'Afyonkarahisar'), 38.8, 30.5),
  Place(Bi('Ağrı', 'Ağrı'), 39.7, 43.1),
  Place(Bi('Aksaray', 'Aksaray'), 38.4, 34.0),
  Place(Bi('Amasya', 'Amasya'), 40.7, 35.8),
  Place(Bi('Ankara', 'Ankara'), 39.9, 32.9),
  Place(Bi('Antalya', 'Antalya'), 36.9, 30.7),
  Place(Bi('Ardahan', 'Ardahan'), 41.1, 42.7),
  Place(Bi('Artvin', 'Artvin'), 41.2, 41.8),
  Place(Bi('Aydın', 'Aydın'), 37.8, 27.8),
  Place(Bi('Balıkesir', 'Balıkesir'), 39.6, 27.9),
  Place(Bi('Bartın', 'Bartın'), 41.6, 32.3),
  Place(Bi('Batman', 'Batman'), 37.9, 41.1),
  Place(Bi('Bayburt', 'Bayburt'), 40.3, 40.2),
  Place(Bi('Bilecik', 'Bilecik'), 40.1, 30.0),
  Place(Bi('Bingöl', 'Bingöl'), 38.9, 40.5),
  Place(Bi('Bitlis', 'Bitlis'), 38.4, 42.1),
  Place(Bi('Bolu', 'Bolu'), 40.7, 31.6),
  Place(Bi('Burdur', 'Burdur'), 37.7, 30.3),
  Place(Bi('Bursa', 'Bursa'), 40.2, 29.1),
  Place(Bi('Çanakkale', 'Çanakkale'), 40.1, 26.4),
  Place(Bi('Çankırı', 'Çankırı'), 40.6, 33.6),
  Place(Bi('Çorum', 'Çorum'), 40.5, 35.0),
  Place(Bi('Denizli', 'Denizli'), 37.8, 29.1),
  Place(Bi('Diyarbakır', 'Diyarbakır'), 37.9, 40.2),
  Place(Bi('Düzce', 'Düzce'), 40.8, 31.2),
  Place(Bi('Edirne', 'Edirne'), 41.7, 26.6),
  Place(Bi('Elazığ', 'Elazığ'), 38.7, 39.2),
  Place(Bi('Erzincan', 'Erzincan'), 39.8, 39.5),
  Place(Bi('Erzurum', 'Erzurum'), 39.9, 41.3),
  Place(Bi('Eskişehir', 'Eskişehir'), 39.8, 30.5),
  Place(Bi('Gaziantep', 'Gaziantep'), 37.1, 37.4),
  Place(Bi('Giresun', 'Giresun'), 40.9, 38.4),
  Place(Bi('Gümüşhane', 'Gümüşhane'), 40.5, 39.5),
  Place(Bi('Hakkari', 'Hakkari'), 37.6, 43.7),
  Place(Bi('Hatay', 'Hatay'), 36.2, 36.2),
  Place(Bi('Iğdır', 'Iğdır'), 39.9, 44.0),
  Place(Bi('Isparta', 'Isparta'), 37.8, 30.6),
  Place(Bi('İstanbul', 'İstanbul'), 41.0, 29.0),
  Place(Bi('İzmir', 'İzmir'), 38.4, 27.1),
  Place(Bi('Kahramanmaraş', 'Kahramanmaraş'), 37.6, 36.9),
  Place(Bi('Karabük', 'Karabük'), 41.2, 32.6),
  Place(Bi('Karaman', 'Karaman'), 37.2, 33.2),
  Place(Bi('Kars', 'Kars'), 40.6, 43.1),
  Place(Bi('Kastamonu', 'Kastamonu'), 41.4, 33.8),
  Place(Bi('Kayseri', 'Kayseri'), 38.7, 35.5),
  Place(Bi('Kırıkkale', 'Kırıkkale'), 39.8, 33.5),
  Place(Bi('Kırklareli', 'Kırklareli'), 41.7, 27.2),
  Place(Bi('Kırşehir', 'Kırşehir'), 39.1, 34.2),
  Place(Bi('Kilis', 'Kilis'), 36.7, 37.1),
  Place(Bi('Kocaeli', 'Kocaeli'), 40.8, 29.9),
  Place(Bi('Konya', 'Konya'), 37.9, 32.5),
  Place(Bi('Kütahya', 'Kütahya'), 39.4, 30.0),
  Place(Bi('Malatya', 'Malatya'), 38.4, 38.3),
  Place(Bi('Manisa', 'Manisa'), 38.6, 27.4),
  Place(Bi('Mardin', 'Mardin'), 37.3, 40.7),
  Place(Bi('Mersin', 'Mersin'), 36.8, 34.6),
  Place(Bi('Muğla', 'Muğla'), 37.2, 28.4),
  Place(Bi('Muş', 'Muş'), 38.7, 41.5),
  Place(Bi('Nevşehir', 'Nevşehir'), 38.6, 34.7),
  Place(Bi('Niğde', 'Niğde'), 38.0, 34.7),
  Place(Bi('Ordu', 'Ordu'), 41.0, 37.9),
  Place(Bi('Osmaniye', 'Osmaniye'), 37.1, 36.2),
  Place(Bi('Rize', 'Rize'), 41.0, 40.5),
  Place(Bi('Sakarya', 'Sakarya'), 40.8, 30.4),
  Place(Bi('Samsun', 'Samsun'), 41.3, 36.3),
  Place(Bi('Siirt', 'Siirt'), 37.9, 41.9),
  Place(Bi('Sinop', 'Sinop'), 42.0, 35.2),
  Place(Bi('Sivas', 'Sivas'), 39.7, 37.0),
  Place(Bi('Şanlıurfa', 'Şanlıurfa'), 37.2, 38.8),
  Place(Bi('Şırnak', 'Şırnak'), 37.5, 42.5),
  Place(Bi('Tekirdağ', 'Tekirdağ'), 41.0, 27.5),
  Place(Bi('Tokat', 'Tokat'), 40.3, 36.6),
  Place(Bi('Trabzon', 'Trabzon'), 41.0, 39.7),
  Place(Bi('Tunceli', 'Tunceli'), 39.1, 39.5),
  Place(Bi('Uşak', 'Uşak'), 38.7, 29.4),
  Place(Bi('Van', 'Van'), 38.5, 43.4),
  Place(Bi('Yalova', 'Yalova'), 40.7, 29.3),
  Place(Bi('Yozgat', 'Yozgat'), 39.8, 34.8),
  Place(Bi('Zonguldak', 'Zonguldak'), 41.5, 31.8),
  Place(Bi('Amsterdam', 'Amsterdam'), 52.4, 4.9),
  Place(Bi('Athens', 'Atina'), 38.0, 23.7),
  Place(Bi('Baku', 'Bakü'), 40.4, 49.9),
  Place(Bi('Bangkok', 'Bangkok'), 13.8, 100.5),
  Place(Bi('Barcelona', 'Barselona'), 41.4, 2.2),
  Place(Bi('Beijing', 'Pekin'), 39.9, 116.4),
  Place(Bi('Belgrade', 'Belgrad'), 44.8, 20.5),
  Place(Bi('Berlin', 'Berlin'), 52.5, 13.4),
  Place(Bi('Brussels', 'Brüksel'), 50.8, 4.4),
  Place(Bi('Bucharest', 'Bükreş'), 44.4, 26.1),
  Place(Bi('Buenos Aires', 'Buenos Aires'), -34.6, -58.4),
  Place(Bi('Cairo', 'Kahire'), 30.0, 31.2),
  Place(Bi('Cape Town', 'Cape Town'), -33.9, 18.4),
  Place(Bi('Chicago', 'Chicago'), 41.9, -87.6),
  Place(Bi('Copenhagen', 'Kopenhag'), 55.7, 12.6),
  Place(Bi('Delhi', 'Delhi'), 28.6, 77.2),
  Place(Bi('Dubai', 'Dubai'), 25.2, 55.3),
  Place(Bi('Dublin', 'Dublin'), 53.3, -6.3),
  Place(Bi('Frankfurt', 'Frankfurt'), 50.1, 8.7),
  Place(Bi('Hamburg', 'Hamburg'), 53.6, 10.0),
  Place(Bi('Jakarta', 'Cakarta'), -6.2, 106.8),
  Place(Bi('Kyiv', 'Kiev'), 50.5, 30.5),
  Place(Bi('Cologne', 'Köln'), 50.9, 7.0),
  Place(Bi('Lisbon', 'Lizbon'), 38.7, -9.1),
  Place(Bi('London', 'Londra'), 51.5, -0.1),
  Place(Bi('Los Angeles', 'Los Angeles'), 34.1, -118.2),
  Place(Bi('Madrid', 'Madrid'), 40.4, -3.7),
  Place(Bi('Manila', 'Manila'), 14.6, 121.0),
  Place(Bi('Mexico City', 'Mexico City'), 19.4, -99.1),
  Place(Bi('Miami', 'Miami'), 25.8, -80.2),
  Place(Bi('Milan', 'Milano'), 45.5, 9.2),
  Place(Bi('Mumbai', 'Mumbai'), 19.1, 72.9),
  Place(Bi('Munich', 'Münih'), 48.1, 11.6),
  Place(Bi('New York', 'New York'), 40.7, -74.0),
  Place(Bi('Nicosia', 'Lefkoşa'), 35.2, 33.4),
  Place(Bi('Oslo', 'Oslo'), 59.9, 10.8),
  Place(Bi('Paris', 'Paris'), 48.9, 2.4),
  Place(Bi('Prague', 'Prag'), 50.1, 14.4),
  Place(Bi('Riyadh', 'Riyad'), 24.7, 46.7),
  Place(Bi('Rome', 'Roma'), 41.9, 12.5),
  Place(Bi('San Francisco', 'San Francisco'), 37.8, -122.4),
  Place(Bi('São Paulo', 'São Paulo'), -23.6, -46.6),
  Place(Bi('Seoul', 'Seul'), 37.6, 127.0),
  Place(Bi('Singapore', 'Singapur'), 1.4, 103.8),
  Place(Bi('Sofia', 'Sofya'), 42.7, 23.3),
  Place(Bi('Stockholm', 'Stokholm'), 59.3, 18.1),
  Place(Bi('Sydney', 'Sidney'), -33.9, 151.2),
  Place(Bi('Tashkent', 'Taşkent'), 41.3, 69.2),
  Place(Bi('Tbilisi', 'Tiflis'), 41.7, 44.8),
  Place(Bi('Tokyo', 'Tokyo'), 35.7, 139.7),
  Place(Bi('Toronto', 'Toronto'), 43.7, -79.4),
  Place(Bi('Vienna', 'Viyana'), 48.2, 16.4),
  Place(Bi('Warsaw', 'Varşova'), 52.2, 21.0),
  Place(Bi('Zurich', 'Zürih'), 47.4, 8.5),
];

/// The temperatures of one day.
class Forecast {
  const Forecast({
    required this.date,
    required this.maxCelsius,
    required this.fetchedAt,
  });

  factory Forecast.fromStorage(Map<String, dynamic> json) {
    final at = DateTime.fromMillisecondsSinceEpoch(json['at'] as int);
    return Forecast(
      date: dateOnly(at),
      maxCelsius: (json['max'] as num).toDouble(),
      fetchedAt: at,
    );
  }

  Map<String, Object> toJson() => {
    'at': fetchedAt.millisecondsSinceEpoch,
    'max': maxCelsius,
  };

  /// This one, or the warmer reading of [earlier] the same day.
  Forecast atLeast(Forecast? earlier) =>
      earlier == null || earlier.date != date || earlier.maxCelsius < maxCelsius
      ? this
      : Forecast(
          date: date,
          maxCelsius: earlier.maxCelsius,
          fetchedAt: fetchedAt,
        );

  final DateTime date;
  final double maxCelsius;
  final DateTime fetchedAt;
}
