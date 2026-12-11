// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../procroute.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ListenerPortRule {

 ListenerRuleMatch get match; String get value; ListenerRuleAction get action;
/// Create a copy of ListenerPortRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListenerPortRuleCopyWith<ListenerPortRule> get copyWith => _$ListenerPortRuleCopyWithImpl<ListenerPortRule>(this as ListenerPortRule, _$identity);

  /// Serializes this ListenerPortRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ListenerPortRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListenerPortRule&&(identical(other.match, _this.match) || other.match == _this.match)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.action, _this.action) || other.action == _this.action));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ListenerPortRule;
  return Object.hash(runtimeType,_this.match,_this.value,_this.action);
}

@override
String toString() {
  final _this = this as ListenerPortRule;
  return 'ListenerPortRule(match: ${_this.match}, value: ${_this.value}, action: ${_this.action})';
}


}

/// @nodoc
abstract mixin class $ListenerPortRuleCopyWith<$Res>  {
  factory $ListenerPortRuleCopyWith(ListenerPortRule value, $Res Function(ListenerPortRule) _then) = _$ListenerPortRuleCopyWithImpl;
@useResult
$Res call({
 ListenerRuleMatch match, String value, ListenerRuleAction action
});




}
/// @nodoc
class _$ListenerPortRuleCopyWithImpl<$Res>
    implements $ListenerPortRuleCopyWith<$Res> {
  _$ListenerPortRuleCopyWithImpl(this._self, this._then);

  final ListenerPortRule _self;
  final $Res Function(ListenerPortRule) _then;

/// Create a copy of ListenerPortRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? match = null,Object? value = null,Object? action = null,}) {
  return _then(ListenerPortRule(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as ListenerRuleMatch,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ListenerRuleAction,
  ));
}

}


/// Adds pattern-matching-related methods to [ListenerPortRule].
extension ListenerPortRulePatterns on ListenerPortRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListenerPortRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListenerPortRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListenerPortRule value)  $default,){
final _that = this;
switch (_that) {
case _ListenerPortRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListenerPortRule value)?  $default,){
final _that = this;
switch (_that) {
case _ListenerPortRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ListenerRuleMatch match,  String value,  ListenerRuleAction action)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListenerPortRule() when $default != null:
return $default(_that.match,_that.value,_that.action);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ListenerRuleMatch match,  String value,  ListenerRuleAction action)  $default,) {final _that = this;
switch (_that) {
case _ListenerPortRule():
return $default(_that.match,_that.value,_that.action);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ListenerRuleMatch match,  String value,  ListenerRuleAction action)?  $default,) {final _that = this;
switch (_that) {
case _ListenerPortRule() when $default != null:
return $default(_that.match,_that.value,_that.action);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListenerPortRule implements ListenerPortRule {
  const _ListenerPortRule({this.match = ListenerRuleMatch.domainSuffix, required this.value, this.action = ListenerRuleAction.direct});
  factory _ListenerPortRule.fromJson(Map<String, dynamic> json) => _$ListenerPortRuleFromJson(json);

@override@JsonKey() final  ListenerRuleMatch match;
@override final  String value;
@override@JsonKey() final  ListenerRuleAction action;

/// Create a copy of ListenerPortRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListenerPortRuleCopyWith<_ListenerPortRule> get copyWith => __$ListenerPortRuleCopyWithImpl<_ListenerPortRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListenerPortRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListenerPortRule&&(identical(other.match, match) || other.match == match)&&(identical(other.value, value) || other.value == value)&&(identical(other.action, action) || other.action == action));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,match,value,action);
}

@override
String toString() {
    return 'ListenerPortRule(match: $match, value: $value, action: $action)';
}


}

/// @nodoc
abstract mixin class _$ListenerPortRuleCopyWith<$Res> implements $ListenerPortRuleCopyWith<$Res> {
  factory _$ListenerPortRuleCopyWith(_ListenerPortRule value, $Res Function(_ListenerPortRule) _then) = __$ListenerPortRuleCopyWithImpl;
@override @useResult
$Res call({
 ListenerRuleMatch match, String value, ListenerRuleAction action
});




}
/// @nodoc
class __$ListenerPortRuleCopyWithImpl<$Res>
    implements _$ListenerPortRuleCopyWith<$Res> {
  __$ListenerPortRuleCopyWithImpl(this._self, this._then);

  final _ListenerPortRule _self;
  final $Res Function(_ListenerPortRule) _then;

/// Create a copy of ListenerPortRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? match = null,Object? value = null,Object? action = null,}) {
  return _then(_ListenerPortRule(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as ListenerRuleMatch,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ListenerRuleAction,
  ));
}


}


/// @nodoc
mixin _$CustomListener {

 String get id; String get name; bool get enabled; ProxyListenerType get type; int get port; bool get allowLan; ListenerTargetMode get targetMode; String? get targetProxy; bool get bypassCn; List<ListenerPortRule> get rules;
/// Create a copy of CustomListener
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomListenerCopyWith<CustomListener> get copyWith => _$CustomListenerCopyWithImpl<CustomListener>(this as CustomListener, _$identity);

  /// Serializes this CustomListener to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomListener;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomListener&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.port, _this.port) || other.port == _this.port)&&(identical(other.allowLan, _this.allowLan) || other.allowLan == _this.allowLan)&&(identical(other.targetMode, _this.targetMode) || other.targetMode == _this.targetMode)&&(identical(other.targetProxy, _this.targetProxy) || other.targetProxy == _this.targetProxy)&&(identical(other.bypassCn, _this.bypassCn) || other.bypassCn == _this.bypassCn)&&const DeepCollectionEquality().equals(other.rules, _this.rules));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomListener;
  return Object.hash(runtimeType,_this.id,_this.name,_this.enabled,_this.type,_this.port,_this.allowLan,_this.targetMode,_this.targetProxy,_this.bypassCn,const DeepCollectionEquality().hash(_this.rules));
}

@override
String toString() {
  final _this = this as CustomListener;
  return 'CustomListener(id: ${_this.id}, name: ${_this.name}, enabled: ${_this.enabled}, type: ${_this.type}, port: ${_this.port}, allowLan: ${_this.allowLan}, targetMode: ${_this.targetMode}, targetProxy: ${_this.targetProxy}, bypassCn: ${_this.bypassCn}, rules: ${_this.rules})';
}


}

/// @nodoc
abstract mixin class $CustomListenerCopyWith<$Res>  {
  factory $CustomListenerCopyWith(CustomListener value, $Res Function(CustomListener) _then) = _$CustomListenerCopyWithImpl;
@useResult
$Res call({
 String id, String name, bool enabled, ProxyListenerType type, int port, bool allowLan, ListenerTargetMode targetMode, String? targetProxy, bool bypassCn, List<ListenerPortRule> rules
});




}
/// @nodoc
class _$CustomListenerCopyWithImpl<$Res>
    implements $CustomListenerCopyWith<$Res> {
  _$CustomListenerCopyWithImpl(this._self, this._then);

  final CustomListener _self;
  final $Res Function(CustomListener) _then;

/// Create a copy of CustomListener
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? enabled = null,Object? type = null,Object? port = null,Object? allowLan = null,Object? targetMode = null,Object? targetProxy = freezed,Object? bypassCn = null,Object? rules = null,}) {
  return _then(CustomListener(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ProxyListenerType,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,allowLan: null == allowLan ? _self.allowLan : allowLan // ignore: cast_nullable_to_non_nullable
as bool,targetMode: null == targetMode ? _self.targetMode : targetMode // ignore: cast_nullable_to_non_nullable
as ListenerTargetMode,targetProxy: freezed == targetProxy ? _self.targetProxy : targetProxy // ignore: cast_nullable_to_non_nullable
as String?,bypassCn: null == bypassCn ? _self.bypassCn : bypassCn // ignore: cast_nullable_to_non_nullable
as bool,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as List<ListenerPortRule>,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomListener].
extension CustomListenerPatterns on CustomListener {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomListener value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomListener() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomListener value)  $default,){
final _that = this;
switch (_that) {
case _CustomListener():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomListener value)?  $default,){
final _that = this;
switch (_that) {
case _CustomListener() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  bool enabled,  ProxyListenerType type,  int port,  bool allowLan,  ListenerTargetMode targetMode,  String? targetProxy,  bool bypassCn,  List<ListenerPortRule> rules)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomListener() when $default != null:
return $default(_that.id,_that.name,_that.enabled,_that.type,_that.port,_that.allowLan,_that.targetMode,_that.targetProxy,_that.bypassCn,_that.rules);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  bool enabled,  ProxyListenerType type,  int port,  bool allowLan,  ListenerTargetMode targetMode,  String? targetProxy,  bool bypassCn,  List<ListenerPortRule> rules)  $default,) {final _that = this;
switch (_that) {
case _CustomListener():
return $default(_that.id,_that.name,_that.enabled,_that.type,_that.port,_that.allowLan,_that.targetMode,_that.targetProxy,_that.bypassCn,_that.rules);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  bool enabled,  ProxyListenerType type,  int port,  bool allowLan,  ListenerTargetMode targetMode,  String? targetProxy,  bool bypassCn,  List<ListenerPortRule> rules)?  $default,) {final _that = this;
switch (_that) {
case _CustomListener() when $default != null:
return $default(_that.id,_that.name,_that.enabled,_that.type,_that.port,_that.allowLan,_that.targetMode,_that.targetProxy,_that.bypassCn,_that.rules);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomListener implements CustomListener {
  const _CustomListener({required this.id, required this.name, this.enabled = true, this.type = ProxyListenerType.mixed, required this.port, this.allowLan = false, this.targetMode = ListenerTargetMode.followRules, this.targetProxy, this.bypassCn = true,  List<ListenerPortRule> rules = const []}): _rules = rules;
  factory _CustomListener.fromJson(Map<String, dynamic> json) => _$CustomListenerFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  bool enabled;
@override@JsonKey() final  ProxyListenerType type;
@override final  int port;
@override@JsonKey() final  bool allowLan;
@override@JsonKey() final  ListenerTargetMode targetMode;
@override final  String? targetProxy;
@override@JsonKey() final  bool bypassCn;
 final  List<ListenerPortRule> _rules;
@override@JsonKey() List<ListenerPortRule> get rules {
  if (_rules is EqualUnmodifiableListView) return _rules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rules);
}


/// Create a copy of CustomListener
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomListenerCopyWith<_CustomListener> get copyWith => __$CustomListenerCopyWithImpl<_CustomListener>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomListenerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomListener&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.type, type) || other.type == type)&&(identical(other.port, port) || other.port == port)&&(identical(other.allowLan, allowLan) || other.allowLan == allowLan)&&(identical(other.targetMode, targetMode) || other.targetMode == targetMode)&&(identical(other.targetProxy, targetProxy) || other.targetProxy == targetProxy)&&(identical(other.bypassCn, bypassCn) || other.bypassCn == bypassCn)&&const DeepCollectionEquality().equals(other.rules, _rules));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,enabled,type,port,allowLan,targetMode,targetProxy,bypassCn,const DeepCollectionEquality().hash(_rules));
}

@override
String toString() {
    return 'CustomListener(id: $id, name: $name, enabled: $enabled, type: $type, port: $port, allowLan: $allowLan, targetMode: $targetMode, targetProxy: $targetProxy, bypassCn: $bypassCn, rules: $rules)';
}


}

/// @nodoc
abstract mixin class _$CustomListenerCopyWith<$Res> implements $CustomListenerCopyWith<$Res> {
  factory _$CustomListenerCopyWith(_CustomListener value, $Res Function(_CustomListener) _then) = __$CustomListenerCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool enabled, ProxyListenerType type, int port, bool allowLan, ListenerTargetMode targetMode, String? targetProxy, bool bypassCn, List<ListenerPortRule> rules
});




}
/// @nodoc
class __$CustomListenerCopyWithImpl<$Res>
    implements _$CustomListenerCopyWith<$Res> {
  __$CustomListenerCopyWithImpl(this._self, this._then);

  final _CustomListener _self;
  final $Res Function(_CustomListener) _then;

/// Create a copy of CustomListener
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? enabled = null,Object? type = null,Object? port = null,Object? allowLan = null,Object? targetMode = null,Object? targetProxy = freezed,Object? bypassCn = null,Object? rules = null,}) {
  return _then(_CustomListener(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ProxyListenerType,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,allowLan: null == allowLan ? _self.allowLan : allowLan // ignore: cast_nullable_to_non_nullable
as bool,targetMode: null == targetMode ? _self.targetMode : targetMode // ignore: cast_nullable_to_non_nullable
as ListenerTargetMode,targetProxy: freezed == targetProxy ? _self.targetProxy : targetProxy // ignore: cast_nullable_to_non_nullable
as String?,bypassCn: null == bypassCn ? _self.bypassCn : bypassCn // ignore: cast_nullable_to_non_nullable
as bool,rules: null == rules ? _self._rules : rules // ignore: cast_nullable_to_non_nullable
as List<ListenerPortRule>,
  ));
}


}


/// @nodoc
mixin _$ListenerStat {

 String get name; bool get running; String get address; int get up; int get down;@JsonKey(name: 'total-up') int get totalUp;@JsonKey(name: 'total-down') int get totalDown; int get connections;
/// Create a copy of ListenerStat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListenerStatCopyWith<ListenerStat> get copyWith => _$ListenerStatCopyWithImpl<ListenerStat>(this as ListenerStat, _$identity);

  /// Serializes this ListenerStat to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ListenerStat;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListenerStat&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.running, _this.running) || other.running == _this.running)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.up, _this.up) || other.up == _this.up)&&(identical(other.down, _this.down) || other.down == _this.down)&&(identical(other.totalUp, _this.totalUp) || other.totalUp == _this.totalUp)&&(identical(other.totalDown, _this.totalDown) || other.totalDown == _this.totalDown)&&(identical(other.connections, _this.connections) || other.connections == _this.connections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ListenerStat;
  return Object.hash(runtimeType,_this.name,_this.running,_this.address,_this.up,_this.down,_this.totalUp,_this.totalDown,_this.connections);
}

@override
String toString() {
  final _this = this as ListenerStat;
  return 'ListenerStat(name: ${_this.name}, running: ${_this.running}, address: ${_this.address}, up: ${_this.up}, down: ${_this.down}, totalUp: ${_this.totalUp}, totalDown: ${_this.totalDown}, connections: ${_this.connections})';
}


}

