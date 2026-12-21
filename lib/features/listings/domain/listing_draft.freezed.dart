// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'listing_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ListingDraft {

 String get ownerId; String get title; String get description; String get monthlyRent; String get depositMonths; String get bedrooms; String get bathrooms; String get areaSqm; String get subCity; String get neighbourhood; String get address; String get latitude; String get longitude; List<String> get amenities; List<String> get photoUrls; DateTime get updatedAt;
/// Create a copy of ListingDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListingDraftCopyWith<ListingDraft> get copyWith => _$ListingDraftCopyWithImpl<ListingDraft>(this as ListingDraft, _$identity);

  /// Serializes this ListingDraft to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ListingDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListingDraft&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.monthlyRent, _this.monthlyRent) || other.monthlyRent == _this.monthlyRent)&&(identical(other.depositMonths, _this.depositMonths) || other.depositMonths == _this.depositMonths)&&(identical(other.bedrooms, _this.bedrooms) || other.bedrooms == _this.bedrooms)&&(identical(other.bathrooms, _this.bathrooms) || other.bathrooms == _this.bathrooms)&&(identical(other.areaSqm, _this.areaSqm) || other.areaSqm == _this.areaSqm)&&(identical(other.subCity, _this.subCity) || other.subCity == _this.subCity)&&(identical(other.neighbourhood, _this.neighbourhood) || other.neighbourhood == _this.neighbourhood)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&const DeepCollectionEquality().equals(other.amenities, _this.amenities)&&const DeepCollectionEquality().equals(other.photoUrls, _this.photoUrls)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ListingDraft;
  return Object.hash(runtimeType,_this.ownerId,_this.title,_this.description,_this.monthlyRent,_this.depositMonths,_this.bedrooms,_this.bathrooms,_this.areaSqm,_this.subCity,_this.neighbourhood,_this.address,_this.latitude,_this.longitude,const DeepCollectionEquality().hash(_this.amenities),const DeepCollectionEquality().hash(_this.photoUrls),_this.updatedAt);
}

