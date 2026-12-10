// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'action_session_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ActionSessionRecord {

 String get sessionId; String get roomId; String get userId; String get templateId; String get templateName; String get actionKey; int get durationSec; DateTime get startedAt; DateTime get completedAt; String get status;/// 做过哪个动作(P2,可选;rules 放行可选键)。
 String? get motionId;/// 完成那一刻卡上的强度标签与量的副本(add-card-prescription,可选)。
/// 之后卡被改或被删,记录仍然看得到当时做了什么。
 String? get intensityLabel; List<CardAmount> get amounts;/// 个人运动汇总用的三项(change add-workout-streak,都可选;服务端读):
/// 完成时设备当地时间与 UTC 的差(分钟)——服务端据此算这张卡属于哪个当地日。
 int? get utcOffsetMinutes;/// 完成那一刻,自己加入的房间里有没有别人也在做一张卡(与埋点
/// `others_exercising` 同一口径)。被结束后补记的记录不知道,为 null。
 bool? get othersExercising;/// 这张卡是跟着谁做的(add-follow-card);不是跟着做的为 null。
 String? get followedUid;
/// Create a copy of ActionSessionRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActionSessionRecordCopyWith<ActionSessionRecord> get copyWith => _$ActionSessionRecordCopyWithImpl<ActionSessionRecord>(this as ActionSessionRecord, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActionSessionRecord&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.templateName, templateName) || other.templateName == templateName)&&(identical(other.actionKey, actionKey) || other.actionKey == actionKey)&&(identical(other.durationSec, durationSec) || other.durationSec == durationSec)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.motionId, motionId) || other.motionId == motionId)&&(identical(other.intensityLabel, intensityLabel) || other.intensityLabel == intensityLabel)&&const DeepCollectionEquality().equals(other.amounts, amounts)&&(identical(other.utcOffsetMinutes, utcOffsetMinutes) || other.utcOffsetMinutes == utcOffsetMinutes)&&(identical(other.othersExercising, othersExercising) || other.othersExercising == othersExercising)&&(identical(other.followedUid, followedUid) || other.followedUid == followedUid));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId,roomId,userId,templateId,templateName,actionKey,durationSec,startedAt,completedAt,status,motionId,intensityLabel,const DeepCollectionEquality().hash(amounts),utcOffsetMinutes,othersExercising,followedUid);

@override
String toString() {
  return 'ActionSessionRecord(sessionId: $sessionId, roomId: $roomId, userId: $userId, templateId: $templateId, templateName: $templateName, actionKey: $actionKey, durationSec: $durationSec, startedAt: $startedAt, completedAt: $completedAt, status: $status, motionId: $motionId, intensityLabel: $intensityLabel, amounts: $amounts, utcOffsetMinutes: $utcOffsetMinutes, othersExercising: $othersExercising, followedUid: $followedUid)';
}


}

