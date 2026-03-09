import 'dart:convert';
import 'package:squreinfotech_test/core/utils/AppStrings.dart';

PeopleModel peopleModelFromJson(String str) =>
    PeopleModel.fromJson(json.decode(str));

String peopleModelToJson(PeopleModel data) => json.encode(data.toJson());

class PeopleModel {
  final int count;
  final String? next;
  final String? previous;
  final List<Result> results;

  const PeopleModel({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory PeopleModel.fromJson(Map<String, dynamic> json) => PeopleModel(
        count: json["count"] ?? 0,
        next: json["next"],
        previous: json["previous"],
        results: List<Result>.from(
          (json["results"] as List? ?? []).map((x) => Result.fromJson(x)),
        ),
      );

  Map<String, dynamic> toJson() => {
        "count": count,
        "next": next,
        "previous": previous,
        "results": List<dynamic>.from(results.map((x) => x.toJson())),
      };
}

class Result {
  final String name;
  final String height;
  final String mass;
  final String hairColor;
  final String skinColor;
  final String eyeColor;
  final String birthYear;
  final String gender;
  final String homeworld;
  final List<String> films;
  final List<String> species;
  final List<String> vehicles;
  final List<String> starships;
  final DateTime created;
  final DateTime edited;
  final String url;

  const Result({
    required this.name,
    required this.height,
    required this.mass,
    required this.hairColor,
    required this.skinColor,
    required this.eyeColor,
    required this.birthYear,
    required this.gender,
    required this.homeworld,
    required this.films,
    required this.species,
    required this.vehicles,
    required this.starships,
    required this.created,
    required this.edited,
    required this.url,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
        name: json["name"] ?? AppStrings.unknownValue,
        height: json["height"] ?? AppStrings.unknownValue,
        mass: json["mass"] ?? AppStrings.unknownValue,
        hairColor: json["hair_color"] ?? AppStrings.unknownValue,
        skinColor: json["skin_color"] ?? AppStrings.unknownValue,
        eyeColor: json["eye_color"] ?? AppStrings.unknownValue,
        birthYear: json["birth_year"] ?? AppStrings.unknownValue,
        gender: json["gender"] ?? AppStrings.unknownValue,
        homeworld: json["homeworld"] ?? '',
        films: List<String>.from(
            (json["films"] as List? ?? []).map((x) => x.toString())),
        species: List<String>.from(
            (json["species"] as List? ?? []).map((x) => x.toString())),
        vehicles: List<String>.from(
            (json["vehicles"] as List? ?? []).map((x) => x.toString())),
        starships: List<String>.from(
            (json["starships"] as List? ?? []).map((x) => x.toString())),
        created: DateTime.tryParse(json["created"] ?? '') ?? DateTime.now(),
        edited: DateTime.tryParse(json["edited"] ?? '') ?? DateTime.now(),
        url: json["url"] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "height": height,
        "mass": mass,
        "hair_color": hairColor,
        "skin_color": skinColor,
        "eye_color": eyeColor,
        "birth_year": birthYear,
        "gender": gender,
        "homeworld": homeworld,
        "films": List<dynamic>.from(films.map((x) => x)),
        "species": List<dynamic>.from(species.map((x) => x)),
        "vehicles": List<dynamic>.from(vehicles.map((x) => x)),
        "starships": List<dynamic>.from(starships.map((x) => x)),
        "created": created.toIso8601String(),
        "edited": edited.toIso8601String(),
        "url": url,
      };

  String get heightInMeters {
    final cm = double.tryParse(height);
    if (cm == null) return height;
    return '${(cm / 100).toStringAsFixed(2)}${AppStrings.mSuffix}';
  }

  String get massInKg {
    if (mass == AppStrings.unknownValue) return mass;
    return '$mass${AppStrings.kgSuffix}';
  }

  String get formattedCreatedDate {
    final day = created.day.toString().padLeft(2, '0');
    final month = created.month.toString().padLeft(2, '0');
    final year = created.year.toString();
    return '$day-$month-$year';
  }

  int get filmCount => films.length;

  String get avatarInitial =>
      name.isNotEmpty ? name[0].toUpperCase() : '?';
}
