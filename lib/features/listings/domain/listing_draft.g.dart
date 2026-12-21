// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'listing_draft.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ListingDraft _$ListingDraftFromJson(
  Map<String, dynamic> json,
) => _ListingDraft(
  ownerId: json['ownerId'] as String,
  title: json['title'] as String? ?? '',
  description: json['description'] as String? ?? '',
  monthlyRent: json['monthlyRent'] as String? ?? '',
  depositMonths: json['depositMonths'] as String? ?? '',
  bedrooms: json['bedrooms'] as String? ?? '',
  bathrooms: json['bathrooms'] as String? ?? '',
  areaSqm: json['areaSqm'] as String? ?? '',
  subCity: json['subCity'] as String? ?? '',
  neighbourhood: json['neighbourhood'] as String? ?? '',
  address: json['address'] as String? ?? '',
  latitude: json['latitude'] as String? ?? '',
  longitude: json['longitude'] as String? ?? '',
  amenities:
      (json['amenities'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  photoUrls:
      (json['photoUrls'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$ListingDraftToJson(_ListingDraft instance) =>
    <String, dynamic>{
      'ownerId': instance.ownerId,
      'title': instance.title,
      'description': instance.description,
      'monthlyRent': instance.monthlyRent,
      'depositMonths': instance.depositMonths,
      'bedrooms': instance.bedrooms,
      'bathrooms': instance.bathrooms,
      'areaSqm': instance.areaSqm,
      'subCity': instance.subCity,
      'neighbourhood': instance.neighbourhood,
      'address': instance.address,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'amenities': instance.amenities,
      'photoUrls': instance.photoUrls,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