@override
String toString() {
  final _this = this as ListingDraft;
  return 'ListingDraft(ownerId: ${_this.ownerId}, title: ${_this.title}, description: ${_this.description}, monthlyRent: ${_this.monthlyRent}, depositMonths: ${_this.depositMonths}, bedrooms: ${_this.bedrooms}, bathrooms: ${_this.bathrooms}, areaSqm: ${_this.areaSqm}, subCity: ${_this.subCity}, neighbourhood: ${_this.neighbourhood}, address: ${_this.address}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, amenities: ${_this.amenities}, photoUrls: ${_this.photoUrls}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ListingDraftCopyWith<$Res>  {
  factory $ListingDraftCopyWith(ListingDraft value, $Res Function(ListingDraft) _then) = _$ListingDraftCopyWithImpl;
@useResult
$Res call({
 String ownerId, String title, String description, String monthlyRent, String depositMonths, String bedrooms, String bathrooms, String areaSqm, String subCity, String neighbourhood, String address, String latitude, String longitude, List<String> amenities, List<String> photoUrls, DateTime updatedAt
});




}
/// @nodoc
class _$ListingDraftCopyWithImpl<$Res>
    implements $ListingDraftCopyWith<$Res> {
  _$ListingDraftCopyWithImpl(this._self, this._then);

  final ListingDraft _self;
  final $Res Function(ListingDraft) _then;

/// Create a copy of ListingDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ownerId = null,Object? title = null,Object? description = null,Object? monthlyRent = null,Object? depositMonths = null,Object? bedrooms = null,Object? bathrooms = null,Object? areaSqm = null,Object? subCity = null,Object? neighbourhood = null,Object? address = null,Object? latitude = null,Object? longitude = null,Object? amenities = null,Object? photoUrls = null,Object? updatedAt = null,}) {
  return _then(ListingDraft(
ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as String,depositMonths: null == depositMonths ? _self.depositMonths : depositMonths // ignore: cast_nullable_to_non_nullable
as String,bedrooms: null == bedrooms ? _self.bedrooms : bedrooms // ignore: cast_nullable_to_non_nullable
as String,bathrooms: null == bathrooms ? _self.bathrooms : bathrooms // ignore: cast_nullable_to_non_nullable
as String,areaSqm: null == areaSqm ? _self.areaSqm : areaSqm // ignore: cast_nullable_to_non_nullable
as String,subCity: null == subCity ? _self.subCity : subCity // ignore: cast_nullable_to_non_nullable
as String,neighbourhood: null == neighbourhood ? _self.neighbourhood : neighbourhood // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as String,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as String,amenities: null == amenities ? _self.amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,photoUrls: null == photoUrls ? _self.photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ListingDraft].
extension ListingDraftPatterns on ListingDraft {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListingDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListingDraft() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListingDraft value)  $default,){
final _that = this;
switch (_that) {
case _ListingDraft():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListingDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ListingDraft() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ownerId,  String title,  String description,  String monthlyRent,  String depositMonths,  String bedrooms,  String bathrooms,  String areaSqm,  String subCity,  String neighbourhood,  String address,  String latitude,  String longitude,  List<String> amenities,  List<String> photoUrls,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListingDraft() when $default != null:
return $default(_that.ownerId,_that.title,_that.description,_that.monthlyRent,_that.depositMonths,_that.bedrooms,_that.bathrooms,_that.areaSqm,_that.subCity,_that.neighbourhood,_that.address,_that.latitude,_that.longitude,_that.amenities,_that.photoUrls,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ownerId,  String title,  String description,  String monthlyRent,  String depositMonths,  String bedrooms,  String bathrooms,  String areaSqm,  String subCity,  String neighbourhood,  String address,  String latitude,  String longitude,  List<String> amenities,  List<String> photoUrls,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _ListingDraft():
return $default(_that.ownerId,_that.title,_that.description,_that.monthlyRent,_that.depositMonths,_that.bedrooms,_that.bathrooms,_that.areaSqm,_that.subCity,_that.neighbourhood,_that.address,_that.latitude,_that.longitude,_that.amenities,_that.photoUrls,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ownerId,  String title,  String description,  String monthlyRent,  String depositMonths,  String bedrooms,  String bathrooms,  String areaSqm,  String subCity,  String neighbourhood,  String address,  String latitude,  String longitude,  List<String> amenities,  List<String> photoUrls,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _ListingDraft() when $default != null:
return $default(_that.ownerId,_that.title,_that.description,_that.monthlyRent,_that.depositMonths,_that.bedrooms,_that.bathrooms,_that.areaSqm,_that.subCity,_that.neighbourhood,_that.address,_that.latitude,_that.longitude,_that.amenities,_that.photoUrls,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListingDraft implements ListingDraft {
  const _ListingDraft({required this.ownerId, this.title = '', this.description = '', this.monthlyRent = '', this.depositMonths = '', this.bedrooms = '', this.bathrooms = '', this.areaSqm = '', this.subCity = '', this.neighbourhood = '', this.address = '', this.latitude = '', this.longitude = '',  List<String> amenities = const <String>[],  List<String> photoUrls = const <String>[], required this.updatedAt}): _amenities = amenities,_photoUrls = photoUrls;
  factory _ListingDraft.fromJson(Map<String, dynamic> json) => _$ListingDraftFromJson(json);

@override final  String ownerId;
@override@JsonKey() final  String title;
@override@JsonKey() final  String description;
@override@JsonKey() final  String monthlyRent;
@override@JsonKey() final  String depositMonths;
@override@JsonKey() final  String bedrooms;
@override@JsonKey() final  String bathrooms;
@override@JsonKey() final  String areaSqm;
@override@JsonKey() final  String subCity;
@override@JsonKey() final  String neighbourhood;
@override@JsonKey() final  String address;
@override@JsonKey() final  String latitude;
@override@JsonKey() final  String longitude;
 final  List<String> _amenities;
@override@JsonKey() List<String> get amenities {
  if (_amenities is EqualUnmodifiableListView) return _amenities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_amenities);
}

 final  List<String> _photoUrls;
@override@JsonKey() List<String> get photoUrls {
  if (_photoUrls is EqualUnmodifiableListView) return _photoUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photoUrls);
}

@override final  DateTime updatedAt;

/// Create a copy of ListingDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListingDraftCopyWith<_ListingDraft> get copyWith => __$ListingDraftCopyWithImpl<_ListingDraft>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListingDraftToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListingDraft&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.monthlyRent, monthlyRent) || other.monthlyRent == monthlyRent)&&(identical(other.depositMonths, depositMonths) || other.depositMonths == depositMonths)&&(identical(other.bedrooms, bedrooms) || other.bedrooms == bedrooms)&&(identical(other.bathrooms, bathrooms) || other.bathrooms == bathrooms)&&(identical(other.areaSqm, areaSqm) || other.areaSqm == areaSqm)&&(identical(other.subCity, subCity) || other.subCity == subCity)&&(identical(other.neighbourhood, neighbourhood) || other.neighbourhood == neighbourhood)&&(identical(other.address, address) || other.address == address)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&const DeepCollectionEquality().equals(other.amenities, _amenities)&&const DeepCollectionEquality().equals(other.photoUrls, _photoUrls)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ownerId,title,description,monthlyRent,depositMonths,bedrooms,bathrooms,areaSqm,subCity,neighbourhood,address,latitude,longitude,const DeepCollectionEquality().hash(_amenities),const DeepCollectionEquality().hash(_photoUrls),updatedAt);
}

@override
String toString() {
    return 'ListingDraft(ownerId: $ownerId, title: $title, description: $description, monthlyRent: $monthlyRent, depositMonths: $depositMonths, bedrooms: $bedrooms, bathrooms: $bathrooms, areaSqm: $areaSqm, subCity: $subCity, neighbourhood: $neighbourhood, address: $address, latitude: $latitude, longitude: $longitude, amenities: $amenities, photoUrls: $photoUrls, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ListingDraftCopyWith<$Res> implements $ListingDraftCopyWith<$Res> {
  factory _$ListingDraftCopyWith(_ListingDraft value, $Res Function(_ListingDraft) _then) = __$ListingDraftCopyWithImpl;
@override @useResult
$Res call({
 String ownerId, String title, String description, String monthlyRent, String depositMonths, String bedrooms, String bathrooms, String areaSqm, String subCity, String neighbourhood, String address, String latitude, String longitude, List<String> amenities, List<String> photoUrls, DateTime updatedAt
});




}
/// @nodoc
class __$ListingDraftCopyWithImpl<$Res>
    implements _$ListingDraftCopyWith<$Res> {
  __$ListingDraftCopyWithImpl(this._self, this._then);

  final _ListingDraft _self;
  final $Res Function(_ListingDraft) _then;

/// Create a copy of ListingDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ownerId = null,Object? title = null,Object? description = null,Object? monthlyRent = null,Object? depositMonths = null,Object? bedrooms = null,Object? bathrooms = null,Object? areaSqm = null,Object? subCity = null,Object? neighbourhood = null,Object? address = null,Object? latitude = null,Object? longitude = null,Object? amenities = null,Object? photoUrls = null,Object? updatedAt = null,}) {
  return _then(_ListingDraft(
ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as String,depositMonths: null == depositMonths ? _self.depositMonths : depositMonths // ignore: cast_nullable_to_non_nullable
as String,bedrooms: null == bedrooms ? _self.bedrooms : bedrooms // ignore: cast_nullable_to_non_nullable
as String,bathrooms: null == bathrooms ? _self.bathrooms : bathrooms // ignore: cast_nullable_to_non_nullable
as String,areaSqm: null == areaSqm ? _self.areaSqm : areaSqm // ignore: cast_nullable_to_non_nullable
as String,subCity: null == subCity ? _self.subCity : subCity // ignore: cast_nullable_to_non_nullable
as String,neighbourhood: null == neighbourhood ? _self.neighbourhood : neighbourhood // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as String,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as String,amenities: null == amenities ? _self._amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,photoUrls: null == photoUrls ? _self._photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
