import 'package:flutter/widgets.dart';

import '../design/currency.dart';

/// The user's currency, for everything below it.
class MoneyScope extends InheritedWidget {
  const MoneyScope({super.key, required this.currency, required super.child});
  final Currency currency;

  @override
  bool updateShouldNotify(MoneyScope old) => old.currency != currency;
}

/// The currency to show amounts in here.
Currency moneyOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<MoneyScope>()?.currency ??
    Currency.ringgit;