/// @nodoc
abstract mixin class $ListenerStatCopyWith<$Res>  {
  factory $ListenerStatCopyWith(ListenerStat value, $Res Function(ListenerStat) _then) = _$ListenerStatCopyWithImpl;
@useResult
$Res call({
 String name, bool running, String address, int up, int down,@JsonKey(name: 'total-up') int totalUp,@JsonKey(name: 'total-down') int totalDown, int connections
});




}
/// @nodoc
class _$ListenerStatCopyWithImpl<$Res>
    implements $ListenerStatCopyWith<$Res> {
  _$ListenerStatCopyWithImpl(this._self, this._then);

  final ListenerStat _self;
  final $Res Function(ListenerStat) _then;

/// Create a copy of ListenerStat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? running = null,Object? address = null,Object? up = null,Object? down = null,Object? totalUp = null,Object? totalDown = null,Object? connections = null,}) {
  return _then(ListenerStat(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,up: null == up ? _self.up : up // ignore: cast_nullable_to_non_nullable
as int,down: null == down ? _self.down : down // ignore: cast_nullable_to_non_nullable
as int,totalUp: null == totalUp ? _self.totalUp : totalUp // ignore: cast_nullable_to_non_nullable
as int,totalDown: null == totalDown ? _self.totalDown : totalDown // ignore: cast_nullable_to_non_nullable
as int,connections: null == connections ? _self.connections : connections // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ListenerStat].
extension ListenerStatPatterns on ListenerStat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListenerStat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListenerStat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListenerStat value)  $default,){
final _that = this;
switch (_that) {
case _ListenerStat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListenerStat value)?  $default,){
final _that = this;
switch (_that) {
case _ListenerStat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  bool running,  String address,  int up,  int down, @JsonKey(name: 'total-up')  int totalUp, @JsonKey(name: 'total-down')  int totalDown,  int connections)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListenerStat() when $default != null:
return $default(_that.name,_that.running,_that.address,_that.up,_that.down,_that.totalUp,_that.totalDown,_that.connections);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  bool running,  String address,  int up,  int down, @JsonKey(name: 'total-up')  int totalUp, @JsonKey(name: 'total-down')  int totalDown,  int connections)  $default,) {final _that = this;
switch (_that) {
case _ListenerStat():
return $default(_that.name,_that.running,_that.address,_that.up,_that.down,_that.totalUp,_that.totalDown,_that.connections);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  bool running,  String address,  int up,  int down, @JsonKey(name: 'total-up')  int totalUp, @JsonKey(name: 'total-down')  int totalDown,  int connections)?  $default,) {final _that = this;
switch (_that) {
case _ListenerStat() when $default != null:
return $default(_that.name,_that.running,_that.address,_that.up,_that.down,_that.totalUp,_that.totalDown,_that.connections);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListenerStat implements ListenerStat {
  const _ListenerStat({required this.name, this.running = false, this.address = '', this.up = 0, this.down = 0, @JsonKey(name: 'total-up') this.totalUp = 0, @JsonKey(name: 'total-down') this.totalDown = 0, this.connections = 0});
  factory _ListenerStat.fromJson(Map<String, dynamic> json) => _$ListenerStatFromJson(json);

@override final  String name;
@override@JsonKey() final  bool running;
@override@JsonKey() final  String address;
@override@JsonKey() final  int up;
@override@JsonKey() final  int down;
@override@JsonKey(name: 'total-up') final  int totalUp;
@override@JsonKey(name: 'total-down') final  int totalDown;
@override@JsonKey() final  int connections;

/// Create a copy of ListenerStat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListenerStatCopyWith<_ListenerStat> get copyWith => __$ListenerStatCopyWithImpl<_ListenerStat>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListenerStatToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListenerStat&&(identical(other.name, name) || other.name == name)&&(identical(other.running, running) || other.running == running)&&(identical(other.address, address) || other.address == address)&&(identical(other.up, up) || other.up == up)&&(identical(other.down, down) || other.down == down)&&(identical(other.totalUp, totalUp) || other.totalUp == totalUp)&&(identical(other.totalDown, totalDown) || other.totalDown == totalDown)&&(identical(other.connections, connections) || other.connections == connections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,running,address,up,down,totalUp,totalDown,connections);
}

@override
String toString() {
    return 'ListenerStat(name: $name, running: $running, address: $address, up: $up, down: $down, totalUp: $totalUp, totalDown: $totalDown, connections: $connections)';
}


}

/// @nodoc
abstract mixin class _$ListenerStatCopyWith<$Res> implements $ListenerStatCopyWith<$Res> {
  factory _$ListenerStatCopyWith(_ListenerStat value, $Res Function(_ListenerStat) _then) = __$ListenerStatCopyWithImpl;
@override @useResult
$Res call({
 String name, bool running, String address, int up, int down,@JsonKey(name: 'total-up') int totalUp,@JsonKey(name: 'total-down') int totalDown, int connections
});




}
/// @nodoc
class __$ListenerStatCopyWithImpl<$Res>
    implements _$ListenerStatCopyWith<$Res> {
  __$ListenerStatCopyWithImpl(this._self, this._then);

  final _ListenerStat _self;
  final $Res Function(_ListenerStat) _then;

/// Create a copy of ListenerStat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? running = null,Object? address = null,Object? up = null,Object? down = null,Object? totalUp = null,Object? totalDown = null,Object? connections = null,}) {
  return _then(_ListenerStat(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,up: null == up ? _self.up : up // ignore: cast_nullable_to_non_nullable
as int,down: null == down ? _self.down : down // ignore: cast_nullable_to_non_nullable
as int,totalUp: null == totalUp ? _self.totalUp : totalUp // ignore: cast_nullable_to_non_nullable
as int,totalDown: null == totalDown ? _self.totalDown : totalDown // ignore: cast_nullable_to_non_nullable
as int,connections: null == connections ? _self.connections : connections // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ProcessEntry {

 String get pattern; ProcessMatchKind get kind;
/// Create a copy of ProcessEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcessEntryCopyWith<ProcessEntry> get copyWith => _$ProcessEntryCopyWithImpl<ProcessEntry>(this as ProcessEntry, _$identity);

  /// Serializes this ProcessEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProcessEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcessEntry&&(identical(other.pattern, _this.pattern) || other.pattern == _this.pattern)&&(identical(other.kind, _this.kind) || other.kind == _this.kind));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProcessEntry;
  return Object.hash(runtimeType,_this.pattern,_this.kind);
}

@override
String toString() {
  final _this = this as ProcessEntry;
  return 'ProcessEntry(pattern: ${_this.pattern}, kind: ${_this.kind})';
}


}

/// @nodoc
abstract mixin class $ProcessEntryCopyWith<$Res>  {
  factory $ProcessEntryCopyWith(ProcessEntry value, $Res Function(ProcessEntry) _then) = _$ProcessEntryCopyWithImpl;
@useResult
$Res call({
 String pattern, ProcessMatchKind kind
});




}
/// @nodoc
class _$ProcessEntryCopyWithImpl<$Res>
    implements $ProcessEntryCopyWith<$Res> {
  _$ProcessEntryCopyWithImpl(this._self, this._then);

  final ProcessEntry _self;
  final $Res Function(ProcessEntry) _then;

/// Create a copy of ProcessEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pattern = null,Object? kind = null,}) {
  return _then(ProcessEntry(
pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ProcessMatchKind,
  ));
}

}


/// Adds pattern-matching-related methods to [ProcessEntry].
extension ProcessEntryPatterns on ProcessEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcessEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcessEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcessEntry value)  $default,){
final _that = this;
switch (_that) {
case _ProcessEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcessEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ProcessEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pattern,  ProcessMatchKind kind)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProcessEntry() when $default != null:
return $default(_that.pattern,_that.kind);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pattern,  ProcessMatchKind kind)  $default,) {final _that = this;
switch (_that) {
case _ProcessEntry():
return $default(_that.pattern,_that.kind);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pattern,  ProcessMatchKind kind)?  $default,) {final _that = this;
switch (_that) {
case _ProcessEntry() when $default != null:
return $default(_that.pattern,_that.kind);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProcessEntry implements ProcessEntry {
  const _ProcessEntry({required this.pattern, this.kind = ProcessMatchKind.name});
  factory _ProcessEntry.fromJson(Map<String, dynamic> json) => _$ProcessEntryFromJson(json);

@override final  String pattern;
@override@JsonKey() final  ProcessMatchKind kind;

/// Create a copy of ProcessEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcessEntryCopyWith<_ProcessEntry> get copyWith => __$ProcessEntryCopyWithImpl<_ProcessEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProcessEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcessEntry&&(identical(other.pattern, pattern) || other.pattern == pattern)&&(identical(other.kind, kind) || other.kind == kind));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pattern,kind);
}

@override
String toString() {
    return 'ProcessEntry(pattern: $pattern, kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$ProcessEntryCopyWith<$Res> implements $ProcessEntryCopyWith<$Res> {
  factory _$ProcessEntryCopyWith(_ProcessEntry value, $Res Function(_ProcessEntry) _then) = __$ProcessEntryCopyWithImpl;
@override @useResult
$Res call({
 String pattern, ProcessMatchKind kind
});




}
/// @nodoc
class __$ProcessEntryCopyWithImpl<$Res>
    implements _$ProcessEntryCopyWith<$Res> {
  __$ProcessEntryCopyWithImpl(this._self, this._then);

  final _ProcessEntry _self;
  final $Res Function(_ProcessEntry) _then;

/// Create a copy of ProcessEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pattern = null,Object? kind = null,}) {
  return _then(_ProcessEntry(
pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ProcessMatchKind,
  ));
}


}


/// @nodoc
mixin _$ProcessRule {

 String get id; String get name; bool get enabled; List<ProcessEntry> get processes; ProcessTargetKind get targetKind; String? get targetValue; ProcessFaultPolicy get onFault; bool get resetOnChange; List<String> get learnedPaths; String? get aiAppId; String? get appTargetKind; String? get appTargetValue; String? get appInstallDir;
/// Create a copy of ProcessRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcessRuleCopyWith<ProcessRule> get copyWith => _$ProcessRuleCopyWithImpl<ProcessRule>(this as ProcessRule, _$identity);

  /// Serializes this ProcessRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProcessRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcessRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&const DeepCollectionEquality().equals(other.processes, _this.processes)&&(identical(other.targetKind, _this.targetKind) || other.targetKind == _this.targetKind)&&(identical(other.targetValue, _this.targetValue) || other.targetValue == _this.targetValue)&&(identical(other.onFault, _this.onFault) || other.onFault == _this.onFault)&&(identical(other.resetOnChange, _this.resetOnChange) || other.resetOnChange == _this.resetOnChange)&&const DeepCollectionEquality().equals(other.learnedPaths, _this.learnedPaths)&&(identical(other.aiAppId, _this.aiAppId) || other.aiAppId == _this.aiAppId)&&(identical(other.appTargetKind, _this.appTargetKind) || other.appTargetKind == _this.appTargetKind)&&(identical(other.appTargetValue, _this.appTargetValue) || other.appTargetValue == _this.appTargetValue)&&(identical(other.appInstallDir, _this.appInstallDir) || other.appInstallDir == _this.appInstallDir));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProcessRule;
  return Object.hash(runtimeType,_this.id,_this.name,_this.enabled,const DeepCollectionEquality().hash(_this.processes),_this.targetKind,_this.targetValue,_this.onFault,_this.resetOnChange,const DeepCollectionEquality().hash(_this.learnedPaths),_this.aiAppId,_this.appTargetKind,_this.appTargetValue,_this.appInstallDir);
}

@override
String toString() {
  final _this = this as ProcessRule;
  return 'ProcessRule(id: ${_this.id}, name: ${_this.name}, enabled: ${_this.enabled}, processes: ${_this.processes}, targetKind: ${_this.targetKind}, targetValue: ${_this.targetValue}, onFault: ${_this.onFault}, resetOnChange: ${_this.resetOnChange}, learnedPaths: ${_this.learnedPaths}, aiAppId: ${_this.aiAppId}, appTargetKind: ${_this.appTargetKind}, appTargetValue: ${_this.appTargetValue}, appInstallDir: ${_this.appInstallDir})';
}


}

/// @nodoc
abstract mixin class $ProcessRuleCopyWith<$Res>  {
  factory $ProcessRuleCopyWith(ProcessRule value, $Res Function(ProcessRule) _then) = _$ProcessRuleCopyWithImpl;
@useResult
$Res call({
 String id, String name, bool enabled, List<ProcessEntry> processes, ProcessTargetKind targetKind, String? targetValue, ProcessFaultPolicy onFault, bool resetOnChange, List<String> learnedPaths, String? aiAppId, String? appTargetKind, String? appTargetValue, String? appInstallDir
});




}
/// @nodoc
class _$ProcessRuleCopyWithImpl<$Res>
    implements $ProcessRuleCopyWith<$Res> {
  _$ProcessRuleCopyWithImpl(this._self, this._then);

  final ProcessRule _self;
  final $Res Function(ProcessRule) _then;

/// Create a copy of ProcessRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? enabled = null,Object? processes = null,Object? targetKind = null,Object? targetValue = freezed,Object? onFault = null,Object? resetOnChange = null,Object? learnedPaths = null,Object? aiAppId = freezed,Object? appTargetKind = freezed,Object? appTargetValue = freezed,Object? appInstallDir = freezed,}) {
  return _then(ProcessRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,processes: null == processes ? _self.processes : processes // ignore: cast_nullable_to_non_nullable
as List<ProcessEntry>,targetKind: null == targetKind ? _self.targetKind : targetKind // ignore: cast_nullable_to_non_nullable
as ProcessTargetKind,targetValue: freezed == targetValue ? _self.targetValue : targetValue // ignore: cast_nullable_to_non_nullable
as String?,onFault: null == onFault ? _self.onFault : onFault // ignore: cast_nullable_to_non_nullable
as ProcessFaultPolicy,resetOnChange: null == resetOnChange ? _self.resetOnChange : resetOnChange // ignore: cast_nullable_to_non_nullable
as bool,learnedPaths: null == learnedPaths ? _self.learnedPaths : learnedPaths // ignore: cast_nullable_to_non_nullable
as List<String>,aiAppId: freezed == aiAppId ? _self.aiAppId : aiAppId // ignore: cast_nullable_to_non_nullable
as String?,appTargetKind: freezed == appTargetKind ? _self.appTargetKind : appTargetKind // ignore: cast_nullable_to_non_nullable
as String?,appTargetValue: freezed == appTargetValue ? _self.appTargetValue : appTargetValue // ignore: cast_nullable_to_non_nullable
as String?,appInstallDir: freezed == appInstallDir ? _self.appInstallDir : appInstallDir // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProcessRule].
extension ProcessRulePatterns on ProcessRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcessRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcessRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcessRule value)  $default,){
final _that = this;
switch (_that) {
case _ProcessRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcessRule value)?  $default,){
final _that = this;
switch (_that) {
case _ProcessRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  bool enabled,  List<ProcessEntry> processes,  ProcessTargetKind targetKind,  String? targetValue,  ProcessFaultPolicy onFault,  bool resetOnChange,  List<String> learnedPaths,  String? aiAppId,  String? appTargetKind,  String? appTargetValue,  String? appInstallDir)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProcessRule() when $default != null:
return $default(_that.id,_that.name,_that.enabled,_that.processes,_that.targetKind,_that.targetValue,_that.onFault,_that.resetOnChange,_that.learnedPaths,_that.aiAppId,_that.appTargetKind,_that.appTargetValue,_that.appInstallDir);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  bool enabled,  List<ProcessEntry> processes,  ProcessTargetKind targetKind,  String? targetValue,  ProcessFaultPolicy onFault,  bool resetOnChange,  List<String> learnedPaths,  String? aiAppId,  String? appTargetKind,  String? appTargetValue,  String? appInstallDir)  $default,) {final _that = this;
switch (_that) {
case _ProcessRule():
return $default(_that.id,_that.name,_that.enabled,_that.processes,_that.targetKind,_that.targetValue,_that.onFault,_that.resetOnChange,_that.learnedPaths,_that.aiAppId,_that.appTargetKind,_that.appTargetValue,_that.appInstallDir);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  bool enabled,  List<ProcessEntry> processes,  ProcessTargetKind targetKind,  String? targetValue,  ProcessFaultPolicy onFault,  bool resetOnChange,  List<String> learnedPaths,  String? aiAppId,  String? appTargetKind,  String? appTargetValue,  String? appInstallDir)?  $default,) {final _that = this;
switch (_that) {
case _ProcessRule() when $default != null:
return $default(_that.id,_that.name,_that.enabled,_that.processes,_that.targetKind,_that.targetValue,_that.onFault,_that.resetOnChange,_that.learnedPaths,_that.aiAppId,_that.appTargetKind,_that.appTargetValue,_that.appInstallDir);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProcessRule implements ProcessRule {
  const _ProcessRule({required this.id, required this.name, this.enabled = true,  List<ProcessEntry> processes = const [], this.targetKind = ProcessTargetKind.defaultProxy, this.targetValue, this.onFault = ProcessFaultPolicy.direct, this.resetOnChange = true,  List<String> learnedPaths = const [], this.aiAppId, this.appTargetKind, this.appTargetValue, this.appInstallDir}): _processes = processes,_learnedPaths = learnedPaths;
  factory _ProcessRule.fromJson(Map<String, dynamic> json) => _$ProcessRuleFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  bool enabled;
 final  List<ProcessEntry> _processes;
@override@JsonKey() List<ProcessEntry> get processes {
  if (_processes is EqualUnmodifiableListView) return _processes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_processes);
}

@override@JsonKey() final  ProcessTargetKind targetKind;
@override final  String? targetValue;
@override@JsonKey() final  ProcessFaultPolicy onFault;
@override@JsonKey() final  bool resetOnChange;
 final  List<String> _learnedPaths;
@override@JsonKey() List<String> get learnedPaths {
  if (_learnedPaths is EqualUnmodifiableListView) return _learnedPaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_learnedPaths);
}

@override final  String? aiAppId;
@override final  String? appTargetKind;
@override final  String? appTargetValue;
@override final  String? appInstallDir;

/// Create a copy of ProcessRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcessRuleCopyWith<_ProcessRule> get copyWith => __$ProcessRuleCopyWithImpl<_ProcessRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProcessRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcessRule&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&const DeepCollectionEquality().equals(other.processes, _processes)&&(identical(other.targetKind, targetKind) || other.targetKind == targetKind)&&(identical(other.targetValue, targetValue) || other.targetValue == targetValue)&&(identical(other.onFault, onFault) || other.onFault == onFault)&&(identical(other.resetOnChange, resetOnChange) || other.resetOnChange == resetOnChange)&&const DeepCollectionEquality().equals(other.learnedPaths, _learnedPaths)&&(identical(other.aiAppId, aiAppId) || other.aiAppId == aiAppId)&&(identical(other.appTargetKind, appTargetKind) || other.appTargetKind == appTargetKind)&&(identical(other.appTargetValue, appTargetValue) || other.appTargetValue == appTargetValue)&&(identical(other.appInstallDir, appInstallDir) || other.appInstallDir == appInstallDir));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,enabled,const DeepCollectionEquality().hash(_processes),targetKind,targetValue,onFault,resetOnChange,const DeepCollectionEquality().hash(_learnedPaths),aiAppId,appTargetKind,appTargetValue,appInstallDir);
}

