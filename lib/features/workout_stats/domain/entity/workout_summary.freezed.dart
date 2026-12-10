// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkoutStreak {

/// 连续算数的周期数(截至最近活跃的那个周期)。
 int get current;/// 达到过的最长连胜,只增不减。
 int get longest;/// 一个周期里要动几天才算数。
 int get target;/// 到这一天(含,本地日历日)为止连胜还在;没有连胜时为 null。
 DateTime? get aliveThrough;
/// Create a copy of WorkoutStreak
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutStreakCopyWith<WorkoutStreak> get copyWith => _$WorkoutStreakCopyWithImpl<WorkoutStreak>(this as WorkoutStreak, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutStreak&&(identical(other.current, current) || other.current == current)&&(identical(other.longest, longest) || other.longest == longest)&&(identical(other.target, target) || other.target == target)&&(identical(other.aliveThrough, aliveThrough) || other.aliveThrough == aliveThrough));
}


@override
int get hashCode => Object.hash(runtimeType,current,longest,target,aliveThrough);

@override
String toString() {
  return 'WorkoutStreak(current: $current, longest: $longest, target: $target, aliveThrough: $aliveThrough)';
}


}

/// @nodoc
abstract mixin class $WorkoutStreakCopyWith<$Res>  {
  factory $WorkoutStreakCopyWith(WorkoutStreak value, $Res Function(WorkoutStreak) _then) = _$WorkoutStreakCopyWithImpl;
@useResult
$Res call({
 int current, int longest, int target, DateTime? aliveThrough
});




}
/// @nodoc
class _$WorkoutStreakCopyWithImpl<$Res>
    implements $WorkoutStreakCopyWith<$Res> {
  _$WorkoutStreakCopyWithImpl(this._self, this._then);

  final WorkoutStreak _self;
  final $Res Function(WorkoutStreak) _then;

/// Create a copy of WorkoutStreak
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? current = null,Object? longest = null,Object? target = null,Object? aliveThrough = freezed,}) {
  return _then(_self.copyWith(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as int,longest: null == longest ? _self.longest : longest // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as int,aliveThrough: freezed == aliveThrough ? _self.aliveThrough : aliveThrough // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutStreak].
extension WorkoutStreakPatterns on WorkoutStreak {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutStreak value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutStreak() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutStreak value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutStreak():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutStreak value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutStreak() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int current,  int longest,  int target,  DateTime? aliveThrough)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutStreak() when $default != null:
return $default(_that.current,_that.longest,_that.target,_that.aliveThrough);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int current,  int longest,  int target,  DateTime? aliveThrough)  $default,) {final _that = this;
switch (_that) {
case _WorkoutStreak():
return $default(_that.current,_that.longest,_that.target,_that.aliveThrough);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int current,  int longest,  int target,  DateTime? aliveThrough)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutStreak() when $default != null:
return $default(_that.current,_that.longest,_that.target,_that.aliveThrough);case _:
  return null;

}
}

}

/// @nodoc


class _WorkoutStreak implements WorkoutStreak {
  const _WorkoutStreak({this.current = 0, this.longest = 0, this.target = 0, this.aliveThrough});
  

/// 连续算数的周期数(截至最近活跃的那个周期)。
@override@JsonKey() final  int current;
/// 达到过的最长连胜,只增不减。
@override@JsonKey() final  int longest;
/// 一个周期里要动几天才算数。
@override@JsonKey() final  int target;
/// 到这一天(含,本地日历日)为止连胜还在;没有连胜时为 null。
@override final  DateTime? aliveThrough;

/// Create a copy of WorkoutStreak
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutStreakCopyWith<_WorkoutStreak> get copyWith => __$WorkoutStreakCopyWithImpl<_WorkoutStreak>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutStreak&&(identical(other.current, current) || other.current == current)&&(identical(other.longest, longest) || other.longest == longest)&&(identical(other.target, target) || other.target == target)&&(identical(other.aliveThrough, aliveThrough) || other.aliveThrough == aliveThrough));
}


