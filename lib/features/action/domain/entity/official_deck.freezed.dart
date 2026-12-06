// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'official_deck.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OfficialDeck {

 String get id;/// 已按当前语言取好的名字。
 String get name;/// 官方卡 id,有序,允许重复。
 List<String> get cardIds;/// true = 推给新用户(清单里第一副为 true 的是新用户的默认手牌)。
 bool get seed;
/// Create a copy of OfficialDeck
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OfficialDeckCopyWith<OfficialDeck> get copyWith => _$OfficialDeckCopyWithImpl<OfficialDeck>(this as OfficialDeck, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OfficialDeck&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.cardIds, cardIds)&&(identical(other.seed, seed) || other.seed == seed));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(cardIds),seed);

@override
String toString() {
  return 'OfficialDeck(id: $id, name: $name, cardIds: $cardIds, seed: $seed)';
}


}

/// @nodoc
abstract mixin class $OfficialDeckCopyWith<$Res>  {
  factory $OfficialDeckCopyWith(OfficialDeck value, $Res Function(OfficialDeck) _then) = _$OfficialDeckCopyWithImpl;
@useResult
$Res call({
 String id, String name, List<String> cardIds, bool seed
});




}
/// @nodoc
class _$OfficialDeckCopyWithImpl<$Res>
    implements $OfficialDeckCopyWith<$Res> {
  _$OfficialDeckCopyWithImpl(this._self, this._then);

  final OfficialDeck _self;
  final $Res Function(OfficialDeck) _then;

/// Create a copy of OfficialDeck
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? cardIds = null,Object? seed = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,cardIds: null == cardIds ? _self.cardIds : cardIds // ignore: cast_nullable_to_non_nullable
as List<String>,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OfficialDeck].
extension OfficialDeckPatterns on OfficialDeck {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OfficialDeck value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OfficialDeck() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OfficialDeck value)  $default,){
final _that = this;
switch (_that) {
case _OfficialDeck():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OfficialDeck value)?  $default,){
final _that = this;
switch (_that) {
case _OfficialDeck() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  List<String> cardIds,  bool seed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OfficialDeck() when $default != null:
return $default(_that.id,_that.name,_that.cardIds,_that.seed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  List<String> cardIds,  bool seed)  $default,) {final _that = this;
switch (_that) {
case _OfficialDeck():
return $default(_that.id,_that.name,_that.cardIds,_that.seed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  List<String> cardIds,  bool seed)?  $default,) {final _that = this;
switch (_that) {
case _OfficialDeck() when $default != null:
return $default(_that.id,_that.name,_that.cardIds,_that.seed);case _:
  return null;

}
}

}

/// @nodoc


class _OfficialDeck implements OfficialDeck {
  const _OfficialDeck({required this.id, required this.name, required final  List<String> cardIds, required this.seed}): _cardIds = cardIds;
  

@override final  String id;
/// 已按当前语言取好的名字。
@override final  String name;
/// 官方卡 id,有序,允许重复。
 final  List<String> _cardIds;
/// 官方卡 id,有序,允许重复。
@override List<String> get cardIds {
  if (_cardIds is EqualUnmodifiableListView) return _cardIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cardIds);
}

/// true = 推给新用户(清单里第一副为 true 的是新用户的默认手牌)。
@override final  bool seed;

/// Create a copy of OfficialDeck
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OfficialDeckCopyWith<_OfficialDeck> get copyWith => __$OfficialDeckCopyWithImpl<_OfficialDeck>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OfficialDeck&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other._cardIds, _cardIds)&&(identical(other.seed, seed) || other.seed == seed));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_cardIds),seed);

@override
String toString() {
  return 'OfficialDeck(id: $id, name: $name, cardIds: $cardIds, seed: $seed)';
}


}

/// @nodoc
abstract mixin class _$OfficialDeckCopyWith<$Res> implements $OfficialDeckCopyWith<$Res> {
  factory _$OfficialDeckCopyWith(_OfficialDeck value, $Res Function(_OfficialDeck) _then) = __$OfficialDeckCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, List<String> cardIds, bool seed
});




}
/// @nodoc
class __$OfficialDeckCopyWithImpl<$Res>
    implements _$OfficialDeckCopyWith<$Res> {
  __$OfficialDeckCopyWithImpl(this._self, this._then);

  final _OfficialDeck _self;
  final $Res Function(_OfficialDeck) _then;

/// Create a copy of OfficialDeck
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? cardIds = null,Object? seed = null,}) {
  return _then(_OfficialDeck(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,cardIds: null == cardIds ? _self._cardIds : cardIds // ignore: cast_nullable_to_non_nullable
as List<String>,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