@override
String toString() {
    return 'ProcessRule(id: $id, name: $name, enabled: $enabled, processes: $processes, targetKind: $targetKind, targetValue: $targetValue, onFault: $onFault, resetOnChange: $resetOnChange, learnedPaths: $learnedPaths, aiAppId: $aiAppId, appTargetKind: $appTargetKind, appTargetValue: $appTargetValue, appInstallDir: $appInstallDir)';
}


}

/// @nodoc
abstract mixin class _$ProcessRuleCopyWith<$Res> implements $ProcessRuleCopyWith<$Res> {
  factory _$ProcessRuleCopyWith(_ProcessRule value, $Res Function(_ProcessRule) _then) = __$ProcessRuleCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool enabled, List<ProcessEntry> processes, ProcessTargetKind targetKind, String? targetValue, ProcessFaultPolicy onFault, bool resetOnChange, List<String> learnedPaths, String? aiAppId, String? appTargetKind, String? appTargetValue, String? appInstallDir
});




}
/// @nodoc
class __$ProcessRuleCopyWithImpl<$Res>
    implements _$ProcessRuleCopyWith<$Res> {
  __$ProcessRuleCopyWithImpl(this._self, this._then);

  final _ProcessRule _self;
  final $Res Function(_ProcessRule) _then;

/// Create a copy of ProcessRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? enabled = null,Object? processes = null,Object? targetKind = null,Object? targetValue = freezed,Object? onFault = null,Object? resetOnChange = null,Object? learnedPaths = null,Object? aiAppId = freezed,Object? appTargetKind = freezed,Object? appTargetValue = freezed,Object? appInstallDir = freezed,}) {
  return _then(_ProcessRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,processes: null == processes ? _self._processes : processes // ignore: cast_nullable_to_non_nullable
as List<ProcessEntry>,targetKind: null == targetKind ? _self.targetKind : targetKind // ignore: cast_nullable_to_non_nullable
as ProcessTargetKind,targetValue: freezed == targetValue ? _self.targetValue : targetValue // ignore: cast_nullable_to_non_nullable
as String?,onFault: null == onFault ? _self.onFault : onFault // ignore: cast_nullable_to_non_nullable
as ProcessFaultPolicy,resetOnChange: null == resetOnChange ? _self.resetOnChange : resetOnChange // ignore: cast_nullable_to_non_nullable
as bool,learnedPaths: null == learnedPaths ? _self._learnedPaths : learnedPaths // ignore: cast_nullable_to_non_nullable
as List<String>,aiAppId: freezed == aiAppId ? _self.aiAppId : aiAppId // ignore: cast_nullable_to_non_nullable
as String?,appTargetKind: freezed == appTargetKind ? _self.appTargetKind : appTargetKind // ignore: cast_nullable_to_non_nullable
as String?,appTargetValue: freezed == appTargetValue ? _self.appTargetValue : appTargetValue // ignore: cast_nullable_to_non_nullable
as String?,appInstallDir: freezed == appInstallDir ? _self.appInstallDir : appInstallDir // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ProcessRoutingConfig {

 bool get enabled; List<ProcessRule> get rules;
/// Create a copy of ProcessRoutingConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcessRoutingConfigCopyWith<ProcessRoutingConfig> get copyWith => _$ProcessRoutingConfigCopyWithImpl<ProcessRoutingConfig>(this as ProcessRoutingConfig, _$identity);

  /// Serializes this ProcessRoutingConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProcessRoutingConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcessRoutingConfig&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&const DeepCollectionEquality().equals(other.rules, _this.rules));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProcessRoutingConfig;
  return Object.hash(runtimeType,_this.enabled,const DeepCollectionEquality().hash(_this.rules));
}

@override
String toString() {
  final _this = this as ProcessRoutingConfig;
  return 'ProcessRoutingConfig(enabled: ${_this.enabled}, rules: ${_this.rules})';
}


}

/// @nodoc
abstract mixin class $ProcessRoutingConfigCopyWith<$Res>  {
  factory $ProcessRoutingConfigCopyWith(ProcessRoutingConfig value, $Res Function(ProcessRoutingConfig) _then) = _$ProcessRoutingConfigCopyWithImpl;
@useResult
$Res call({
 bool enabled, List<ProcessRule> rules
});




}
/// @nodoc
class _$ProcessRoutingConfigCopyWithImpl<$Res>
    implements $ProcessRoutingConfigCopyWith<$Res> {
  _$ProcessRoutingConfigCopyWithImpl(this._self, this._then);

  final ProcessRoutingConfig _self;
  final $Res Function(ProcessRoutingConfig) _then;

/// Create a copy of ProcessRoutingConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? rules = null,}) {
  return _then(ProcessRoutingConfig(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as List<ProcessRule>,
  ));
}

}


/// Adds pattern-matching-related methods to [ProcessRoutingConfig].
extension ProcessRoutingConfigPatterns on ProcessRoutingConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcessRoutingConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcessRoutingConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcessRoutingConfig value)  $default,){
final _that = this;
switch (_that) {
case _ProcessRoutingConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcessRoutingConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ProcessRoutingConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  List<ProcessRule> rules)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProcessRoutingConfig() when $default != null:
return $default(_that.enabled,_that.rules);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  List<ProcessRule> rules)  $default,) {final _that = this;
switch (_that) {
case _ProcessRoutingConfig():
return $default(_that.enabled,_that.rules);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  List<ProcessRule> rules)?  $default,) {final _that = this;
switch (_that) {
case _ProcessRoutingConfig() when $default != null:
return $default(_that.enabled,_that.rules);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProcessRoutingConfig implements ProcessRoutingConfig {
  const _ProcessRoutingConfig({this.enabled = false,  List<ProcessRule> rules = const []}): _rules = rules;
  factory _ProcessRoutingConfig.fromJson(Map<String, dynamic> json) => _$ProcessRoutingConfigFromJson(json);

@override@JsonKey() final  bool enabled;
 final  List<ProcessRule> _rules;
@override@JsonKey() List<ProcessRule> get rules {
  if (_rules is EqualUnmodifiableListView) return _rules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rules);
}


/// Create a copy of ProcessRoutingConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcessRoutingConfigCopyWith<_ProcessRoutingConfig> get copyWith => __$ProcessRoutingConfigCopyWithImpl<_ProcessRoutingConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProcessRoutingConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcessRoutingConfig&&(identical(other.enabled, enabled) || other.enabled == enabled)&&const DeepCollectionEquality().equals(other.rules, _rules));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,const DeepCollectionEquality().hash(_rules));
}

@override
String toString() {
    return 'ProcessRoutingConfig(enabled: $enabled, rules: $rules)';
}


}

/// @nodoc
abstract mixin class _$ProcessRoutingConfigCopyWith<$Res> implements $ProcessRoutingConfigCopyWith<$Res> {
  factory _$ProcessRoutingConfigCopyWith(_ProcessRoutingConfig value, $Res Function(_ProcessRoutingConfig) _then) = __$ProcessRoutingConfigCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, List<ProcessRule> rules
});




}
/// @nodoc
class __$ProcessRoutingConfigCopyWithImpl<$Res>
    implements _$ProcessRoutingConfigCopyWith<$Res> {
  __$ProcessRoutingConfigCopyWithImpl(this._self, this._then);

  final _ProcessRoutingConfig _self;
  final $Res Function(_ProcessRoutingConfig) _then;

/// Create a copy of ProcessRoutingConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? rules = null,}) {
  return _then(_ProcessRoutingConfig(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,rules: null == rules ? _self._rules : rules // ignore: cast_nullable_to_non_nullable
as List<ProcessRule>,
  ));
}


}

/// @nodoc
mixin _$ListenerYamlPlan {

 List<Map<String, dynamic>> get listeners; Map<String, List<String>> get subRules; Map<String, int> get hiddenRulePorts; bool get overrideMixedPortToZero;
/// Create a copy of ListenerYamlPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListenerYamlPlanCopyWith<ListenerYamlPlan> get copyWith => _$ListenerYamlPlanCopyWithImpl<ListenerYamlPlan>(this as ListenerYamlPlan, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ListenerYamlPlan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListenerYamlPlan&&const DeepCollectionEquality().equals(other.listeners, _this.listeners)&&const DeepCollectionEquality().equals(other.subRules, _this.subRules)&&const DeepCollectionEquality().equals(other.hiddenRulePorts, _this.hiddenRulePorts)&&(identical(other.overrideMixedPortToZero, _this.overrideMixedPortToZero) || other.overrideMixedPortToZero == _this.overrideMixedPortToZero));
}


@override
int get hashCode {
  final _this = this as ListenerYamlPlan;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.listeners),const DeepCollectionEquality().hash(_this.subRules),const DeepCollectionEquality().hash(_this.hiddenRulePorts),_this.overrideMixedPortToZero);
}

@override
String toString() {
  final _this = this as ListenerYamlPlan;
  return 'ListenerYamlPlan(listeners: ${_this.listeners}, subRules: ${_this.subRules}, hiddenRulePorts: ${_this.hiddenRulePorts}, overrideMixedPortToZero: ${_this.overrideMixedPortToZero})';
}


}

/// @nodoc
abstract mixin class $ListenerYamlPlanCopyWith<$Res>  {
  factory $ListenerYamlPlanCopyWith(ListenerYamlPlan value, $Res Function(ListenerYamlPlan) _then) = _$ListenerYamlPlanCopyWithImpl;
@useResult
$Res call({
 List<Map<String, dynamic>> listeners, Map<String, List<String>> subRules, Map<String, int> hiddenRulePorts, bool overrideMixedPortToZero
});




}
/// @nodoc
class _$ListenerYamlPlanCopyWithImpl<$Res>
    implements $ListenerYamlPlanCopyWith<$Res> {
  _$ListenerYamlPlanCopyWithImpl(this._self, this._then);

  final ListenerYamlPlan _self;
  final $Res Function(ListenerYamlPlan) _then;

/// Create a copy of ListenerYamlPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? listeners = null,Object? subRules = null,Object? hiddenRulePorts = null,Object? overrideMixedPortToZero = null,}) {
  return _then(ListenerYamlPlan(
listeners: null == listeners ? _self.listeners : listeners // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,subRules: null == subRules ? _self.subRules : subRules // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,hiddenRulePorts: null == hiddenRulePorts ? _self.hiddenRulePorts : hiddenRulePorts // ignore: cast_nullable_to_non_nullable
as Map<String, int>,overrideMixedPortToZero: null == overrideMixedPortToZero ? _self.overrideMixedPortToZero : overrideMixedPortToZero // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ListenerYamlPlan].
extension ListenerYamlPlanPatterns on ListenerYamlPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListenerYamlPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListenerYamlPlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListenerYamlPlan value)  $default,){
final _that = this;
switch (_that) {
case _ListenerYamlPlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListenerYamlPlan value)?  $default,){
final _that = this;
switch (_that) {
case _ListenerYamlPlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Map<String, dynamic>> listeners,  Map<String, List<String>> subRules,  Map<String, int> hiddenRulePorts,  bool overrideMixedPortToZero)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListenerYamlPlan() when $default != null:
return $default(_that.listeners,_that.subRules,_that.hiddenRulePorts,_that.overrideMixedPortToZero);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Map<String, dynamic>> listeners,  Map<String, List<String>> subRules,  Map<String, int> hiddenRulePorts,  bool overrideMixedPortToZero)  $default,) {final _that = this;
switch (_that) {
case _ListenerYamlPlan():
return $default(_that.listeners,_that.subRules,_that.hiddenRulePorts,_that.overrideMixedPortToZero);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Map<String, dynamic>> listeners,  Map<String, List<String>> subRules,  Map<String, int> hiddenRulePorts,  bool overrideMixedPortToZero)?  $default,) {final _that = this;
switch (_that) {
case _ListenerYamlPlan() when $default != null:
return $default(_that.listeners,_that.subRules,_that.hiddenRulePorts,_that.overrideMixedPortToZero);case _:
  return null;

}
}

}

/// @nodoc


class _ListenerYamlPlan implements ListenerYamlPlan {
  const _ListenerYamlPlan({ List<Map<String, dynamic>> listeners = const [],  Map<String, List<String>> subRules = const {},  Map<String, int> hiddenRulePorts = const {}, this.overrideMixedPortToZero = false}): _listeners = listeners,_subRules = subRules,_hiddenRulePorts = hiddenRulePorts;
  