@override
int get hashCode => Object.hash(runtimeType,current,longest,target,aliveThrough);

@override
String toString() {
  return 'WorkoutStreak(current: $current, longest: $longest, target: $target, aliveThrough: $aliveThrough)';
}


}

/// @nodoc
abstract mixin class _$WorkoutStreakCopyWith<$Res> implements $WorkoutStreakCopyWith<$Res> {
  factory _$WorkoutStreakCopyWith(_WorkoutStreak value, $Res Function(_WorkoutStreak) _then) = __$WorkoutStreakCopyWithImpl;
@override @useResult
$Res call({
 int current, int longest, int target, DateTime? aliveThrough
});




}
/// @nodoc
class __$WorkoutStreakCopyWithImpl<$Res>
    implements _$WorkoutStreakCopyWith<$Res> {
  __$WorkoutStreakCopyWithImpl(this._self, this._then);

  final _WorkoutStreak _self;
  final $Res Function(_WorkoutStreak) _then;

/// Create a copy of WorkoutStreak
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? current = null,Object? longest = null,Object? target = null,Object? aliveThrough = freezed,}) {
  return _then(_WorkoutStreak(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as int,longest: null == longest ? _self.longest : longest // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as int,aliveThrough: freezed == aliveThrough ? _self.aliveThrough : aliveThrough // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$WorkoutPeriod {

 DateTime get start; DateTime get end; int get days; int get target; bool get qualified;
/// Create a copy of WorkoutPeriod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutPeriodCopyWith<WorkoutPeriod> get copyWith => _$WorkoutPeriodCopyWithImpl<WorkoutPeriod>(this as WorkoutPeriod, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutPeriod&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.days, days) || other.days == days)&&(identical(other.target, target) || other.target == target)&&(identical(other.qualified, qualified) || other.qualified == qualified));
}


@override
int get hashCode => Object.hash(runtimeType,start,end,days,target,qualified);

@override
String toString() {
  return 'WorkoutPeriod(start: $start, end: $end, days: $days, target: $target, qualified: $qualified)';
}


}

/// @nodoc
abstract mixin class $WorkoutPeriodCopyWith<$Res>  {
  factory $WorkoutPeriodCopyWith(WorkoutPeriod value, $Res Function(WorkoutPeriod) _then) = _$WorkoutPeriodCopyWithImpl;
@useResult
$Res call({
 DateTime start, DateTime end, int days, int target, bool qualified
});




}
/// @nodoc
class _$WorkoutPeriodCopyWithImpl<$Res>
    implements $WorkoutPeriodCopyWith<$Res> {
  _$WorkoutPeriodCopyWithImpl(this._self, this._then);

  final WorkoutPeriod _self;
  final $Res Function(WorkoutPeriod) _then;

/// Create a copy of WorkoutPeriod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,Object? days = null,Object? target = null,Object? qualified = null,}) {
  return _then(_self.copyWith(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as int,qualified: null == qualified ? _self.qualified : qualified // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutPeriod].
extension WorkoutPeriodPatterns on WorkoutPeriod {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutPeriod value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutPeriod() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutPeriod value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutPeriod():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutPeriod value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutPeriod() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime start,  DateTime end,  int days,  int target,  bool qualified)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutPeriod() when $default != null:
return $default(_that.start,_that.end,_that.days,_that.target,_that.qualified);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime start,  DateTime end,  int days,  int target,  bool qualified)  $default,) {final _that = this;
switch (_that) {
case _WorkoutPeriod():
return $default(_that.start,_that.end,_that.days,_that.target,_that.qualified);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime start,  DateTime end,  int days,  int target,  bool qualified)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutPeriod() when $default != null:
return $default(_that.start,_that.end,_that.days,_that.target,_that.qualified);case _:
  return null;

}
}

}

/// @nodoc