/// @nodoc
abstract mixin class $ActionSessionRecordCopyWith<$Res>  {
  factory $ActionSessionRecordCopyWith(ActionSessionRecord value, $Res Function(ActionSessionRecord) _then) = _$ActionSessionRecordCopyWithImpl;
@useResult
$Res call({
 String sessionId, String roomId, String userId, String templateId, String templateName, String actionKey, int durationSec, DateTime startedAt, DateTime completedAt, String status, String? motionId, String? intensityLabel, List<CardAmount> amounts, int? utcOffsetMinutes, bool? othersExercising, String? followedUid
});




}
/// @nodoc
class _$ActionSessionRecordCopyWithImpl<$Res>
    implements $ActionSessionRecordCopyWith<$Res> {
  _$ActionSessionRecordCopyWithImpl(this._self, this._then);

  final ActionSessionRecord _self;
  final $Res Function(ActionSessionRecord) _then;

/// Create a copy of ActionSessionRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = null,Object? roomId = null,Object? userId = null,Object? templateId = null,Object? templateName = null,Object? actionKey = null,Object? durationSec = null,Object? startedAt = null,Object? completedAt = null,Object? status = null,Object? motionId = freezed,Object? intensityLabel = freezed,Object? amounts = null,Object? utcOffsetMinutes = freezed,Object? othersExercising = freezed,Object? followedUid = freezed,}) {
  return _then(_self.copyWith(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,templateId: null == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String,templateName: null == templateName ? _self.templateName : templateName // ignore: cast_nullable_to_non_nullable
as String,actionKey: null == actionKey ? _self.actionKey : actionKey // ignore: cast_nullable_to_non_nullable
as String,durationSec: null == durationSec ? _self.durationSec : durationSec // ignore: cast_nullable_to_non_nullable
as int,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,motionId: freezed == motionId ? _self.motionId : motionId // ignore: cast_nullable_to_non_nullable
as String?,intensityLabel: freezed == intensityLabel ? _self.intensityLabel : intensityLabel // ignore: cast_nullable_to_non_nullable
as String?,amounts: null == amounts ? _self.amounts : amounts // ignore: cast_nullable_to_non_nullable
as List<CardAmount>,utcOffsetMinutes: freezed == utcOffsetMinutes ? _self.utcOffsetMinutes : utcOffsetMinutes // ignore: cast_nullable_to_non_nullable
as int?,othersExercising: freezed == othersExercising ? _self.othersExercising : othersExercising // ignore: cast_nullable_to_non_nullable
as bool?,followedUid: freezed == followedUid ? _self.followedUid : followedUid // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ActionSessionRecord].
extension ActionSessionRecordPatterns on ActionSessionRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActionSessionRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActionSessionRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActionSessionRecord value)  $default,){
final _that = this;
switch (_that) {
case _ActionSessionRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActionSessionRecord value)?  $default,){
final _that = this;
switch (_that) {
case _ActionSessionRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sessionId,  String roomId,  String userId,  String templateId,  String templateName,  String actionKey,  int durationSec,  DateTime startedAt,  DateTime completedAt,  String status,  String? motionId,  String? intensityLabel,  List<CardAmount> amounts,  int? utcOffsetMinutes,  bool? othersExercising,  String? followedUid)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActionSessionRecord() when $default != null:
return $default(_that.sessionId,_that.roomId,_that.userId,_that.templateId,_that.templateName,_that.actionKey,_that.durationSec,_that.startedAt,_that.completedAt,_that.status,_that.motionId,_that.intensityLabel,_that.amounts,_that.utcOffsetMinutes,_that.othersExercising,_that.followedUid);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sessionId,  String roomId,  String userId,  String templateId,  String templateName,  String actionKey,  int durationSec,  DateTime startedAt,  DateTime completedAt,  String status,  String? motionId,  String? intensityLabel,  List<CardAmount> amounts,  int? utcOffsetMinutes,  bool? othersExercising,  String? followedUid)  $default,) {final _that = this;
switch (_that) {
case _ActionSessionRecord():
return $default(_that.sessionId,_that.roomId,_that.userId,_that.templateId,_that.templateName,_that.actionKey,_that.durationSec,_that.startedAt,_that.completedAt,_that.status,_that.motionId,_that.intensityLabel,_that.amounts,_that.utcOffsetMinutes,_that.othersExercising,_that.followedUid);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sessionId,  String roomId,  String userId,  String templateId,  String templateName,  String actionKey,  int durationSec,  DateTime startedAt,  DateTime completedAt,  String status,  String? motionId,  String? intensityLabel,  List<CardAmount> amounts,  int? utcOffsetMinutes,  bool? othersExercising,  String? followedUid)?  $default,) {final _that = this;
switch (_that) {
case _ActionSessionRecord() when $default != null:
return $default(_that.sessionId,_that.roomId,_that.userId,_that.templateId,_that.templateName,_that.actionKey,_that.durationSec,_that.startedAt,_that.completedAt,_that.status,_that.motionId,_that.intensityLabel,_that.amounts,_that.utcOffsetMinutes,_that.othersExercising,_that.followedUid);case _:
  return null;

}
}

}

/// @nodoc


class _ActionSessionRecord extends ActionSessionRecord {
  const _ActionSessionRecord({required this.sessionId, required this.roomId, required this.userId, required this.templateId, required this.templateName, required this.actionKey, required this.durationSec, required this.startedAt, required this.completedAt, this.status = ActionSessionRecordStatus.completed, this.motionId, this.intensityLabel, final  List<CardAmount> amounts = const <CardAmount>[], this.utcOffsetMinutes, this.othersExercising, this.followedUid}): _amounts = amounts,super._();
  

@override final  String sessionId;
@override final  String roomId;
@override final  String userId;
@override final  String templateId;
@override final  String templateName;
@override final  String actionKey;
@override final  int durationSec;
@override final  DateTime startedAt;
@override final  DateTime completedAt;
@override@JsonKey() final  String status;
/// 做过哪个动作(P2,可选;rules 放行可选键)。
@override final  String? motionId;
/// 完成那一刻卡上的强度标签与量的副本(add-card-prescription,可选)。
/// 之后卡被改或被删,记录仍然看得到当时做了什么。
@override final  String? intensityLabel;
 final  List<CardAmount> _amounts;
@override@JsonKey() List<CardAmount> get amounts {
  if (_amounts is EqualUnmodifiableListView) return _amounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_amounts);
}