 final  List<Map<String, dynamic>> _listeners;
@override@JsonKey() List<Map<String, dynamic>> get listeners {
  if (_listeners is EqualUnmodifiableListView) return _listeners;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_listeners);
}

 final  Map<String, List<String>> _subRules;
@override@JsonKey() Map<String, List<String>> get subRules {
  if (_subRules is EqualUnmodifiableMapView) return _subRules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_subRules);
}

 final  Map<String, int> _hiddenRulePorts;
@override@JsonKey() Map<String, int> get hiddenRulePorts {
  if (_hiddenRulePorts is EqualUnmodifiableMapView) return _hiddenRulePorts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_hiddenRulePorts);
}

@override@JsonKey() final  bool overrideMixedPortToZero;

/// Create a copy of ListenerYamlPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListenerYamlPlanCopyWith<_ListenerYamlPlan> get copyWith => __$ListenerYamlPlanCopyWithImpl<_ListenerYamlPlan>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListenerYamlPlan&&const DeepCollectionEquality().equals(other.listeners, _listeners)&&const DeepCollectionEquality().equals(other.subRules, _subRules)&&const DeepCollectionEquality().equals(other.hiddenRulePorts, _hiddenRulePorts)&&(identical(other.overrideMixedPortToZero, overrideMixedPortToZero) || other.overrideMixedPortToZero == overrideMixedPortToZero));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_listeners),const DeepCollectionEquality().hash(_subRules),const DeepCollectionEquality().hash(_hiddenRulePorts),overrideMixedPortToZero);
}

@override
String toString() {
    return 'ListenerYamlPlan(listeners: $listeners, subRules: $subRules, hiddenRulePorts: $hiddenRulePorts, overrideMixedPortToZero: $overrideMixedPortToZero)';
}


}