class _WorkoutPeriod implements WorkoutPeriod {
  const _WorkoutPeriod({required this.start, required this.end, this.days = 0, this.target = 0, this.qualified = false});
  

@override final  DateTime start;
@override final  DateTime end;
@override@JsonKey() final  int days;
@override@JsonKey() final  int target;
@override@JsonKey() final  bool qualified;

/// Create a copy of WorkoutPeriod
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutPeriodCopyWith<_WorkoutPeriod> get copyWith => __$WorkoutPeriodCopyWithImpl<_WorkoutPeriod>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutPeriod&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.days, days) || other.days == days)&&(identical(other.target, target) || other.target == target)&&(identical(other.qualified, qualified) || other.qualified == qualified));
}


@override
int get hashCode => Object.hash(runtimeType,start,end,days,target,qualified);

@override
String toString() {
  return 'WorkoutPeriod(start: $start, end: $end, days: $days, target: $target, qualified: $qualified)';
}


}

/// @nodoc
abstract mixin class _$WorkoutPeriodCopyWith<$Res> implements $WorkoutPeriodCopyWith<$Res> {
  factory _$WorkoutPeriodCopyWith(_WorkoutPeriod value, $Res Function(_WorkoutPeriod) _then) = __$WorkoutPeriodCopyWithImpl;
@override @useResult
$Res call({
 DateTime start, DateTime end, int days, int target, bool qualified
});




}
/// @nodoc
class __$WorkoutPeriodCopyWithImpl<$Res>
    implements _$WorkoutPeriodCopyWith<$Res> {
  __$WorkoutPeriodCopyWithImpl(this._self, this._then);

  final _WorkoutPeriod _self;
  final $Res Function(_WorkoutPeriod) _then;

/// Create a copy of WorkoutPeriod
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,Object? days = null,Object? target = null,Object? qualified = null,}) {
  return _then(_WorkoutPeriod(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as int,qualified: null == qualified ? _self.qualified : qualified // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$WorkoutSummary {

/// 完成的卡,全部。
 int get totalCards;/// 计入奖励的卡(每个当地日的前 N 张)。
 int get countedCards;/// 计入奖励的卡里「一起做」的张数。
 int get togetherCards;/// 成长点,只增不减。
 int get growthPoints;/// 靠做卡挣到的汗滴累计(不含房间奖励、不扣花掉的;余额见 `sweatBalanceOf`)。
 int get sweatEarned;/// 类型(记录里的 actionKey)→ 张数。
 Map<String, int> get typeCounts;/// 出过牌的当地日总数。
 int get activeDays; DateTime? get firstActiveDate; DateTime? get lastActiveDate; WorkoutStreak get streak; WorkoutPeriod? get period;
/// Create a copy of WorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutSummaryCopyWith<WorkoutSummary> get copyWith => _$WorkoutSummaryCopyWithImpl<WorkoutSummary>(this as WorkoutSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutSummary&&(identical(other.totalCards, totalCards) || other.totalCards == totalCards)&&(identical(other.countedCards, countedCards) || other.countedCards == countedCards)&&(identical(other.togetherCards, togetherCards) || other.togetherCards == togetherCards)&&(identical(other.growthPoints, growthPoints) || other.growthPoints == growthPoints)&&(identical(other.sweatEarned, sweatEarned) || other.sweatEarned == sweatEarned)&&const DeepCollectionEquality().equals(other.typeCounts, typeCounts)&&(identical(other.activeDays, activeDays) || other.activeDays == activeDays)&&(identical(other.firstActiveDate, firstActiveDate) || other.firstActiveDate == firstActiveDate)&&(identical(other.lastActiveDate, lastActiveDate) || other.lastActiveDate == lastActiveDate)&&(identical(other.streak, streak) || other.streak == streak)&&(identical(other.period, period) || other.period == period));
}


@override
int get hashCode => Object.hash(runtimeType,totalCards,countedCards,togetherCards,growthPoints,sweatEarned,const DeepCollectionEquality().hash(typeCounts),activeDays,firstActiveDate,lastActiveDate,streak,period);

@override
String toString() {
  return 'WorkoutSummary(totalCards: $totalCards, countedCards: $countedCards, togetherCards: $togetherCards, growthPoints: $growthPoints, sweatEarned: $sweatEarned, typeCounts: $typeCounts, activeDays: $activeDays, firstActiveDate: $firstActiveDate, lastActiveDate: $lastActiveDate, streak: $streak, period: $period)';
}


}

/// @nodoc
abstract mixin class $WorkoutSummaryCopyWith<$Res>  {
  factory $WorkoutSummaryCopyWith(WorkoutSummary value, $Res Function(WorkoutSummary) _then) = _$WorkoutSummaryCopyWithImpl;
@useResult
$Res call({
 int totalCards, int countedCards, int togetherCards, int growthPoints, int sweatEarned, Map<String, int> typeCounts, int activeDays, DateTime? firstActiveDate, DateTime? lastActiveDate, WorkoutStreak streak, WorkoutPeriod? period
});


$WorkoutStreakCopyWith<$Res> get streak;$WorkoutPeriodCopyWith<$Res>? get period;

}
/// @nodoc
class _$WorkoutSummaryCopyWithImpl<$Res>
    implements $WorkoutSummaryCopyWith<$Res> {
  _$WorkoutSummaryCopyWithImpl(this._self, this._then);

  final WorkoutSummary _self;
  final $Res Function(WorkoutSummary) _then;

/// Create a copy of WorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalCards = null,Object? countedCards = null,Object? togetherCards = null,Object? growthPoints = null,Object? sweatEarned = null,Object? typeCounts = null,Object? activeDays = null,Object? firstActiveDate = freezed,Object? lastActiveDate = freezed,Object? streak = null,Object? period = freezed,}) {
  return _then(_self.copyWith(
totalCards: null == totalCards ? _self.totalCards : totalCards // ignore: cast_nullable_to_non_nullable
as int,countedCards: null == countedCards ? _self.countedCards : countedCards // ignore: cast_nullable_to_non_nullable
as int,togetherCards: null == togetherCards ? _self.togetherCards : togetherCards // ignore: cast_nullable_to_non_nullable
as int,growthPoints: null == growthPoints ? _self.growthPoints : growthPoints // ignore: cast_nullable_to_non_nullable
as int,sweatEarned: null == sweatEarned ? _self.sweatEarned : sweatEarned // ignore: cast_nullable_to_non_nullable
as int,typeCounts: null == typeCounts ? _self.typeCounts : typeCounts // ignore: cast_nullable_to_non_nullable
as Map<String, int>,activeDays: null == activeDays ? _self.activeDays : activeDays // ignore: cast_nullable_to_non_nullable
as int,firstActiveDate: freezed == firstActiveDate ? _self.firstActiveDate : firstActiveDate // ignore: cast_nullable_to_non_nullable
as DateTime?,lastActiveDate: freezed == lastActiveDate ? _self.lastActiveDate : lastActiveDate // ignore: cast_nullable_to_non_nullable
as DateTime?,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as WorkoutStreak,period: freezed == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as WorkoutPeriod?,
  ));
}
/// Create a copy of WorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkoutStreakCopyWith<$Res> get streak {
  
  return $WorkoutStreakCopyWith<$Res>(_self.streak, (value) {
    return _then(_self.copyWith(streak: value));
  });
}/// Create a copy of WorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkoutPeriodCopyWith<$Res>? get period {
    if (_self.period == null) {
    return null;
  }

  return $WorkoutPeriodCopyWith<$Res>(_self.period!, (value) {
    return _then(_self.copyWith(period: value));
  });
}
}


