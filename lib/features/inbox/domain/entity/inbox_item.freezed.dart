// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'inbox_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InboxItem {

 String get id; String get type;/// 谁做的。不存昵称:显示时现读对方资料。
 String get fromUid; String get roomId;/// 加油:被加油的人那张卡的 sessionId;跟做:跟做的人自己这张卡的 sessionId。
 String get sessionId;/// 加油的表情键(见 `CheerEmojis`)。
 String? get emoji;/// 那张卡的名字(发出的人看到的写法)。
 String? get cardName;/// 小礼物的键(见 `GiftKeys`)。
 String? get giftKey;/// 服务端时间;本机刚写、还没确认时为 null。
 DateTime? get createdAt;
/// Create a copy of InboxItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxItemCopyWith<InboxItem> get copyWith => _$InboxItemCopyWithImpl<InboxItem>(this as InboxItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxItem&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.fromUid, fromUid) || other.fromUid == fromUid)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.cardName, cardName) || other.cardName == cardName)&&(identical(other.giftKey, giftKey) || other.giftKey == giftKey)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,type,fromUid,roomId,sessionId,emoji,cardName,giftKey,createdAt);

@override
String toString() {
  return 'InboxItem(id: $id, type: $type, fromUid: $fromUid, roomId: $roomId, sessionId: $sessionId, emoji: $emoji, cardName: $cardName, giftKey: $giftKey, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $InboxItemCopyWith<$Res>  {
  factory $InboxItemCopyWith(InboxItem value, $Res Function(InboxItem) _then) = _$InboxItemCopyWithImpl;
@useResult
$Res call({
 String id, String type, String fromUid, String roomId, String sessionId, String? emoji, String? cardName, String? giftKey, DateTime? createdAt
});




}
/// @nodoc
class _$InboxItemCopyWithImpl<$Res>
    implements $InboxItemCopyWith<$Res> {
  _$InboxItemCopyWithImpl(this._self, this._then);

  final InboxItem _self;
  final $Res Function(InboxItem) _then;

/// Create a copy of InboxItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? fromUid = null,Object? roomId = null,Object? sessionId = null,Object? emoji = freezed,Object? cardName = freezed,Object? giftKey = freezed,Object? createdAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,fromUid: null == fromUid ? _self.fromUid : fromUid // ignore: cast_nullable_to_non_nullable
as String,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,cardName: freezed == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String?,giftKey: freezed == giftKey ? _self.giftKey : giftKey // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [InboxItem].
extension InboxItemPatterns on InboxItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InboxItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InboxItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InboxItem value)  $default,){
final _that = this;
switch (_that) {
case _InboxItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InboxItem value)?  $default,){
final _that = this;
switch (_that) {
case _InboxItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String fromUid,  String roomId,  String sessionId,  String? emoji,  String? cardName,  String? giftKey,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InboxItem() when $default != null:
return $default(_that.id,_that.type,_that.fromUid,_that.roomId,_that.sessionId,_that.emoji,_that.cardName,_that.giftKey,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String fromUid,  String roomId,  String sessionId,  String? emoji,  String? cardName,  String? giftKey,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _InboxItem():
return $default(_that.id,_that.type,_that.fromUid,_that.roomId,_that.sessionId,_that.emoji,_that.cardName,_that.giftKey,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String fromUid,  String roomId,  String sessionId,  String? emoji,  String? cardName,  String? giftKey,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _InboxItem() when $default != null:
return $default(_that.id,_that.type,_that.fromUid,_that.roomId,_that.sessionId,_that.emoji,_that.cardName,_that.giftKey,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _InboxItem extends InboxItem {
  const _InboxItem({required this.id, required this.type, required this.fromUid, required this.roomId, required this.sessionId, this.emoji, this.cardName, this.giftKey, this.createdAt}): super._();
  

@override final  String id;
@override final  String type;
/// 谁做的。不存昵称:显示时现读对方资料。
@override final  String fromUid;
@override final  String roomId;
/// 加油:被加油的人那张卡的 sessionId;跟做:跟做的人自己这张卡的 sessionId。
@override final  String sessionId;
/// 加油的表情键(见 `CheerEmojis`)。
@override final  String? emoji;
/// 那张卡的名字(发出的人看到的写法)。
@override final  String? cardName;
/// 小礼物的键(见 `GiftKeys`)。
@override final  String? giftKey;
/// 服务端时间;本机刚写、还没确认时为 null。
@override final  DateTime? createdAt;

/// Create a copy of InboxItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InboxItemCopyWith<_InboxItem> get copyWith => __$InboxItemCopyWithImpl<_InboxItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _InboxItem&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.fromUid, fromUid) || other.fromUid == fromUid)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.cardName, cardName) || other.cardName == cardName)&&(identical(other.giftKey, giftKey) || other.giftKey == giftKey)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,type,fromUid,roomId,sessionId,emoji,cardName,giftKey,createdAt);

@override
String toString() {
  return 'InboxItem(id: $id, type: $type, fromUid: $fromUid, roomId: $roomId, sessionId: $sessionId, emoji: $emoji, cardName: $cardName, giftKey: $giftKey, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$InboxItemCopyWith<$Res> implements $InboxItemCopyWith<$Res> {
  factory _$InboxItemCopyWith(_InboxItem value, $Res Function(_InboxItem) _then) = __$InboxItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String fromUid, String roomId, String sessionId, String? emoji, String? cardName, String? giftKey, DateTime? createdAt
});




}
/// @nodoc
class __$InboxItemCopyWithImpl<$Res>
    implements _$InboxItemCopyWith<$Res> {
  __$InboxItemCopyWithImpl(this._self, this._then);

  final _InboxItem _self;
  final $Res Function(_InboxItem) _then;

/// Create a copy of InboxItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? fromUid = null,Object? roomId = null,Object? sessionId = null,Object? emoji = freezed,Object? cardName = freezed,Object? giftKey = freezed,Object? createdAt = freezed,}) {
  return _then(_InboxItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,fromUid: null == fromUid ? _self.fromUid : fromUid // ignore: cast_nullable_to_non_nullable
as String,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,cardName: freezed == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String?,giftKey: freezed == giftKey ? _self.giftKey : giftKey // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