/// @nodoc
abstract mixin class _$ListenerYamlPlanCopyWith<$Res> implements $ListenerYamlPlanCopyWith<$Res> {
  factory _$ListenerYamlPlanCopyWith(_ListenerYamlPlan value, $Res Function(_ListenerYamlPlan) _then) = __$ListenerYamlPlanCopyWithImpl;
@override @useResult
$Res call({
 List<Map<String, dynamic>> listeners, Map<String, List<String>> subRules, Map<String, int> hiddenRulePorts, bool overrideMixedPortToZero
});




}
/// @nodoc
class __$ListenerYamlPlanCopyWithImpl<$Res>
    implements _$ListenerYamlPlanCopyWith<$Res> {
  __$ListenerYamlPlanCopyWithImpl(this._self, this._then);

  final _ListenerYamlPlan _self;
  final $Res Function(_ListenerYamlPlan) _then;

/// Create a copy of ListenerYamlPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? listeners = null,Object? subRules = null,Object? hiddenRulePorts = null,Object? overrideMixedPortToZero = null,}) {
  return _then(_ListenerYamlPlan(
listeners: null == listeners ? _self._listeners : listeners // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,subRules: null == subRules ? _self._subRules : subRules // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,hiddenRulePorts: null == hiddenRulePorts ? _self._hiddenRulePorts : hiddenRulePorts // ignore: cast_nullable_to_non_nullable
as Map<String, int>,overrideMixedPortToZero: null == overrideMixedPortToZero ? _self.overrideMixedPortToZero : overrideMixedPortToZero // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$RunningProcess {

 int get pid; String get name; String get exePath;
/// Create a copy of RunningProcess
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunningProcessCopyWith<RunningProcess> get copyWith => _$RunningProcessCopyWithImpl<RunningProcess>(this as RunningProcess, _$identity);

  /// Serializes this RunningProcess to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RunningProcess;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RunningProcess&&(identical(other.pid, _this.pid) || other.pid == _this.pid)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.exePath, _this.exePath) || other.exePath == _this.exePath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RunningProcess;
  return Object.hash(runtimeType,_this.pid,_this.name,_this.exePath);
}

@override
String toString() {
  final _this = this as RunningProcess;
  return 'RunningProcess(pid: ${_this.pid}, name: ${_this.name}, exePath: ${_this.exePath})';
}


}

/// @nodoc
abstract mixin class $RunningProcessCopyWith<$Res>  {
  factory $RunningProcessCopyWith(RunningProcess value, $Res Function(RunningProcess) _then) = _$RunningProcessCopyWithImpl;
@useResult
$Res call({
 int pid, String name, String exePath
});




}
/// @nodoc
class _$RunningProcessCopyWithImpl<$Res>
    implements $RunningProcessCopyWith<$Res> {
  _$RunningProcessCopyWithImpl(this._self, this._then);

  final RunningProcess _self;
  final $Res Function(RunningProcess) _then;

/// Create a copy of RunningProcess
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pid = null,Object? name = null,Object? exePath = null,}) {
  return _then(RunningProcess(
pid: null == pid ? _self.pid : pid // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exePath: null == exePath ? _self.exePath : exePath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RunningProcess].
extension RunningProcessPatterns on RunningProcess {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RunningProcess value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RunningProcess() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RunningProcess value)  $default,){
final _that = this;
switch (_that) {
case _RunningProcess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RunningProcess value)?  $default,){
final _that = this;
switch (_that) {
case _RunningProcess() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int pid,  String name,  String exePath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RunningProcess() when $default != null:
return $default(_that.pid,_that.name,_that.exePath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int pid,  String name,  String exePath)  $default,) {final _that = this;
switch (_that) {
case _RunningProcess():
return $default(_that.pid,_that.name,_that.exePath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int pid,  String name,  String exePath)?  $default,) {final _that = this;
switch (_that) {
case _RunningProcess() when $default != null:
return $default(_that.pid,_that.name,_that.exePath);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RunningProcess implements RunningProcess {
  const _RunningProcess({required this.pid, required this.name, required this.exePath});
  factory _RunningProcess.fromJson(Map<String, dynamic> json) => _$RunningProcessFromJson(json);

@override final  int pid;
@override final  String name;
@override final  String exePath;

/// Create a copy of RunningProcess
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RunningProcessCopyWith<_RunningProcess> get copyWith => __$RunningProcessCopyWithImpl<_RunningProcess>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RunningProcessToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RunningProcess&&(identical(other.pid, pid) || other.pid == pid)&&(identical(other.name, name) || other.name == name)&&(identical(other.exePath, exePath) || other.exePath == exePath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pid,name,exePath);
}

@override
String toString() {
    return 'RunningProcess(pid: $pid, name: $name, exePath: $exePath)';
}


}

/// @nodoc
abstract mixin class _$RunningProcessCopyWith<$Res> implements $RunningProcessCopyWith<$Res> {
  factory _$RunningProcessCopyWith(_RunningProcess value, $Res Function(_RunningProcess) _then) = __$RunningProcessCopyWithImpl;
@override @useResult
$Res call({
 int pid, String name, String exePath
});




}
/// @nodoc
class __$RunningProcessCopyWithImpl<$Res>
    implements _$RunningProcessCopyWith<$Res> {
  __$RunningProcessCopyWithImpl(this._self, this._then);

  final _RunningProcess _self;
  final $Res Function(_RunningProcess) _then;

/// Create a copy of RunningProcess
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pid = null,Object? name = null,Object? exePath = null,}) {
  return _then(_RunningProcess(
pid: null == pid ? _self.pid : pid // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exePath: null == exePath ? _self.exePath : exePath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ProcRuleRate {

 int get upBps; int get downBps;
/// Create a copy of ProcRuleRate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcRuleRateCopyWith<ProcRuleRate> get copyWith => _$ProcRuleRateCopyWithImpl<ProcRuleRate>(this as ProcRuleRate, _$identity);

  /// Serializes this ProcRuleRate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProcRuleRate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcRuleRate&&(identical(other.upBps, _this.upBps) || other.upBps == _this.upBps)&&(identical(other.downBps, _this.downBps) || other.downBps == _this.downBps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProcRuleRate;
  return Object.hash(runtimeType,_this.upBps,_this.downBps);
}

@override
String toString() {
  final _this = this as ProcRuleRate;
  return 'ProcRuleRate(upBps: ${_this.upBps}, downBps: ${_this.downBps})';
}


}

/// @nodoc
abstract mixin class $ProcRuleRateCopyWith<$Res>  {
  factory $ProcRuleRateCopyWith(ProcRuleRate value, $Res Function(ProcRuleRate) _then) = _$ProcRuleRateCopyWithImpl;
@useResult
$Res call({
 int upBps, int downBps
});




}
/// @nodoc
class _$ProcRuleRateCopyWithImpl<$Res>
    implements $ProcRuleRateCopyWith<$Res> {
  _$ProcRuleRateCopyWithImpl(this._self, this._then);

  final ProcRuleRate _self;
  final $Res Function(ProcRuleRate) _then;

/// Create a copy of ProcRuleRate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? upBps = null,Object? downBps = null,}) {
  return _then(ProcRuleRate(
upBps: null == upBps ? _self.upBps : upBps // ignore: cast_nullable_to_non_nullable
as int,downBps: null == downBps ? _self.downBps : downBps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProcRuleRate].
extension ProcRuleRatePatterns on ProcRuleRate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcRuleRate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcRuleRate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcRuleRate value)  $default,){
final _that = this;
switch (_that) {
case _ProcRuleRate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcRuleRate value)?  $default,){
final _that = this;
switch (_that) {
case _ProcRuleRate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int upBps,  int downBps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProcRuleRate() when $default != null:
return $default(_that.upBps,_that.downBps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int upBps,  int downBps)  $default,) {final _that = this;
switch (_that) {
case _ProcRuleRate():
return $default(_that.upBps,_that.downBps);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int upBps,  int downBps)?  $default,) {final _that = this;
switch (_that) {
case _ProcRuleRate() when $default != null:
return $default(_that.upBps,_that.downBps);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProcRuleRate implements ProcRuleRate {
  const _ProcRuleRate({this.upBps = 0, this.downBps = 0});
  factory _ProcRuleRate.fromJson(Map<String, dynamic> json) => _$ProcRuleRateFromJson(json);

@override@JsonKey() final  int upBps;
@override@JsonKey() final  int downBps;

/// Create a copy of ProcRuleRate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcRuleRateCopyWith<_ProcRuleRate> get copyWith => __$ProcRuleRateCopyWithImpl<_ProcRuleRate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProcRuleRateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcRuleRate&&(identical(other.upBps, upBps) || other.upBps == upBps)&&(identical(other.downBps, downBps) || other.downBps == downBps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,upBps,downBps);
}

@override
String toString() {
    return 'ProcRuleRate(upBps: $upBps, downBps: $downBps)';
}


}

/// @nodoc
abstract mixin class _$ProcRuleRateCopyWith<$Res> implements $ProcRuleRateCopyWith<$Res> {
  factory _$ProcRuleRateCopyWith(_ProcRuleRate value, $Res Function(_ProcRuleRate) _then) = __$ProcRuleRateCopyWithImpl;
@override @useResult
$Res call({
 int upBps, int downBps
});




}
/// @nodoc
class __$ProcRuleRateCopyWithImpl<$Res>
    implements _$ProcRuleRateCopyWith<$Res> {
  __$ProcRuleRateCopyWithImpl(this._self, this._then);

  final _ProcRuleRate _self;
  final $Res Function(_ProcRuleRate) _then;

/// Create a copy of ProcRuleRate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? upBps = null,Object? downBps = null,}) {
  return _then(_ProcRuleRate(
upBps: null == upBps ? _self.upBps : upBps // ignore: cast_nullable_to_non_nullable
as int,downBps: null == downBps ? _self.downBps : downBps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ProcFlow {

 int get pid;@JsonKey(name: 'rule_id') String? get ruleId;@JsonKey(name: 'exe_path') String? get exePath; String get host; int get port; bool get udp;@JsonKey(name: 'age_ms') int? get ageMs; int get sent; int get received;
/// Create a copy of ProcFlow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcFlowCopyWith<ProcFlow> get copyWith => _$ProcFlowCopyWithImpl<ProcFlow>(this as ProcFlow, _$identity);

  /// Serializes this ProcFlow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProcFlow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcFlow&&(identical(other.pid, _this.pid) || other.pid == _this.pid)&&(identical(other.ruleId, _this.ruleId) || other.ruleId == _this.ruleId)&&(identical(other.exePath, _this.exePath) || other.exePath == _this.exePath)&&(identical(other.host, _this.host) || other.host == _this.host)&&(identical(other.port, _this.port) || other.port == _this.port)&&(identical(other.udp, _this.udp) || other.udp == _this.udp)&&(identical(other.ageMs, _this.ageMs) || other.ageMs == _this.ageMs)&&(identical(other.sent, _this.sent) || other.sent == _this.sent)&&(identical(other.received, _this.received) || other.received == _this.received));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProcFlow;
  return Object.hash(runtimeType,_this.pid,_this.ruleId,_this.exePath,_this.host,_this.port,_this.udp,_this.ageMs,_this.sent,_this.received);
}

@override
String toString() {
  final _this = this as ProcFlow;
  return 'ProcFlow(pid: ${_this.pid}, ruleId: ${_this.ruleId}, exePath: ${_this.exePath}, host: ${_this.host}, port: ${_this.port}, udp: ${_this.udp}, ageMs: ${_this.ageMs}, sent: ${_this.sent}, received: ${_this.received})';
}


}

/// @nodoc
abstract mixin class $ProcFlowCopyWith<$Res>  {
  factory $ProcFlowCopyWith(ProcFlow value, $Res Function(ProcFlow) _then) = _$ProcFlowCopyWithImpl;
@useResult
$Res call({
 int pid,@JsonKey(name: 'rule_id') String? ruleId,@JsonKey(name: 'exe_path') String? exePath, String host, int port, bool udp,@JsonKey(name: 'age_ms') int? ageMs, int sent, int received
});




}
/// @nodoc
class _$ProcFlowCopyWithImpl<$Res>
    implements $ProcFlowCopyWith<$Res> {
  _$ProcFlowCopyWithImpl(this._self, this._then);

  final ProcFlow _self;
  final $Res Function(ProcFlow) _then;

/// Create a copy of ProcFlow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pid = null,Object? ruleId = freezed,Object? exePath = freezed,Object? host = null,Object? port = null,Object? udp = null,Object? ageMs = freezed,Object? sent = null,Object? received = null,}) {
  return _then(ProcFlow(
pid: null == pid ? _self.pid : pid // ignore: cast_nullable_to_non_nullable
as int,ruleId: freezed == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String?,exePath: freezed == exePath ? _self.exePath : exePath // ignore: cast_nullable_to_non_nullable
as String?,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,udp: null == udp ? _self.udp : udp // ignore: cast_nullable_to_non_nullable
as bool,ageMs: freezed == ageMs ? _self.ageMs : ageMs // ignore: cast_nullable_to_non_nullable
as int?,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as int,received: null == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProcFlow].
extension ProcFlowPatterns on ProcFlow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcFlow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcFlow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcFlow value)  $default,){
final _that = this;
switch (_that) {
case _ProcFlow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcFlow value)?  $default,){
final _that = this;
switch (_that) {
case _ProcFlow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int pid, @JsonKey(name: 'rule_id')  String? ruleId, @JsonKey(name: 'exe_path')  String? exePath,  String host,  int port,  bool udp, @JsonKey(name: 'age_ms')  int? ageMs,  int sent,  int received)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProcFlow() when $default != null:
return $default(_that.pid,_that.ruleId,_that.exePath,_that.host,_that.port,_that.udp,_that.ageMs,_that.sent,_that.received);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int pid, @JsonKey(name: 'rule_id')  String? ruleId, @JsonKey(name: 'exe_path')  String? exePath,  String host,  int port,  bool udp, @JsonKey(name: 'age_ms')  int? ageMs,  int sent,  int received)  $default,) {final _that = this;
switch (_that) {
case _ProcFlow():
return $default(_that.pid,_that.ruleId,_that.exePath,_that.host,_that.port,_that.udp,_that.ageMs,_that.sent,_that.received);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int pid, @JsonKey(name: 'rule_id')  String? ruleId, @JsonKey(name: 'exe_path')  String? exePath,  String host,  int port,  bool udp, @JsonKey(name: 'age_ms')  int? ageMs,  int sent,  int received)?  $default,) {final _that = this;
switch (_that) {
case _ProcFlow() when $default != null:
return $default(_that.pid,_that.ruleId,_that.exePath,_that.host,_that.port,_that.udp,_that.ageMs,_that.sent,_that.received);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProcFlow implements ProcFlow {
  const _ProcFlow({required this.pid, @JsonKey(name: 'rule_id') this.ruleId, @JsonKey(name: 'exe_path') this.exePath, required this.host, required this.port, this.udp = false, @JsonKey(name: 'age_ms') this.ageMs, this.sent = 0, this.received = 0});
  factory _ProcFlow.fromJson(Map<String, dynamic> json) => _$ProcFlowFromJson(json);

@override final  int pid;
@override@JsonKey(name: 'rule_id') final  String? ruleId;
@override@JsonKey(name: 'exe_path') final  String? exePath;
@override final  String host;
@override final  int port;
@override@JsonKey() final  bool udp;
@override@JsonKey(name: 'age_ms') final  int? ageMs;
@override@JsonKey() final  int sent;
@override@JsonKey() final  int received;

/// Create a copy of ProcFlow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcFlowCopyWith<_ProcFlow> get copyWith => __$ProcFlowCopyWithImpl<_ProcFlow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProcFlowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcFlow&&(identical(other.pid, pid) || other.pid == pid)&&(identical(other.ruleId, ruleId) || other.ruleId == ruleId)&&(identical(other.exePath, exePath) || other.exePath == exePath)&&(identical(other.host, host) || other.host == host)&&(identical(other.port, port) || other.port == port)&&(identical(other.udp, udp) || other.udp == udp)&&(identical(other.ageMs, ageMs) || other.ageMs == ageMs)&&(identical(other.sent, sent) || other.sent == sent)&&(identical(other.received, received) || other.received == received));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pid,ruleId,exePath,host,port,udp,ageMs,sent,received);
}

@override
String toString() {
    return 'ProcFlow(pid: $pid, ruleId: $ruleId, exePath: $exePath, host: $host, port: $port, udp: $udp, ageMs: $ageMs, sent: $sent, received: $received)';
}


}

/// @nodoc
abstract mixin class _$ProcFlowCopyWith<$Res> implements $ProcFlowCopyWith<$Res> {
  factory _$ProcFlowCopyWith(_ProcFlow value, $Res Function(_ProcFlow) _then) = __$ProcFlowCopyWithImpl;
@override @useResult
$Res call({
 int pid,@JsonKey(name: 'rule_id') String? ruleId,@JsonKey(name: 'exe_path') String? exePath, String host, int port, bool udp,@JsonKey(name: 'age_ms') int? ageMs, int sent, int received
});




}
/// @nodoc
class __$ProcFlowCopyWithImpl<$Res>
    implements _$ProcFlowCopyWith<$Res> {
  __$ProcFlowCopyWithImpl(this._self, this._then);

  final _ProcFlow _self;
  final $Res Function(_ProcFlow) _then;

/// Create a copy of ProcFlow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pid = null,Object? ruleId = freezed,Object? exePath = freezed,Object? host = null,Object? port = null,Object? udp = null,Object? ageMs = freezed,Object? sent = null,Object? received = null,}) {
  return _then(_ProcFlow(
pid: null == pid ? _self.pid : pid // ignore: cast_nullable_to_non_nullable
as int,ruleId: freezed == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String?,exePath: freezed == exePath ? _self.exePath : exePath // ignore: cast_nullable_to_non_nullable
as String?,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,udp: null == udp ? _self.udp : udp // ignore: cast_nullable_to_non_nullable
as bool,ageMs: freezed == ageMs ? _self.ageMs : ageMs // ignore: cast_nullable_to_non_nullable
as int?,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as int,received: null == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ProcLearnedPath {

@JsonKey(name: 'rule_id') String get ruleId; String get path;
/// Create a copy of ProcLearnedPath
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcLearnedPathCopyWith<ProcLearnedPath> get copyWith => _$ProcLearnedPathCopyWithImpl<ProcLearnedPath>(this as ProcLearnedPath, _$identity);

  /// Serializes this ProcLearnedPath to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProcLearnedPath;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcLearnedPath&&(identical(other.ruleId, _this.ruleId) || other.ruleId == _this.ruleId)&&(identical(other.path, _this.path) || other.path == _this.path));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProcLearnedPath;
  return Object.hash(runtimeType,_this.ruleId,_this.path);
}

@override
String toString() {
  final _this = this as ProcLearnedPath;
  return 'ProcLearnedPath(ruleId: ${_this.ruleId}, path: ${_this.path})';
}


}

/// @nodoc
abstract mixin class $ProcLearnedPathCopyWith<$Res>  {
  factory $ProcLearnedPathCopyWith(ProcLearnedPath value, $Res Function(ProcLearnedPath) _then) = _$ProcLearnedPathCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'rule_id') String ruleId, String path
});




}
/// @nodoc
class _$ProcLearnedPathCopyWithImpl<$Res>
    implements $ProcLearnedPathCopyWith<$Res> {
  _$ProcLearnedPathCopyWithImpl(this._self, this._then);

  final ProcLearnedPath _self;
  final $Res Function(ProcLearnedPath) _then;

/// Create a copy of ProcLearnedPath
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ruleId = null,Object? path = null,}) {
  return _then(ProcLearnedPath(
ruleId: null == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ProcLearnedPath].
extension ProcLearnedPathPatterns on ProcLearnedPath {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcLearnedPath value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcLearnedPath() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcLearnedPath value)  $default,){
final _that = this;
switch (_that) {
case _ProcLearnedPath():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcLearnedPath value)?  $default,){
final _that = this;
switch (_that) {
case _ProcLearnedPath() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'rule_id')  String ruleId,  String path)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProcLearnedPath() when $default != null:
return $default(_that.ruleId,_that.path);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'rule_id')  String ruleId,  String path)  $default,) {final _that = this;
switch (_that) {
case _ProcLearnedPath():
return $default(_that.ruleId,_that.path);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'rule_id')  String ruleId,  String path)?  $default,) {final _that = this;
switch (_that) {
case _ProcLearnedPath() when $default != null:
return $default(_that.ruleId,_that.path);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProcLearnedPath implements ProcLearnedPath {
  const _ProcLearnedPath({@JsonKey(name: 'rule_id') required this.ruleId, required this.path});
  factory _ProcLearnedPath.fromJson(Map<String, dynamic> json) => _$ProcLearnedPathFromJson(json);

@override@JsonKey(name: 'rule_id') final  String ruleId;
@override final  String path;

/// Create a copy of ProcLearnedPath
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcLearnedPathCopyWith<_ProcLearnedPath> get copyWith => __$ProcLearnedPathCopyWithImpl<_ProcLearnedPath>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProcLearnedPathToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcLearnedPath&&(identical(other.ruleId, ruleId) || other.ruleId == ruleId)&&(identical(other.path, path) || other.path == path));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ruleId,path);
}

@override
String toString() {
    return 'ProcLearnedPath(ruleId: $ruleId, path: $path)';
}


}

/// @nodoc
abstract mixin class _$ProcLearnedPathCopyWith<$Res> implements $ProcLearnedPathCopyWith<$Res> {
  factory _$ProcLearnedPathCopyWith(_ProcLearnedPath value, $Res Function(_ProcLearnedPath) _then) = __$ProcLearnedPathCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'rule_id') String ruleId, String path
});




}
/// @nodoc
class __$ProcLearnedPathCopyWithImpl<$Res>
    implements _$ProcLearnedPathCopyWith<$Res> {
  __$ProcLearnedPathCopyWithImpl(this._self, this._then);

  final _ProcLearnedPath _self;
  final $Res Function(_ProcLearnedPath) _then;

/// Create a copy of ProcLearnedPath
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ruleId = null,Object? path = null,}) {
  return _then(_ProcLearnedPath(
ruleId: null == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ProcInterruption {

@JsonKey(name: 'at_unix') int get atUnix; String get reason;
/// Create a copy of ProcInterruption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcInterruptionCopyWith<ProcInterruption> get copyWith => _$ProcInterruptionCopyWithImpl<ProcInterruption>(this as ProcInterruption, _$identity);

  /// Serializes this ProcInterruption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProcInterruption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcInterruption&&(identical(other.atUnix, _this.atUnix) || other.atUnix == _this.atUnix)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProcInterruption;
  return Object.hash(runtimeType,_this.atUnix,_this.reason);
}

@override
String toString() {
  final _this = this as ProcInterruption;
  return 'ProcInterruption(atUnix: ${_this.atUnix}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $ProcInterruptionCopyWith<$Res>  {
  factory $ProcInterruptionCopyWith(ProcInterruption value, $Res Function(ProcInterruption) _then) = _$ProcInterruptionCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'at_unix') int atUnix, String reason
});




}
/// @nodoc
class _$ProcInterruptionCopyWithImpl<$Res>
    implements $ProcInterruptionCopyWith<$Res> {
  _$ProcInterruptionCopyWithImpl(this._self, this._then);

  final ProcInterruption _self;
  final $Res Function(ProcInterruption) _then;

/// Create a copy of ProcInterruption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? atUnix = null,Object? reason = null,}) {
  return _then(ProcInterruption(
atUnix: null == atUnix ? _self.atUnix : atUnix // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ProcInterruption].
extension ProcInterruptionPatterns on ProcInterruption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcInterruption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcInterruption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcInterruption value)  $default,){
final _that = this;
switch (_that) {
case _ProcInterruption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcInterruption value)?  $default,){
final _that = this;
switch (_that) {
case _ProcInterruption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'at_unix')  int atUnix,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProcInterruption() when $default != null:
return $default(_that.atUnix,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'at_unix')  int atUnix,  String reason)  $default,) {final _that = this;
switch (_that) {
case _ProcInterruption():
return $default(_that.atUnix,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'at_unix')  int atUnix,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _ProcInterruption() when $default != null:
return $default(_that.atUnix,_that.reason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProcInterruption implements ProcInterruption {
  const _ProcInterruption({@JsonKey(name: 'at_unix') required this.atUnix, required this.reason});
  factory _ProcInterruption.fromJson(Map<String, dynamic> json) => _$ProcInterruptionFromJson(json);

@override@JsonKey(name: 'at_unix') final  int atUnix;
@override final  String reason;

/// Create a copy of ProcInterruption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcInterruptionCopyWith<_ProcInterruption> get copyWith => __$ProcInterruptionCopyWithImpl<_ProcInterruption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProcInterruptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcInterruption&&(identical(other.atUnix, atUnix) || other.atUnix == atUnix)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,atUnix,reason);
}

@override
String toString() {
    return 'ProcInterruption(atUnix: $atUnix, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$ProcInterruptionCopyWith<$Res> implements $ProcInterruptionCopyWith<$Res> {
  factory _$ProcInterruptionCopyWith(_ProcInterruption value, $Res Function(_ProcInterruption) _then) = __$ProcInterruptionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'at_unix') int atUnix, String reason
});




}
/// @nodoc
class __$ProcInterruptionCopyWithImpl<$Res>
    implements _$ProcInterruptionCopyWith<$Res> {
  __$ProcInterruptionCopyWithImpl(this._self, this._then);

  final _ProcInterruption _self;
  final $Res Function(_ProcInterruption) _then;

/// Create a copy of ProcInterruption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? atUnix = null,Object? reason = null,}) {
  return _then(_ProcInterruption(
atUnix: null == atUnix ? _self.atUnix : atUnix // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ProcRuleStatus {

 String get id; String? get action; String? get reason;
/// Create a copy of ProcRuleStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcRuleStatusCopyWith<ProcRuleStatus> get copyWith => _$ProcRuleStatusCopyWithImpl<ProcRuleStatus>(this as ProcRuleStatus, _$identity);

  /// Serializes this ProcRuleStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProcRuleStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcRuleStatus&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProcRuleStatus;
  return Object.hash(runtimeType,_this.id,_this.action,_this.reason);
}

@override
String toString() {
  final _this = this as ProcRuleStatus;
  return 'ProcRuleStatus(id: ${_this.id}, action: ${_this.action}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $ProcRuleStatusCopyWith<$Res>  {
  factory $ProcRuleStatusCopyWith(ProcRuleStatus value, $Res Function(ProcRuleStatus) _then) = _$ProcRuleStatusCopyWithImpl;
@useResult
$Res call({
 String id, String? action, String? reason
});




}
/// @nodoc
class _$ProcRuleStatusCopyWithImpl<$Res>
    implements $ProcRuleStatusCopyWith<$Res> {
  _$ProcRuleStatusCopyWithImpl(this._self, this._then);

  final ProcRuleStatus _self;
  final $Res Function(ProcRuleStatus) _then;

/// Create a copy of ProcRuleStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? action = freezed,Object? reason = freezed,}) {
  return _then(ProcRuleStatus(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProcRuleStatus].
extension ProcRuleStatusPatterns on ProcRuleStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcRuleStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcRuleStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcRuleStatus value)  $default,){
final _that = this;
switch (_that) {
case _ProcRuleStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcRuleStatus value)?  $default,){
final _that = this;
switch (_that) {
case _ProcRuleStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? action,  String? reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProcRuleStatus() when $default != null:
return $default(_that.id,_that.action,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? action,  String? reason)  $default,) {final _that = this;
switch (_that) {
case _ProcRuleStatus():
return $default(_that.id,_that.action,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? action,  String? reason)?  $default,) {final _that = this;
switch (_that) {
case _ProcRuleStatus() when $default != null:
return $default(_that.id,_that.action,_that.reason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProcRuleStatus implements ProcRuleStatus {
  const _ProcRuleStatus({required this.id, this.action, this.reason});
  factory _ProcRuleStatus.fromJson(Map<String, dynamic> json) => _$ProcRuleStatusFromJson(json);

@override final  String id;
@override final  String? action;
@override final  String? reason;

/// Create a copy of ProcRuleStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcRuleStatusCopyWith<_ProcRuleStatus> get copyWith => __$ProcRuleStatusCopyWithImpl<_ProcRuleStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProcRuleStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcRuleStatus&&(identical(other.id, id) || other.id == id)&&(identical(other.action, action) || other.action == action)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,action,reason);
}

@override
String toString() {
    return 'ProcRuleStatus(id: $id, action: $action, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$ProcRuleStatusCopyWith<$Res> implements $ProcRuleStatusCopyWith<$Res> {
  factory _$ProcRuleStatusCopyWith(_ProcRuleStatus value, $Res Function(_ProcRuleStatus) _then) = __$ProcRuleStatusCopyWithImpl;
@override @useResult
$Res call({
 String id, String? action, String? reason
});




}
/// @nodoc
class __$ProcRuleStatusCopyWithImpl<$Res>
    implements _$ProcRuleStatusCopyWith<$Res> {
  __$ProcRuleStatusCopyWithImpl(this._self, this._then);

  final _ProcRuleStatus _self;
  final $Res Function(_ProcRuleStatus) _then;

/// Create a copy of ProcRuleStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? action = freezed,Object? reason = freezed,}) {
  return _then(_ProcRuleStatus(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ProcSvcStatus {

 int get version;@JsonKey(name: 'owner_sid') String get ownerSid;@JsonKey(name: 'last_interruption') ProcInterruption? get lastInterruption;@JsonKey(name: 'truncated_flows') bool get truncatedFlows; List<String> get conflicts; List<ProcRuleStatus> get rules; List<ProcLearnedPath> get learned;
/// Create a copy of ProcSvcStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcSvcStatusCopyWith<ProcSvcStatus> get copyWith => _$ProcSvcStatusCopyWithImpl<ProcSvcStatus>(this as ProcSvcStatus, _$identity);

  /// Serializes this ProcSvcStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProcSvcStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcSvcStatus&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.ownerSid, _this.ownerSid) || other.ownerSid == _this.ownerSid)&&(identical(other.lastInterruption, _this.lastInterruption) || other.lastInterruption == _this.lastInterruption)&&(identical(other.truncatedFlows, _this.truncatedFlows) || other.truncatedFlows == _this.truncatedFlows)&&const DeepCollectionEquality().equals(other.conflicts, _this.conflicts)&&const DeepCollectionEquality().equals(other.rules, _this.rules)&&const DeepCollectionEquality().equals(other.learned, _this.learned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProcSvcStatus;
  return Object.hash(runtimeType,_this.version,_this.ownerSid,_this.lastInterruption,_this.truncatedFlows,const DeepCollectionEquality().hash(_this.conflicts),const DeepCollectionEquality().hash(_this.rules),const DeepCollectionEquality().hash(_this.learned));
}

@override
String toString() {
  final _this = this as ProcSvcStatus;
  return 'ProcSvcStatus(version: ${_this.version}, ownerSid: ${_this.ownerSid}, lastInterruption: ${_this.lastInterruption}, truncatedFlows: ${_this.truncatedFlows}, conflicts: ${_this.conflicts}, rules: ${_this.rules}, learned: ${_this.learned})';
}


}

/// @nodoc
abstract mixin class $ProcSvcStatusCopyWith<$Res>  {
  factory $ProcSvcStatusCopyWith(ProcSvcStatus value, $Res Function(ProcSvcStatus) _then) = _$ProcSvcStatusCopyWithImpl;
@useResult
$Res call({
 int version,@JsonKey(name: 'owner_sid') String ownerSid,@JsonKey(name: 'last_interruption') ProcInterruption? lastInterruption,@JsonKey(name: 'truncated_flows') bool truncatedFlows, List<String> conflicts, List<ProcRuleStatus> rules, List<ProcLearnedPath> learned
});


$ProcInterruptionCopyWith<$Res>? get lastInterruption;

}
/// @nodoc
class _$ProcSvcStatusCopyWithImpl<$Res>
    implements $ProcSvcStatusCopyWith<$Res> {
  _$ProcSvcStatusCopyWithImpl(this._self, this._then);

  final ProcSvcStatus _self;
  final $Res Function(ProcSvcStatus) _then;

/// Create a copy of ProcSvcStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? ownerSid = null,Object? lastInterruption = freezed,Object? truncatedFlows = null,Object? conflicts = null,Object? rules = null,Object? learned = null,}) {
  return _then(ProcSvcStatus(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,ownerSid: null == ownerSid ? _self.ownerSid : ownerSid // ignore: cast_nullable_to_non_nullable
as String,lastInterruption: freezed == lastInterruption ? _self.lastInterruption : lastInterruption // ignore: cast_nullable_to_non_nullable
as ProcInterruption?,truncatedFlows: null == truncatedFlows ? _self.truncatedFlows : truncatedFlows // ignore: cast_nullable_to_non_nullable
as bool,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as List<String>,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as List<ProcRuleStatus>,learned: null == learned ? _self.learned : learned // ignore: cast_nullable_to_non_nullable
as List<ProcLearnedPath>,
  ));
}
/// Create a copy of ProcSvcStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProcInterruptionCopyWith<$Res>? get lastInterruption {
    if (_self.lastInterruption == null) {
    return null;
  }

  return $ProcInterruptionCopyWith<$Res>(_self.lastInterruption!, (value) {
    return _then(_self.copyWith(lastInterruption: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProcSvcStatus].
extension ProcSvcStatusPatterns on ProcSvcStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcSvcStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcSvcStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcSvcStatus value)  $default,){
final _that = this;
switch (_that) {
case _ProcSvcStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcSvcStatus value)?  $default,){
final _that = this;
switch (_that) {
case _ProcSvcStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int version, @JsonKey(name: 'owner_sid')  String ownerSid, @JsonKey(name: 'last_interruption')  ProcInterruption? lastInterruption, @JsonKey(name: 'truncated_flows')  bool truncatedFlows,  List<String> conflicts,  List<ProcRuleStatus> rules,  List<ProcLearnedPath> learned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProcSvcStatus() when $default != null:
return $default(_that.version,_that.ownerSid,_that.lastInterruption,_that.truncatedFlows,_that.conflicts,_that.rules,_that.learned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int version, @JsonKey(name: 'owner_sid')  String ownerSid, @JsonKey(name: 'last_interruption')  ProcInterruption? lastInterruption, @JsonKey(name: 'truncated_flows')  bool truncatedFlows,  List<String> conflicts,  List<ProcRuleStatus> rules,  List<ProcLearnedPath> learned)  $default,) {final _that = this;
switch (_that) {
case _ProcSvcStatus():
return $default(_that.version,_that.ownerSid,_that.lastInterruption,_that.truncatedFlows,_that.conflicts,_that.rules,_that.learned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int version, @JsonKey(name: 'owner_sid')  String ownerSid, @JsonKey(name: 'last_interruption')  ProcInterruption? lastInterruption, @JsonKey(name: 'truncated_flows')  bool truncatedFlows,  List<String> conflicts,  List<ProcRuleStatus> rules,  List<ProcLearnedPath> learned)?  $default,) {final _that = this;
switch (_that) {
case _ProcSvcStatus() when $default != null:
return $default(_that.version,_that.ownerSid,_that.lastInterruption,_that.truncatedFlows,_that.conflicts,_that.rules,_that.learned);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProcSvcStatus implements ProcSvcStatus {
  const _ProcSvcStatus({required this.version, @JsonKey(name: 'owner_sid') required this.ownerSid, @JsonKey(name: 'last_interruption') this.lastInterruption, @JsonKey(name: 'truncated_flows') this.truncatedFlows = false,  List<String> conflicts = const [],  List<ProcRuleStatus> rules = const [],  List<ProcLearnedPath> learned = const []}): _conflicts = conflicts,_rules = rules,_learned = learned;
  factory _ProcSvcStatus.fromJson(Map<String, dynamic> json) => _$ProcSvcStatusFromJson(json);

@override final  int version;
@override@JsonKey(name: 'owner_sid') final  String ownerSid;
@override@JsonKey(name: 'last_interruption') final  ProcInterruption? lastInterruption;
@override@JsonKey(name: 'truncated_flows') final  bool truncatedFlows;
 final  List<String> _conflicts;
@override@JsonKey() List<String> get conflicts {
  if (_conflicts is EqualUnmodifiableListView) return _conflicts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conflicts);
}

 final  List<ProcRuleStatus> _rules;
@override@JsonKey() List<ProcRuleStatus> get rules {
  if (_rules is EqualUnmodifiableListView) return _rules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rules);
}

 final  List<ProcLearnedPath> _learned;
@override@JsonKey() List<ProcLearnedPath> get learned {
  if (_learned is EqualUnmodifiableListView) return _learned;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_learned);
}


/// Create a copy of ProcSvcStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcSvcStatusCopyWith<_ProcSvcStatus> get copyWith => __$ProcSvcStatusCopyWithImpl<_ProcSvcStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProcSvcStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcSvcStatus&&(identical(other.version, version) || other.version == version)&&(identical(other.ownerSid, ownerSid) || other.ownerSid == ownerSid)&&(identical(other.lastInterruption, lastInterruption) || other.lastInterruption == lastInterruption)&&(identical(other.truncatedFlows, truncatedFlows) || other.truncatedFlows == truncatedFlows)&&const DeepCollectionEquality().equals(other.conflicts, _conflicts)&&const DeepCollectionEquality().equals(other.rules, _rules)&&const DeepCollectionEquality().equals(other.learned, _learned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,ownerSid,lastInterruption,truncatedFlows,const DeepCollectionEquality().hash(_conflicts),const DeepCollectionEquality().hash(_rules),const DeepCollectionEquality().hash(_learned));
}

@override
String toString() {
    return 'ProcSvcStatus(version: $version, ownerSid: $ownerSid, lastInterruption: $lastInterruption, truncatedFlows: $truncatedFlows, conflicts: $conflicts, rules: $rules, learned: $learned)';
}


}

/// @nodoc
abstract mixin class _$ProcSvcStatusCopyWith<$Res> implements $ProcSvcStatusCopyWith<$Res> {
  factory _$ProcSvcStatusCopyWith(_ProcSvcStatus value, $Res Function(_ProcSvcStatus) _then) = __$ProcSvcStatusCopyWithImpl;
@override @useResult
$Res call({
 int version,@JsonKey(name: 'owner_sid') String ownerSid,@JsonKey(name: 'last_interruption') ProcInterruption? lastInterruption,@JsonKey(name: 'truncated_flows') bool truncatedFlows, List<String> conflicts, List<ProcRuleStatus> rules, List<ProcLearnedPath> learned
});


@override $ProcInterruptionCopyWith<$Res>? get lastInterruption;

}
/// @nodoc
class __$ProcSvcStatusCopyWithImpl<$Res>
    implements _$ProcSvcStatusCopyWith<$Res> {
  __$ProcSvcStatusCopyWithImpl(this._self, this._then);

  final _ProcSvcStatus _self;
  final $Res Function(_ProcSvcStatus) _then;

/// Create a copy of ProcSvcStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? ownerSid = null,Object? lastInterruption = freezed,Object? truncatedFlows = null,Object? conflicts = null,Object? rules = null,Object? learned = null,}) {
  return _then(_ProcSvcStatus(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,ownerSid: null == ownerSid ? _self.ownerSid : ownerSid // ignore: cast_nullable_to_non_nullable
as String,lastInterruption: freezed == lastInterruption ? _self.lastInterruption : lastInterruption // ignore: cast_nullable_to_non_nullable
as ProcInterruption?,truncatedFlows: null == truncatedFlows ? _self.truncatedFlows : truncatedFlows // ignore: cast_nullable_to_non_nullable
as bool,conflicts: null == conflicts ? _self._conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as List<String>,rules: null == rules ? _self._rules : rules // ignore: cast_nullable_to_non_nullable
as List<ProcRuleStatus>,learned: null == learned ? _self._learned : learned // ignore: cast_nullable_to_non_nullable
as List<ProcLearnedPath>,
  ));
}

/// Create a copy of ProcSvcStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProcInterruptionCopyWith<$Res>? get lastInterruption {
    if (_self.lastInterruption == null) {
    return null;
  }

  return $ProcInterruptionCopyWith<$Res>(_self.lastInterruption!, (value) {
    return _then(_self.copyWith(lastInterruption: value));
  });
}
}


/// @nodoc
mixin _$ProcSyncSnapshot {

 String get component; String? get componentError; bool get confirmed; List<String> get applyErrors; ProcSvcStatus? get status; List<ProcFlow> get flows; Map<String, ProcRuleRate> get ruleRates; List<ProcLearnedPath> get learned;
/// Create a copy of ProcSyncSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcSyncSnapshotCopyWith<ProcSyncSnapshot> get copyWith => _$ProcSyncSnapshotCopyWithImpl<ProcSyncSnapshot>(this as ProcSyncSnapshot, _$identity);

  /// Serializes this ProcSyncSnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProcSyncSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcSyncSnapshot&&(identical(other.component, _this.component) || other.component == _this.component)&&(identical(other.componentError, _this.componentError) || other.componentError == _this.componentError)&&(identical(other.confirmed, _this.confirmed) || other.confirmed == _this.confirmed)&&const DeepCollectionEquality().equals(other.applyErrors, _this.applyErrors)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.flows, _this.flows)&&const DeepCollectionEquality().equals(other.ruleRates, _this.ruleRates)&&const DeepCollectionEquality().equals(other.learned, _this.learned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProcSyncSnapshot;
  return Object.hash(runtimeType,_this.component,_this.componentError,_this.confirmed,const DeepCollectionEquality().hash(_this.applyErrors),_this.status,const DeepCollectionEquality().hash(_this.flows),const DeepCollectionEquality().hash(_this.ruleRates),const DeepCollectionEquality().hash(_this.learned));
}

@override
String toString() {
  final _this = this as ProcSyncSnapshot;
  return 'ProcSyncSnapshot(component: ${_this.component}, componentError: ${_this.componentError}, confirmed: ${_this.confirmed}, applyErrors: ${_this.applyErrors}, status: ${_this.status}, flows: ${_this.flows}, ruleRates: ${_this.ruleRates}, learned: ${_this.learned})';
}


}

/// @nodoc
abstract mixin class $ProcSyncSnapshotCopyWith<$Res>  {
  factory $ProcSyncSnapshotCopyWith(ProcSyncSnapshot value, $Res Function(ProcSyncSnapshot) _then) = _$ProcSyncSnapshotCopyWithImpl;
@useResult
$Res call({
 String component, String? componentError, bool confirmed, List<String> applyErrors, ProcSvcStatus? status, List<ProcFlow> flows, Map<String, ProcRuleRate> ruleRates, List<ProcLearnedPath> learned
});


$ProcSvcStatusCopyWith<$Res>? get status;

}
/// @nodoc
class _$ProcSyncSnapshotCopyWithImpl<$Res>
    implements $ProcSyncSnapshotCopyWith<$Res> {
  _$ProcSyncSnapshotCopyWithImpl(this._self, this._then);

  final ProcSyncSnapshot _self;
  final $Res Function(ProcSyncSnapshot) _then;

/// Create a copy of ProcSyncSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? component = null,Object? componentError = freezed,Object? confirmed = null,Object? applyErrors = null,Object? status = freezed,Object? flows = null,Object? ruleRates = null,Object? learned = null,}) {
  return _then(ProcSyncSnapshot(
component: null == component ? _self.component : component // ignore: cast_nullable_to_non_nullable
as String,componentError: freezed == componentError ? _self.componentError : componentError // ignore: cast_nullable_to_non_nullable
as String?,confirmed: null == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as bool,applyErrors: null == applyErrors ? _self.applyErrors : applyErrors // ignore: cast_nullable_to_non_nullable
as List<String>,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProcSvcStatus?,flows: null == flows ? _self.flows : flows // ignore: cast_nullable_to_non_nullable
as List<ProcFlow>,ruleRates: null == ruleRates ? _self.ruleRates : ruleRates // ignore: cast_nullable_to_non_nullable
as Map<String, ProcRuleRate>,learned: null == learned ? _self.learned : learned // ignore: cast_nullable_to_non_nullable
as List<ProcLearnedPath>,
  ));
}
/// Create a copy of ProcSyncSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProcSvcStatusCopyWith<$Res>? get status {
    if (_self.status == null) {
    return null;
  }

  return $ProcSvcStatusCopyWith<$Res>(_self.status!, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProcSyncSnapshot].
extension ProcSyncSnapshotPatterns on ProcSyncSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcSyncSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcSyncSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcSyncSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _ProcSyncSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcSyncSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _ProcSyncSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String component,  String? componentError,  bool confirmed,  List<String> applyErrors,  ProcSvcStatus? status,  List<ProcFlow> flows,  Map<String, ProcRuleRate> ruleRates,  List<ProcLearnedPath> learned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProcSyncSnapshot() when $default != null:
return $default(_that.component,_that.componentError,_that.confirmed,_that.applyErrors,_that.status,_that.flows,_that.ruleRates,_that.learned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String component,  String? componentError,  bool confirmed,  List<String> applyErrors,  ProcSvcStatus? status,  List<ProcFlow> flows,  Map<String, ProcRuleRate> ruleRates,  List<ProcLearnedPath> learned)  $default,) {final _that = this;
switch (_that) {
case _ProcSyncSnapshot():
return $default(_that.component,_that.componentError,_that.confirmed,_that.applyErrors,_that.status,_that.flows,_that.ruleRates,_that.learned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String component,  String? componentError,  bool confirmed,  List<String> applyErrors,  ProcSvcStatus? status,  List<ProcFlow> flows,  Map<String, ProcRuleRate> ruleRates,  List<ProcLearnedPath> learned)?  $default,) {final _that = this;
switch (_that) {
case _ProcSyncSnapshot() when $default != null:
return $default(_that.component,_that.componentError,_that.confirmed,_that.applyErrors,_that.status,_that.flows,_that.ruleRates,_that.learned);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProcSyncSnapshot implements ProcSyncSnapshot {
  const _ProcSyncSnapshot({this.component = 'notInstalled', this.componentError, this.confirmed = false,  List<String> applyErrors = const [], this.status,  List<ProcFlow> flows = const [],  Map<String, ProcRuleRate> ruleRates = const {},  List<ProcLearnedPath> learned = const []}): _applyErrors = applyErrors,_flows = flows,_ruleRates = ruleRates,_learned = learned;
  factory _ProcSyncSnapshot.fromJson(Map<String, dynamic> json) => _$ProcSyncSnapshotFromJson(json);

@override@JsonKey() final  String component;
@override final  String? componentError;
@override@JsonKey() final  bool confirmed;
 final  List<String> _applyErrors;
@override@JsonKey() List<String> get applyErrors {
  if (_applyErrors is EqualUnmodifiableListView) return _applyErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_applyErrors);
}

@override final  ProcSvcStatus? status;
 final  List<ProcFlow> _flows;
@override@JsonKey() List<ProcFlow> get flows {
  if (_flows is EqualUnmodifiableListView) return _flows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_flows);
}

 final  Map<String, ProcRuleRate> _ruleRates;
@override@JsonKey() Map<String, ProcRuleRate> get ruleRates {
  if (_ruleRates is EqualUnmodifiableMapView) return _ruleRates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_ruleRates);
}

 final  List<ProcLearnedPath> _learned;
@override@JsonKey() List<ProcLearnedPath> get learned {
  if (_learned is EqualUnmodifiableListView) return _learned;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_learned);
}


/// Create a copy of ProcSyncSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcSyncSnapshotCopyWith<_ProcSyncSnapshot> get copyWith => __$ProcSyncSnapshotCopyWithImpl<_ProcSyncSnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProcSyncSnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcSyncSnapshot&&(identical(other.component, component) || other.component == component)&&(identical(other.componentError, componentError) || other.componentError == componentError)&&(identical(other.confirmed, confirmed) || other.confirmed == confirmed)&&const DeepCollectionEquality().equals(other.applyErrors, _applyErrors)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.flows, _flows)&&const DeepCollectionEquality().equals(other.ruleRates, _ruleRates)&&const DeepCollectionEquality().equals(other.learned, _learned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,component,componentError,confirmed,const DeepCollectionEquality().hash(_applyErrors),status,const DeepCollectionEquality().hash(_flows),const DeepCollectionEquality().hash(_ruleRates),const DeepCollectionEquality().hash(_learned));
}

@override
String toString() {
    return 'ProcSyncSnapshot(component: $component, componentError: $componentError, confirmed: $confirmed, applyErrors: $applyErrors, status: $status, flows: $flows, ruleRates: $ruleRates, learned: $learned)';
}


}

/// @nodoc
abstract mixin class _$ProcSyncSnapshotCopyWith<$Res> implements $ProcSyncSnapshotCopyWith<$Res> {
  factory _$ProcSyncSnapshotCopyWith(_ProcSyncSnapshot value, $Res Function(_ProcSyncSnapshot) _then) = __$ProcSyncSnapshotCopyWithImpl;
@override @useResult
$Res call({
 String component, String? componentError, bool confirmed, List<String> applyErrors, ProcSvcStatus? status, List<ProcFlow> flows, Map<String, ProcRuleRate> ruleRates, List<ProcLearnedPath> learned
});


@override $ProcSvcStatusCopyWith<$Res>? get status;

}
/// @nodoc
class __$ProcSyncSnapshotCopyWithImpl<$Res>
    implements _$ProcSyncSnapshotCopyWith<$Res> {
  __$ProcSyncSnapshotCopyWithImpl(this._self, this._then);

  final _ProcSyncSnapshot _self;
  final $Res Function(_ProcSyncSnapshot) _then;

/// Create a copy of ProcSyncSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? component = null,Object? componentError = freezed,Object? confirmed = null,Object? applyErrors = null,Object? status = freezed,Object? flows = null,Object? ruleRates = null,Object? learned = null,}) {
  return _then(_ProcSyncSnapshot(
component: null == component ? _self.component : component // ignore: cast_nullable_to_non_nullable
as String,componentError: freezed == componentError ? _self.componentError : componentError // ignore: cast_nullable_to_non_nullable
as String?,confirmed: null == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as bool,applyErrors: null == applyErrors ? _self._applyErrors : applyErrors // ignore: cast_nullable_to_non_nullable
as List<String>,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProcSvcStatus?,flows: null == flows ? _self._flows : flows // ignore: cast_nullable_to_non_nullable
as List<ProcFlow>,ruleRates: null == ruleRates ? _self._ruleRates : ruleRates // ignore: cast_nullable_to_non_nullable
as Map<String, ProcRuleRate>,learned: null == learned ? _self._learned : learned // ignore: cast_nullable_to_non_nullable
as List<ProcLearnedPath>,
  ));
}

/// Create a copy of ProcSyncSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProcSvcStatusCopyWith<$Res>? get status {
    if (_self.status == null) {
    return null;
  }

  return $ProcSvcStatusCopyWith<$Res>(_self.status!, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}


/// @nodoc
mixin _$StorePackageEvent {

 String get fullName; String get installedPath;
/// Create a copy of StorePackageEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StorePackageEventCopyWith<StorePackageEvent> get copyWith => _$StorePackageEventCopyWithImpl<StorePackageEvent>(this as StorePackageEvent, _$identity);

  /// Serializes this StorePackageEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StorePackageEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorePackageEvent&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.installedPath, _this.installedPath) || other.installedPath == _this.installedPath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StorePackageEvent;
  return Object.hash(runtimeType,_this.fullName,_this.installedPath);
}

@override
String toString() {
  final _this = this as StorePackageEvent;
  return 'StorePackageEvent(fullName: ${_this.fullName}, installedPath: ${_this.installedPath})';
}


}

/// @nodoc
abstract mixin class $StorePackageEventCopyWith<$Res>  {
  factory $StorePackageEventCopyWith(StorePackageEvent value, $Res Function(StorePackageEvent) _then) = _$StorePackageEventCopyWithImpl;
@useResult
$Res call({
 String fullName, String installedPath
});




}
/// @nodoc
class _$StorePackageEventCopyWithImpl<$Res>
    implements $StorePackageEventCopyWith<$Res> {
  _$StorePackageEventCopyWithImpl(this._self, this._then);

  final StorePackageEvent _self;
  final $Res Function(StorePackageEvent) _then;

/// Create a copy of StorePackageEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = null,Object? installedPath = null,}) {
  return _then(StorePackageEvent(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,installedPath: null == installedPath ? _self.installedPath : installedPath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StorePackageEvent].
extension StorePackageEventPatterns on StorePackageEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StorePackageEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StorePackageEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StorePackageEvent value)  $default,){
final _that = this;
switch (_that) {
case _StorePackageEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StorePackageEvent value)?  $default,){
final _that = this;
switch (_that) {
case _StorePackageEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fullName,  String installedPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StorePackageEvent() when $default != null:
return $default(_that.fullName,_that.installedPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fullName,  String installedPath)  $default,) {final _that = this;
switch (_that) {
case _StorePackageEvent():
return $default(_that.fullName,_that.installedPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fullName,  String installedPath)?  $default,) {final _that = this;
switch (_that) {
case _StorePackageEvent() when $default != null:
return $default(_that.fullName,_that.installedPath);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StorePackageEvent implements StorePackageEvent {
  const _StorePackageEvent({required this.fullName, required this.installedPath});
  factory _StorePackageEvent.fromJson(Map<String, dynamic> json) => _$StorePackageEventFromJson(json);

@override final  String fullName;
@override final  String installedPath;

/// Create a copy of StorePackageEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StorePackageEventCopyWith<_StorePackageEvent> get copyWith => __$StorePackageEventCopyWithImpl<_StorePackageEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StorePackageEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StorePackageEvent&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.installedPath, installedPath) || other.installedPath == installedPath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fullName,installedPath);
}

@override
String toString() {
    return 'StorePackageEvent(fullName: $fullName, installedPath: $installedPath)';
}


}

/// @nodoc
abstract mixin class _$StorePackageEventCopyWith<$Res> implements $StorePackageEventCopyWith<$Res> {
  factory _$StorePackageEventCopyWith(_StorePackageEvent value, $Res Function(_StorePackageEvent) _then) = __$StorePackageEventCopyWithImpl;
@override @useResult
$Res call({
 String fullName, String installedPath
});




}
/// @nodoc
class __$StorePackageEventCopyWithImpl<$Res>
    implements _$StorePackageEventCopyWith<$Res> {
  __$StorePackageEventCopyWithImpl(this._self, this._then);

  final _StorePackageEvent _self;
  final $Res Function(_StorePackageEvent) _then;

/// Create a copy of StorePackageEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = null,Object? installedPath = null,}) {
  return _then(_StorePackageEvent(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,installedPath: null == installedPath ? _self.installedPath : installedPath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AiAppInstallSource {

 String get type; String? get family;@JsonKey(name: 'app_id') String? get appId; String? get path;
/// Create a copy of AiAppInstallSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiAppInstallSourceCopyWith<AiAppInstallSource> get copyWith => _$AiAppInstallSourceCopyWithImpl<AiAppInstallSource>(this as AiAppInstallSource, _$identity);

  /// Serializes this AiAppInstallSource to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiAppInstallSource;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiAppInstallSource&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.family, _this.family) || other.family == _this.family)&&(identical(other.appId, _this.appId) || other.appId == _this.appId)&&(identical(other.path, _this.path) || other.path == _this.path));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiAppInstallSource;
  return Object.hash(runtimeType,_this.type,_this.family,_this.appId,_this.path);
}

@override
String toString() {
  final _this = this as AiAppInstallSource;
  return 'AiAppInstallSource(type: ${_this.type}, family: ${_this.family}, appId: ${_this.appId}, path: ${_this.path})';
}


}

/// @nodoc
abstract mixin class $AiAppInstallSourceCopyWith<$Res>  {
  factory $AiAppInstallSourceCopyWith(AiAppInstallSource value, $Res Function(AiAppInstallSource) _then) = _$AiAppInstallSourceCopyWithImpl;
@useResult
$Res call({
 String type, String? family,@JsonKey(name: 'app_id') String? appId, String? path
});




}
/// @nodoc
class _$AiAppInstallSourceCopyWithImpl<$Res>
    implements $AiAppInstallSourceCopyWith<$Res> {
  _$AiAppInstallSourceCopyWithImpl(this._self, this._then);

  final AiAppInstallSource _self;
  final $Res Function(AiAppInstallSource) _then;

/// Create a copy of AiAppInstallSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? family = freezed,Object? appId = freezed,Object? path = freezed,}) {
  return _then(AiAppInstallSource(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,family: freezed == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as String?,appId: freezed == appId ? _self.appId : appId // ignore: cast_nullable_to_non_nullable
as String?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiAppInstallSource].
extension AiAppInstallSourcePatterns on AiAppInstallSource {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiAppInstallSource value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiAppInstallSource() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiAppInstallSource value)  $default,){
final _that = this;
switch (_that) {
case _AiAppInstallSource():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiAppInstallSource value)?  $default,){
final _that = this;
switch (_that) {
case _AiAppInstallSource() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String type,  String? family, @JsonKey(name: 'app_id')  String? appId,  String? path)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiAppInstallSource() when $default != null:
return $default(_that.type,_that.family,_that.appId,_that.path);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String type,  String? family, @JsonKey(name: 'app_id')  String? appId,  String? path)  $default,) {final _that = this;
switch (_that) {
case _AiAppInstallSource():
return $default(_that.type,_that.family,_that.appId,_that.path);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String type,  String? family, @JsonKey(name: 'app_id')  String? appId,  String? path)?  $default,) {final _that = this;
switch (_that) {
case _AiAppInstallSource() when $default != null:
return $default(_that.type,_that.family,_that.appId,_that.path);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiAppInstallSource implements AiAppInstallSource {
  const _AiAppInstallSource({required this.type, this.family, @JsonKey(name: 'app_id') this.appId, this.path});
  factory _AiAppInstallSource.fromJson(Map<String, dynamic> json) => _$AiAppInstallSourceFromJson(json);

@override final  String type;
@override final  String? family;
@override@JsonKey(name: 'app_id') final  String? appId;
@override final  String? path;

/// Create a copy of AiAppInstallSource
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiAppInstallSourceCopyWith<_AiAppInstallSource> get copyWith => __$AiAppInstallSourceCopyWithImpl<_AiAppInstallSource>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiAppInstallSourceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiAppInstallSource&&(identical(other.type, type) || other.type == type)&&(identical(other.family, family) || other.family == family)&&(identical(other.appId, appId) || other.appId == appId)&&(identical(other.path, path) || other.path == path));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,family,appId,path);
}

@override
String toString() {
    return 'AiAppInstallSource(type: $type, family: $family, appId: $appId, path: $path)';
}


}

/// @nodoc
abstract mixin class _$AiAppInstallSourceCopyWith<$Res> implements $AiAppInstallSourceCopyWith<$Res> {
  factory _$AiAppInstallSourceCopyWith(_AiAppInstallSource value, $Res Function(_AiAppInstallSource) _then) = __$AiAppInstallSourceCopyWithImpl;
@override @useResult
$Res call({
 String type, String? family,@JsonKey(name: 'app_id') String? appId, String? path
});




}
/// @nodoc
class __$AiAppInstallSourceCopyWithImpl<$Res>
    implements _$AiAppInstallSourceCopyWith<$Res> {
  __$AiAppInstallSourceCopyWithImpl(this._self, this._then);

  final _AiAppInstallSource _self;
  final $Res Function(_AiAppInstallSource) _then;

/// Create a copy of AiAppInstallSource
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? family = freezed,Object? appId = freezed,Object? path = freezed,}) {
  return _then(_AiAppInstallSource(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,family: freezed == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as String?,appId: freezed == appId ? _self.appId : appId // ignore: cast_nullable_to_non_nullable
as String?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AiAppCatalogEntry {

 String get id; String get name; String get icon;@JsonKey(name: 'download_url') String get downloadUrl;@JsonKey(name: 'test_url') String get testUrl;@JsonKey(name: 'on_fault') String get onFault; List<AiAppInstallSource> get install; List<String> get processes;
/// Create a copy of AiAppCatalogEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiAppCatalogEntryCopyWith<AiAppCatalogEntry> get copyWith => _$AiAppCatalogEntryCopyWithImpl<AiAppCatalogEntry>(this as AiAppCatalogEntry, _$identity);

  /// Serializes this AiAppCatalogEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiAppCatalogEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiAppCatalogEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.downloadUrl, _this.downloadUrl) || other.downloadUrl == _this.downloadUrl)&&(identical(other.testUrl, _this.testUrl) || other.testUrl == _this.testUrl)&&(identical(other.onFault, _this.onFault) || other.onFault == _this.onFault)&&const DeepCollectionEquality().equals(other.install, _this.install)&&const DeepCollectionEquality().equals(other.processes, _this.processes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiAppCatalogEntry;
  return Object.hash(runtimeType,_this.id,_this.name,_this.icon,_this.downloadUrl,_this.testUrl,_this.onFault,const DeepCollectionEquality().hash(_this.install),const DeepCollectionEquality().hash(_this.processes));
}

@override
String toString() {
  final _this = this as AiAppCatalogEntry;
  return 'AiAppCatalogEntry(id: ${_this.id}, name: ${_this.name}, icon: ${_this.icon}, downloadUrl: ${_this.downloadUrl}, testUrl: ${_this.testUrl}, onFault: ${_this.onFault}, install: ${_this.install}, processes: ${_this.processes})';
}


}

/// @nodoc
abstract mixin class $AiAppCatalogEntryCopyWith<$Res>  {
  factory $AiAppCatalogEntryCopyWith(AiAppCatalogEntry value, $Res Function(AiAppCatalogEntry) _then) = _$AiAppCatalogEntryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String icon,@JsonKey(name: 'download_url') String downloadUrl,@JsonKey(name: 'test_url') String testUrl,@JsonKey(name: 'on_fault') String onFault, List<AiAppInstallSource> install, List<String> processes
});




}
/// @nodoc
class _$AiAppCatalogEntryCopyWithImpl<$Res>
    implements $AiAppCatalogEntryCopyWith<$Res> {
  _$AiAppCatalogEntryCopyWithImpl(this._self, this._then);

  final AiAppCatalogEntry _self;
  final $Res Function(AiAppCatalogEntry) _then;

/// Create a copy of AiAppCatalogEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? downloadUrl = null,Object? testUrl = null,Object? onFault = null,Object? install = null,Object? processes = null,}) {
  return _then(AiAppCatalogEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,downloadUrl: null == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as String,testUrl: null == testUrl ? _self.testUrl : testUrl // ignore: cast_nullable_to_non_nullable
as String,onFault: null == onFault ? _self.onFault : onFault // ignore: cast_nullable_to_non_nullable
as String,install: null == install ? _self.install : install // ignore: cast_nullable_to_non_nullable
as List<AiAppInstallSource>,processes: null == processes ? _self.processes : processes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AiAppCatalogEntry].
extension AiAppCatalogEntryPatterns on AiAppCatalogEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiAppCatalogEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiAppCatalogEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiAppCatalogEntry value)  $default,){
final _that = this;
switch (_that) {
case _AiAppCatalogEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiAppCatalogEntry value)?  $default,){
final _that = this;
switch (_that) {
case _AiAppCatalogEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String icon, @JsonKey(name: 'download_url')  String downloadUrl, @JsonKey(name: 'test_url')  String testUrl, @JsonKey(name: 'on_fault')  String onFault,  List<AiAppInstallSource> install,  List<String> processes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiAppCatalogEntry() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.downloadUrl,_that.testUrl,_that.onFault,_that.install,_that.processes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String icon, @JsonKey(name: 'download_url')  String downloadUrl, @JsonKey(name: 'test_url')  String testUrl, @JsonKey(name: 'on_fault')  String onFault,  List<AiAppInstallSource> install,  List<String> processes)  $default,) {final _that = this;
switch (_that) {
case _AiAppCatalogEntry():
return $default(_that.id,_that.name,_that.icon,_that.downloadUrl,_that.testUrl,_that.onFault,_that.install,_that.processes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String icon, @JsonKey(name: 'download_url')  String downloadUrl, @JsonKey(name: 'test_url')  String testUrl, @JsonKey(name: 'on_fault')  String onFault,  List<AiAppInstallSource> install,  List<String> processes)?  $default,) {final _that = this;
switch (_that) {
case _AiAppCatalogEntry() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.downloadUrl,_that.testUrl,_that.onFault,_that.install,_that.processes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiAppCatalogEntry implements AiAppCatalogEntry {
  const _AiAppCatalogEntry({required this.id, required this.name, required this.icon, @JsonKey(name: 'download_url') required this.downloadUrl, @JsonKey(name: 'test_url') required this.testUrl, @JsonKey(name: 'on_fault') this.onFault = 'Block',  List<AiAppInstallSource> install = const [],  List<String> processes = const []}): _install = install,_processes = processes;
  factory _AiAppCatalogEntry.fromJson(Map<String, dynamic> json) => _$AiAppCatalogEntryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String icon;
@override@JsonKey(name: 'download_url') final  String downloadUrl;
@override@JsonKey(name: 'test_url') final  String testUrl;
@override@JsonKey(name: 'on_fault') final  String onFault;
 final  List<AiAppInstallSource> _install;
@override@JsonKey() List<AiAppInstallSource> get install {
  if (_install is EqualUnmodifiableListView) return _install;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_install);
}

 final  List<String> _processes;
@override@JsonKey() List<String> get processes {
  if (_processes is EqualUnmodifiableListView) return _processes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_processes);
}


/// Create a copy of AiAppCatalogEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiAppCatalogEntryCopyWith<_AiAppCatalogEntry> get copyWith => __$AiAppCatalogEntryCopyWithImpl<_AiAppCatalogEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiAppCatalogEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiAppCatalogEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.downloadUrl, downloadUrl) || other.downloadUrl == downloadUrl)&&(identical(other.testUrl, testUrl) || other.testUrl == testUrl)&&(identical(other.onFault, onFault) || other.onFault == onFault)&&const DeepCollectionEquality().equals(other.install, _install)&&const DeepCollectionEquality().equals(other.processes, _processes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,icon,downloadUrl,testUrl,onFault,const DeepCollectionEquality().hash(_install),const DeepCollectionEquality().hash(_processes));
}

@override
String toString() {
    return 'AiAppCatalogEntry(id: $id, name: $name, icon: $icon, downloadUrl: $downloadUrl, testUrl: $testUrl, onFault: $onFault, install: $install, processes: $processes)';
}


}

/// @nodoc
abstract mixin class _$AiAppCatalogEntryCopyWith<$Res> implements $AiAppCatalogEntryCopyWith<$Res> {
  factory _$AiAppCatalogEntryCopyWith(_AiAppCatalogEntry value, $Res Function(_AiAppCatalogEntry) _then) = __$AiAppCatalogEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String icon,@JsonKey(name: 'download_url') String downloadUrl,@JsonKey(name: 'test_url') String testUrl,@JsonKey(name: 'on_fault') String onFault, List<AiAppInstallSource> install, List<String> processes
});




}
/// @nodoc
class __$AiAppCatalogEntryCopyWithImpl<$Res>
    implements _$AiAppCatalogEntryCopyWith<$Res> {
  __$AiAppCatalogEntryCopyWithImpl(this._self, this._then);

  final _AiAppCatalogEntry _self;
  final $Res Function(_AiAppCatalogEntry) _then;

/// Create a copy of AiAppCatalogEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? downloadUrl = null,Object? testUrl = null,Object? onFault = null,Object? install = null,Object? processes = null,}) {
  return _then(_AiAppCatalogEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,downloadUrl: null == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as String,testUrl: null == testUrl ? _self.testUrl : testUrl // ignore: cast_nullable_to_non_nullable
as String,onFault: null == onFault ? _self.onFault : onFault // ignore: cast_nullable_to_non_nullable
as String,install: null == install ? _self._install : install // ignore: cast_nullable_to_non_nullable
as List<AiAppInstallSource>,processes: null == processes ? _self._processes : processes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$AiAppDetectResult {

 String get id; bool get installed; bool get running; String? get targetKind; String? get targetValue; String? get localIcon;
/// Create a copy of AiAppDetectResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiAppDetectResultCopyWith<AiAppDetectResult> get copyWith => _$AiAppDetectResultCopyWithImpl<AiAppDetectResult>(this as AiAppDetectResult, _$identity);

  /// Serializes this AiAppDetectResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiAppDetectResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiAppDetectResult&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.installed, _this.installed) || other.installed == _this.installed)&&(identical(other.running, _this.running) || other.running == _this.running)&&(identical(other.targetKind, _this.targetKind) || other.targetKind == _this.targetKind)&&(identical(other.targetValue, _this.targetValue) || other.targetValue == _this.targetValue)&&(identical(other.localIcon, _this.localIcon) || other.localIcon == _this.localIcon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiAppDetectResult;
  return Object.hash(runtimeType,_this.id,_this.installed,_this.running,_this.targetKind,_this.targetValue,_this.localIcon);
}

@override
String toString() {
  final _this = this as AiAppDetectResult;
  return 'AiAppDetectResult(id: ${_this.id}, installed: ${_this.installed}, running: ${_this.running}, targetKind: ${_this.targetKind}, targetValue: ${_this.targetValue}, localIcon: ${_this.localIcon})';
}


}

/// @nodoc
abstract mixin class $AiAppDetectResultCopyWith<$Res>  {
  factory $AiAppDetectResultCopyWith(AiAppDetectResult value, $Res Function(AiAppDetectResult) _then) = _$AiAppDetectResultCopyWithImpl;
@useResult
$Res call({
 String id, bool installed, bool running, String? targetKind, String? targetValue, String? localIcon
});




}
/// @nodoc
class _$AiAppDetectResultCopyWithImpl<$Res>
    implements $AiAppDetectResultCopyWith<$Res> {
  _$AiAppDetectResultCopyWithImpl(this._self, this._then);

  final AiAppDetectResult _self;
  final $Res Function(AiAppDetectResult) _then;

/// Create a copy of AiAppDetectResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? installed = null,Object? running = null,Object? targetKind = freezed,Object? targetValue = freezed,Object? localIcon = freezed,}) {
  return _then(AiAppDetectResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,installed: null == installed ? _self.installed : installed // ignore: cast_nullable_to_non_nullable
as bool,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,targetKind: freezed == targetKind ? _self.targetKind : targetKind // ignore: cast_nullable_to_non_nullable
as String?,targetValue: freezed == targetValue ? _self.targetValue : targetValue // ignore: cast_nullable_to_non_nullable
as String?,localIcon: freezed == localIcon ? _self.localIcon : localIcon // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiAppDetectResult].
extension AiAppDetectResultPatterns on AiAppDetectResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiAppDetectResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiAppDetectResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiAppDetectResult value)  $default,){
final _that = this;
switch (_that) {
case _AiAppDetectResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiAppDetectResult value)?  $default,){
final _that = this;
switch (_that) {
case _AiAppDetectResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  bool installed,  bool running,  String? targetKind,  String? targetValue,  String? localIcon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiAppDetectResult() when $default != null:
return $default(_that.id,_that.installed,_that.running,_that.targetKind,_that.targetValue,_that.localIcon);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  bool installed,  bool running,  String? targetKind,  String? targetValue,  String? localIcon)  $default,) {final _that = this;
switch (_that) {
case _AiAppDetectResult():
return $default(_that.id,_that.installed,_that.running,_that.targetKind,_that.targetValue,_that.localIcon);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  bool installed,  bool running,  String? targetKind,  String? targetValue,  String? localIcon)?  $default,) {final _that = this;
switch (_that) {
case _AiAppDetectResult() when $default != null:
return $default(_that.id,_that.installed,_that.running,_that.targetKind,_that.targetValue,_that.localIcon);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiAppDetectResult implements AiAppDetectResult {
  const _AiAppDetectResult({required this.id, this.installed = false, this.running = false, this.targetKind, this.targetValue, this.localIcon});
  factory _AiAppDetectResult.fromJson(Map<String, dynamic> json) => _$AiAppDetectResultFromJson(json);

@override final  String id;
@override@JsonKey() final  bool installed;
@override@JsonKey() final  bool running;
@override final  String? targetKind;
@override final  String? targetValue;
@override final  String? localIcon;

/// Create a copy of AiAppDetectResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiAppDetectResultCopyWith<_AiAppDetectResult> get copyWith => __$AiAppDetectResultCopyWithImpl<_AiAppDetectResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiAppDetectResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiAppDetectResult&&(identical(other.id, id) || other.id == id)&&(identical(other.installed, installed) || other.installed == installed)&&(identical(other.running, running) || other.running == running)&&(identical(other.targetKind, targetKind) || other.targetKind == targetKind)&&(identical(other.targetValue, targetValue) || other.targetValue == targetValue)&&(identical(other.localIcon, localIcon) || other.localIcon == localIcon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,installed,running,targetKind,targetValue,localIcon);
}

@override
String toString() {
    return 'AiAppDetectResult(id: $id, installed: $installed, running: $running, targetKind: $targetKind, targetValue: $targetValue, localIcon: $localIcon)';
}


}

/// @nodoc
abstract mixin class _$AiAppDetectResultCopyWith<$Res> implements $AiAppDetectResultCopyWith<$Res> {
  factory _$AiAppDetectResultCopyWith(_AiAppDetectResult value, $Res Function(_AiAppDetectResult) _then) = __$AiAppDetectResultCopyWithImpl;
@override @useResult
$Res call({
 String id, bool installed, bool running, String? targetKind, String? targetValue, String? localIcon
});




}
/// @nodoc
class __$AiAppDetectResultCopyWithImpl<$Res>
    implements _$AiAppDetectResultCopyWith<$Res> {
  __$AiAppDetectResultCopyWithImpl(this._self, this._then);

  final _AiAppDetectResult _self;
  final $Res Function(_AiAppDetectResult) _then;

/// Create a copy of AiAppDetectResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? installed = null,Object? running = null,Object? targetKind = freezed,Object? targetValue = freezed,Object? localIcon = freezed,}) {
  return _then(_AiAppDetectResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,installed: null == installed ? _self.installed : installed // ignore: cast_nullable_to_non_nullable
as bool,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,targetKind: freezed == targetKind ? _self.targetKind : targetKind // ignore: cast_nullable_to_non_nullable
as String?,targetValue: freezed == targetValue ? _self.targetValue : targetValue // ignore: cast_nullable_to_non_nullable
as String?,localIcon: freezed == localIcon ? _self.localIcon : localIcon // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