/// Adds pattern-matching-related methods to [WorkoutSummary].
extension WorkoutSummaryPatterns on WorkoutSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutSummary value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutSummary value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalCards,  int countedCards,  int togetherCards,  int growthPoints,  int sweatEarned,  Map<String, int> typeCounts,  int activeDays,  DateTime? firstActiveDate,  DateTime? lastActiveDate,  WorkoutStreak streak,  WorkoutPeriod? period)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutSummary() when $default != null:
return $default(_that.totalCards,_that.countedCards,_that.togetherCards,_that.growthPoints,_that.sweatEarned,_that.typeCounts,_that.activeDays,_that.firstActiveDate,_that.lastActiveDate,_that.streak,_that.period);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalCards,  int countedCards,  int togetherCards,  int growthPoints,  int sweatEarned,  Map<String, int> typeCounts,  int activeDays,  DateTime? firstActiveDate,  DateTime? lastActiveDate,  WorkoutStreak streak,  WorkoutPeriod? period)  $default,) {final _that = this;
switch (_that) {
case _WorkoutSummary():
return $default(_that.totalCards,_that.countedCards,_that.togetherCards,_that.growthPoints,_that.sweatEarned,_that.typeCounts,_that.activeDays,_that.firstActiveDate,_that.lastActiveDate,_that.streak,_that.period);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalCards,  int countedCards,  int togetherCards,  int growthPoints,  int sweatEarned,  Map<String, int> typeCounts,  int activeDays,  DateTime? firstActiveDate,  DateTime? lastActiveDate,  WorkoutStreak streak,  WorkoutPeriod? period)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutSummary() when $default != null:
return $default(_that.totalCards,_that.countedCards,_that.togetherCards,_that.growthPoints,_that.sweatEarned,_that.typeCounts,_that.activeDays,_that.firstActiveDate,_that.lastActiveDate,_that.streak,_that.period);case _:
  return null;

}
}

}