/// 个人运动汇总用的三项(change add-workout-streak,都可选;服务端读):
/// 完成时设备当地时间与 UTC 的差(分钟)——服务端据此算这张卡属于哪个当地日。
@override final  int? utcOffsetMinutes;
/// 完成那一刻,自己加入的房间里有没有别人也在做一张卡(与埋点
/// `others_exercising` 同一口径)。被结束后补记的记录不知道,为 null。
@override final  bool? othersExercising;
/// 这张卡是跟着谁做的(add-follow-card);不是跟着做的为 null。
@override final  String? followedUid;

/// Create a copy of ActionSessionRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActionSessionRecordCopyWith<_ActionSessionRecord> get copyWith => __$ActionSessionRecordCopyWithImpl<_ActionSessionRecord>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActionSessionRecord&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.templateName, templateName) || other.templateName == templateName)&&(identical(other.actionKey, actionKey) || other.actionKey == actionKey)&&(identical(other.durationSec, durationSec) || other.durationSec == durationSec)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.motionId, motionId) || other.motionId == motionId)&&(identical(other.intensityLabel, intensityLabel) || other.intensityLabel == intensityLabel)&&const DeepCollectionEquality().equals(other._amounts, _amounts)&&(identical(other.utcOffsetMinutes, utcOffsetMinutes) || other.utcOffsetMinutes == utcOffsetMinutes)&&(identical(other.othersExercising, othersExercising) || other.othersExercising == othersExercising)&&(identical(other.followedUid, followedUid) || other.followedUid == followedUid));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId,roomId,userId,templateId,templateName,actionKey,durationSec,startedAt,completedAt,status,motionId,intensityLabel,const DeepCollectionEquality().hash(_amounts),utcOffsetMinutes,othersExercising,followedUid);

@override
String toString() {
  return 'ActionSessionRecord(sessionId: $sessionId, roomId: $roomId, userId: $userId, templateId: $templateId, templateName: $templateName, actionKey: $actionKey, durationSec: $durationSec, startedAt: $startedAt, completedAt: $completedAt, status: $status, motionId: $motionId, intensityLabel: $intensityLabel, amounts: $amounts, utcOffsetMinutes: $utcOffsetMinutes, othersExercising: $othersExercising, followedUid: $followedUid)';
}


}

/// @nodoc
abstract mixin class _$ActionSessionRecordCopyWith<$Res> implements $ActionSessionRecordCopyWith<$Res> {
  factory _$ActionSessionRecordCopyWith(_ActionSessionRecord value, $Res Function(_ActionSessionRecord) _then) = __$ActionSessionRecordCopyWithImpl;
@override @useResult
$Res call({
 String sessionId, String roomId, String userId, String templateId, String templateName, String actionKey, int durationSec, DateTime startedAt, DateTime completedAt, String status, String? motionId, String? intensityLabel, List<CardAmount> amounts, int? utcOffsetMinutes, bool? othersExercising, String? followedUid
});




}
/// @nodoc
class __$ActionSessionRecordCopyWithImpl<$Res>
    implements _$ActionSessionRecordCopyWith<$Res> {
  __$ActionSessionRecordCopyWithImpl(this._self, this._then);

  final _ActionSessionRecord _self;
  final $Res Function(_ActionSessionRecord) _then;

/// Create a copy of ActionSessionRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? roomId = null,Object? userId = null,Object? templateId = null,Object? templateName = null,Object? actionKey = null,Object? durationSec = null,Object? startedAt = null,Object? completedAt = null,Object? status = null,Object? motionId = freezed,Object? intensityLabel = freezed,Object? amounts = null,Object? utcOffsetMinutes = freezed,Object? othersExercising = freezed,Object? followedUid = freezed,}) {
  return _then(_ActionSessionRecord(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,templateId: null == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String,templateName: null == templateName ? _self.templateName : templateName // ignore: cast_nullable_to_non_nullable
as String,actionKey: null == actionKey ? _self.actionKey : actionKey // ignore: cast_nullable_to_non_nullable
as String,durationSec: null == durationSec ? _self.durationSec : durationSec // ignore: cast_nullable_to_non_nullable
as int,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,motionId: freezed == motionId ? _self.motionId : motionId // ignore: cast_nullable_to_non_nullable
as String?,intensityLabel: freezed == intensityLabel ? _self.intensityLabel : intensityLabel // ignore: cast_nullable_to_non_nullable
as String?,amounts: null == amounts ? _self._amounts : amounts // ignore: cast_nullable_to_non_nullable
as List<CardAmount>,utcOffsetMinutes: freezed == utcOffsetMinutes ? _self.utcOffsetMinutes : utcOffsetMinutes // ignore: cast_nullable_to_non_nullable
as int?,othersExercising: freezed == othersExercising ? _self.othersExercising : othersExercising // ignore: cast_nullable_to_non_nullable
as bool?,followedUid: freezed == followedUid ? _self.followedUid : followedUid // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
