import 'dart:convert';
import 'package:http/http.dart' as http;

Future<List<Map<String, dynamic>>> fetchHospitalsFromOSM(
  double lat,
  double lon,
) async {
  final String overpassUrl = 'https://overpass-api.de/api/interpreter';
  final String query =
      '''
  [out:json];
  (
    node["amenity"="hospital"](around:2000,$lat,$lon);
    way["amenity"="hospital"](around:2000,$lat,$lon);
    relation["amenity"="hospital"](around:2000,$lat,$lon);
  );
  out center;
  ''';

  final response = await http.post(
    Uri.parse(overpassUrl),
    body: {'data': query},
  );

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final elements = data['elements'];
    return elements.map<Map<String, dynamic>>((element) {
      return {
        'name': element['tags']?['name'] ?? 'Unnamed Hospital',
        'lat': element['lat'] ?? element['center']?['lat'],
        'lon': element['lon'] ?? element['center']?['lon'],
        'image':
            'https://cdn-icons-png.flaticon.com/512/2965/2965567.png', // Dummy hospital icon
      };
    }).toList();
  } else {
    throw Exception('Failed to fetch hospitals');
  }
}