/// @nodoc


class _WorkoutSummary extends WorkoutSummary {
  const _WorkoutSummary({this.totalCards = 0, this.countedCards = 0, this.togetherCards = 0, this.growthPoints = 0, this.sweatEarned = 0, final  Map<String, int> typeCounts = const <String, int>{}, this.activeDays = 0, this.firstActiveDate, this.lastActiveDate, this.streak = const WorkoutStreak(), this.period}): _typeCounts = typeCounts,super._();
  

/// 完成的卡,全部。
@override@JsonKey() final  int totalCards;
/// 计入奖励的卡(每个当地日的前 N 张)。
@override@JsonKey() final  int countedCards;
/// 计入奖励的卡里「一起做」的张数。
@override@JsonKey() final  int togetherCards;
/// 成长点,只增不减。
@override@JsonKey() final  int growthPoints;
/// 靠做卡挣到的汗滴累计(不含房间奖励、不扣花掉的;余额见 `sweatBalanceOf`)。
@override@JsonKey() final  int sweatEarned;
/// 类型(记录里的 actionKey)→ 张数。
 final  Map<String, int> _typeCounts;
/// 类型(记录里的 actionKey)→ 张数。
@override@JsonKey() Map<String, int> get typeCounts {
  if (_typeCounts is EqualUnmodifiableMapView) return _typeCounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_typeCounts);
}

/// 出过牌的当地日总数。
@override@JsonKey() final  int activeDays;
@override final  DateTime? firstActiveDate;
@override final  DateTime? lastActiveDate;
@override@JsonKey() final  WorkoutStreak streak;
@override final  WorkoutPeriod? period;

/// Create a copy of WorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutSummaryCopyWith<_WorkoutSummary> get copyWith => __$WorkoutSummaryCopyWithImpl<_WorkoutSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutSummary&&(identical(other.totalCards, totalCards) || other.totalCards == totalCards)&&(identical(other.countedCards, countedCards) || other.countedCards == countedCards)&&(identical(other.togetherCards, togetherCards) || other.togetherCards == togetherCards)&&(identical(other.growthPoints, growthPoints) || other.growthPoints == growthPoints)&&(identical(other.sweatEarned, sweatEarned) || other.sweatEarned == sweatEarned)&&const DeepCollectionEquality().equals(other._typeCounts, _typeCounts)&&(identical(other.activeDays, activeDays) || other.activeDays == activeDays)&&(identical(other.firstActiveDate, firstActiveDate) || other.firstActiveDate == firstActiveDate)&&(identical(other.lastActiveDate, lastActiveDate) || other.lastActiveDate == lastActiveDate)&&(identical(other.streak, streak) || other.streak == streak)&&(identical(other.period, period) || other.period == period));
}


