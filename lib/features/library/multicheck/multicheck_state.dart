import 'package:flutter/foundation.dart';

class MulticheckState {
  final bool checking;
  final Set<String> checkedSourceKeys;

  new({required this.checking, required this.checkedSourceKeys});

  MulticheckState insert(String sourceKey) {
    return MulticheckState(
      checking: true,
      checkedSourceKeys: {...checkedSourceKeys, sourceKey},
    );
  }

  MulticheckState remove(String sourceKey) {
    return MulticheckState(
      checking: true,
      checkedSourceKeys: {...checkedSourceKeys.where((i) => i != sourceKey)},
    );
  }

  MulticheckState clear() {
    return MulticheckState(checking: false, checkedSourceKeys: {});
  }

  @override
  bool operator ==(Object other) {
    return other is MulticheckState &&
        checking == other.checking &&
        setEquals(checkedSourceKeys, other.checkedSourceKeys);
  }

  @override
  int get hashCode => Object.hash(checking, Object.hashAll(checkedSourceKeys));
}
