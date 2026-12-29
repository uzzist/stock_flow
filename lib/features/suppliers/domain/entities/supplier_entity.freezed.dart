// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'supplier_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SupplierEntity {

 int get id; String get name; String? get contactName; String? get email; String? get phone;
/// Create a copy of SupplierEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplierEntityCopyWith<SupplierEntity> get copyWith => _$SupplierEntityCopyWithImpl<SupplierEntity>(this as SupplierEntity, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplierEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.contactName, contactName) || other.contactName == contactName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,contactName,email,phone);

@override
String toString() {
  return 'SupplierEntity(id: $id, name: $name, contactName: $contactName, email: $email, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $SupplierEntityCopyWith<$Res>  {
  factory $SupplierEntityCopyWith(SupplierEntity value, $Res Function(SupplierEntity) _then) = _$SupplierEntityCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? contactName, String? email, String? phone
});




}
/// @nodoc
class _$SupplierEntityCopyWithImpl<$Res>
    implements $SupplierEntityCopyWith<$Res> {
  _$SupplierEntityCopyWithImpl(this._self, this._then);

  final SupplierEntity _self;
  final $Res Function(SupplierEntity) _then;

/// Create a copy of SupplierEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? contactName = freezed,Object? email = freezed,Object? phone = freezed,}) {
  return _then(SupplierEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,contactName: freezed == contactName ? _self.contactName : contactName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplierEntity].
extension SupplierEntityPatterns on SupplierEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplierEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplierEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplierEntity value)  $default,){
final _that = this;
switch (_that) {
case _SupplierEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplierEntity value)?  $default,){
final _that = this;
switch (_that) {
case _SupplierEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? contactName,  String? email,  String? phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplierEntity() when $default != null:
return $default(_that.id,_that.name,_that.contactName,_that.email,_that.phone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? contactName,  String? email,  String? phone)  $default,) {final _that = this;
switch (_that) {
case _SupplierEntity():
return $default(_that.id,_that.name,_that.contactName,_that.email,_that.phone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? contactName,  String? email,  String? phone)?  $default,) {final _that = this;
switch (_that) {
case _SupplierEntity() when $default != null:
return $default(_that.id,_that.name,_that.contactName,_that.email,_that.phone);case _:
  return null;

}
}

}

/// @nodoc


class _SupplierEntity implements SupplierEntity {
  const _SupplierEntity({required this.id, required this.name, this.contactName, this.email, this.phone});
  

@override final  int id;
@override final  String name;
@override final  String? contactName;
@override final  String? email;
@override final  String? phone;

/// Create a copy of SupplierEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplierEntityCopyWith<_SupplierEntity> get copyWith => __$SupplierEntityCopyWithImpl<_SupplierEntity>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplierEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.contactName, contactName) || other.contactName == contactName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,contactName,email,phone);

@override
String toString() {
  return 'SupplierEntity(id: $id, name: $name, contactName: $contactName, email: $email, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$SupplierEntityCopyWith<$Res> implements $SupplierEntityCopyWith<$Res> {
  factory _$SupplierEntityCopyWith(_SupplierEntity value, $Res Function(_SupplierEntity) _then) = __$SupplierEntityCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? contactName, String? email, String? phone
});




}
/// @nodoc
class __$SupplierEntityCopyWithImpl<$Res>
    implements _$SupplierEntityCopyWith<$Res> {
  __$SupplierEntityCopyWithImpl(this._self, this._then);

  final _SupplierEntity _self;
  final $Res Function(_SupplierEntity) _then;

/// Create a copy of SupplierEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? contactName = freezed,Object? email = freezed,Object? phone = freezed,}) {
  return _then(_SupplierEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,contactName: freezed == contactName ? _self.contactName : contactName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
