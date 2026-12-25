// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProductDraft {

 String get sku; String get name; String get description; int get priceMinor; int get reorderLevel; int? get categoryId; String? get barcode; int get openingStock;
/// Create a copy of ProductDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductDraftCopyWith<ProductDraft> get copyWith => _$ProductDraftCopyWithImpl<ProductDraft>(this as ProductDraft, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductDraft&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.priceMinor, priceMinor) || other.priceMinor == priceMinor)&&(identical(other.reorderLevel, reorderLevel) || other.reorderLevel == reorderLevel)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.barcode, barcode) || other.barcode == barcode)&&(identical(other.openingStock, openingStock) || other.openingStock == openingStock));
}


@override
int get hashCode => Object.hash(runtimeType,sku,name,description,priceMinor,reorderLevel,categoryId,barcode,openingStock);

@override
String toString() {
  return 'ProductDraft(sku: $sku, name: $name, description: $description, priceMinor: $priceMinor, reorderLevel: $reorderLevel, categoryId: $categoryId, barcode: $barcode, openingStock: $openingStock)';
}


}

/// @nodoc
abstract mixin class $ProductDraftCopyWith<$Res>  {
  factory $ProductDraftCopyWith(ProductDraft value, $Res Function(ProductDraft) _then) = _$ProductDraftCopyWithImpl;
@useResult
$Res call({
 String sku, String name, String description, int priceMinor, int reorderLevel, int? categoryId, String? barcode, int openingStock
});




}
/// @nodoc
class _$ProductDraftCopyWithImpl<$Res>
    implements $ProductDraftCopyWith<$Res> {
  _$ProductDraftCopyWithImpl(this._self, this._then);

  final ProductDraft _self;
  final $Res Function(ProductDraft) _then;

/// Create a copy of ProductDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sku = null,Object? name = null,Object? description = null,Object? priceMinor = null,Object? reorderLevel = null,Object? categoryId = freezed,Object? barcode = freezed,Object? openingStock = null,}) {
  return _then(ProductDraft(
sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,priceMinor: null == priceMinor ? _self.priceMinor : priceMinor // ignore: cast_nullable_to_non_nullable
as int,reorderLevel: null == reorderLevel ? _self.reorderLevel : reorderLevel // ignore: cast_nullable_to_non_nullable
as int,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,openingStock: null == openingStock ? _self.openingStock : openingStock // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductDraft].
extension ProductDraftPatterns on ProductDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductDraft value)  $default,){
final _that = this;
switch (_that) {
case _ProductDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ProductDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sku,  String name,  String description,  int priceMinor,  int reorderLevel,  int? categoryId,  String? barcode,  int openingStock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductDraft() when $default != null:
return $default(_that.sku,_that.name,_that.description,_that.priceMinor,_that.reorderLevel,_that.categoryId,_that.barcode,_that.openingStock);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sku,  String name,  String description,  int priceMinor,  int reorderLevel,  int? categoryId,  String? barcode,  int openingStock)  $default,) {final _that = this;
switch (_that) {
case _ProductDraft():
return $default(_that.sku,_that.name,_that.description,_that.priceMinor,_that.reorderLevel,_that.categoryId,_that.barcode,_that.openingStock);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sku,  String name,  String description,  int priceMinor,  int reorderLevel,  int? categoryId,  String? barcode,  int openingStock)?  $default,) {final _that = this;
switch (_that) {
case _ProductDraft() when $default != null:
return $default(_that.sku,_that.name,_that.description,_that.priceMinor,_that.reorderLevel,_that.categoryId,_that.barcode,_that.openingStock);case _:
  return null;

}
}

}

/// @nodoc


class _ProductDraft implements ProductDraft {
  const _ProductDraft({required this.sku, required this.name, required this.description, required this.priceMinor, required this.reorderLevel, this.categoryId, this.barcode, this.openingStock = 0});
  

@override final  String sku;
@override final  String name;
@override final  String description;
@override final  int priceMinor;
@override final  int reorderLevel;
@override final  int? categoryId;
@override final  String? barcode;
@override@JsonKey() final  int openingStock;

/// Create a copy of ProductDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductDraftCopyWith<_ProductDraft> get copyWith => __$ProductDraftCopyWithImpl<_ProductDraft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductDraft&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.priceMinor, priceMinor) || other.priceMinor == priceMinor)&&(identical(other.reorderLevel, reorderLevel) || other.reorderLevel == reorderLevel)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.barcode, barcode) || other.barcode == barcode)&&(identical(other.openingStock, openingStock) || other.openingStock == openingStock));
}


@override
int get hashCode => Object.hash(runtimeType,sku,name,description,priceMinor,reorderLevel,categoryId,barcode,openingStock);

@override
String toString() {
  return 'ProductDraft(sku: $sku, name: $name, description: $description, priceMinor: $priceMinor, reorderLevel: $reorderLevel, categoryId: $categoryId, barcode: $barcode, openingStock: $openingStock)';
}


}

/// @nodoc
abstract mixin class _$ProductDraftCopyWith<$Res> implements $ProductDraftCopyWith<$Res> {
  factory _$ProductDraftCopyWith(_ProductDraft value, $Res Function(_ProductDraft) _then) = __$ProductDraftCopyWithImpl;
@override @useResult
$Res call({
 String sku, String name, String description, int priceMinor, int reorderLevel, int? categoryId, String? barcode, int openingStock
});




}
/// @nodoc
class __$ProductDraftCopyWithImpl<$Res>
    implements _$ProductDraftCopyWith<$Res> {
  __$ProductDraftCopyWithImpl(this._self, this._then);

  final _ProductDraft _self;
  final $Res Function(_ProductDraft) _then;

/// Create a copy of ProductDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sku = null,Object? name = null,Object? description = null,Object? priceMinor = null,Object? reorderLevel = null,Object? categoryId = freezed,Object? barcode = freezed,Object? openingStock = null,}) {
  return _then(_ProductDraft(
sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,priceMinor: null == priceMinor ? _self.priceMinor : priceMinor // ignore: cast_nullable_to_non_nullable
as int,reorderLevel: null == reorderLevel ? _self.reorderLevel : reorderLevel // ignore: cast_nullable_to_non_nullable
as int,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,openingStock: null == openingStock ? _self.openingStock : openingStock // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