@override
int get hashCode => Object.hash(runtimeType,totalCards,countedCards,togetherCards,growthPoints,sweatEarned,const DeepCollectionEquality().hash(_typeCounts),activeDays,firstActiveDate,lastActiveDate,streak,period);

@override
String toString() {
  return 'WorkoutSummary(totalCards: $totalCards, countedCards: $countedCards, togetherCards: $togetherCards, growthPoints: $growthPoints, sweatEarned: $sweatEarned, typeCounts: $typeCounts, activeDays: $activeDays, firstActiveDate: $firstActiveDate, lastActiveDate: $lastActiveDate, streak: $streak, period: $period)';
}


}

/// @nodoc
abstract mixin class _$WorkoutSummaryCopyWith<$Res> implements $WorkoutSummaryCopyWith<$Res> {
  factory _$WorkoutSummaryCopyWith(_WorkoutSummary value, $Res Function(_WorkoutSummary) _then) = __$WorkoutSummaryCopyWithImpl;
@override @useResult
$Res call({
 int totalCards, int countedCards, int togetherCards, int growthPoints, int sweatEarned, Map<String, int> typeCounts, int activeDays, DateTime? firstActiveDate, DateTime? lastActiveDate, WorkoutStreak streak, WorkoutPeriod? period
});


@override $WorkoutStreakCopyWith<$Res> get streak;@override $WorkoutPeriodCopyWith<$Res>? get period;

}
/// @nodoc
class __$WorkoutSummaryCopyWithImpl<$Res>
    implements _$WorkoutSummaryCopyWith<$Res> {
  __$WorkoutSummaryCopyWithImpl(this._self, this._then);

  final _WorkoutSummary _self;
  final $Res Function(_WorkoutSummary) _then;

/// Create a copy of WorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalCards = null,Object? countedCards = null,Object? togetherCards = null,Object? growthPoints = null,Object? sweatEarned = null,Object? typeCounts = null,Object? activeDays = null,Object? firstActiveDate = freezed,Object? lastActiveDate = freezed,Object? streak = null,Object? period = freezed,}) {
  return _then(_WorkoutSummary(
totalCards: null == totalCards ? _self.totalCards : totalCards // ignore: cast_nullable_to_non_nullable
as int,countedCards: null == countedCards ? _self.countedCards : countedCards // ignore: cast_nullable_to_non_nullable
as int,togetherCards: null == togetherCards ? _self.togetherCards : togetherCards // ignore: cast_nullable_to_non_nullable
as int,growthPoints: null == growthPoints ? _self.growthPoints : growthPoints // ignore: cast_nullable_to_non_nullable
as int,sweatEarned: null == sweatEarned ? _self.sweatEarned : sweatEarned // ignore: cast_nullable_to_non_nullable
as int,typeCounts: null == typeCounts ? _self._typeCounts : typeCounts // ignore: cast_nullable_to_non_nullable
as Map<String, int>,activeDays: null == activeDays ? _self.activeDays : activeDays // ignore: cast_nullable_to_non_nullable
as int,firstActiveDate: freezed == firstActiveDate ? _self.firstActiveDate : firstActiveDate // ignore: cast_nullable_to_non_nullable
as DateTime?,lastActiveDate: freezed == lastActiveDate ? _self.lastActiveDate : lastActiveDate // ignore: cast_nullable_to_non_nullable
as DateTime?,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as WorkoutStreak,period: freezed == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as WorkoutPeriod?,
  ));
}

/// Create a copy of WorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkoutStreakCopyWith<$Res> get streak {
  
  return $WorkoutStreakCopyWith<$Res>(_self.streak, (value) {
    return _then(_self.copyWith(streak: value));
  });
}/// Create a copy of WorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkoutPeriodCopyWith<$Res>? get period {
    if (_self.period == null) {
    return null;
  }

  return $WorkoutPeriodCopyWith<$Res>(_self.period!, (value) {
    return _then(_self.copyWith(period: value));
  });
}
}

// dart format on
