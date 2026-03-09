class APIServices {
  static const String baseURL        = 'https://swapi.dev/api';
  static const String getPeopleURL   = '$baseURL/people/';

  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
}