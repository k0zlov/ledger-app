import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

abstract final class LedgerIcons {
  static const IconData account = Symbols.account_balance_wallet_rounded;
  static const IconData category = Symbols.category_rounded;
  static const IconData income = Symbols.trending_up_rounded;
  static const IconData expense = Symbols.trending_down_rounded;
  static const IconData transfer = Symbols.swap_horiz_rounded;
  static const IconData transactions = Symbols.receipt_long_rounded;
  static const IconData home = Symbols.home_rounded;
  static const IconData analytics = Symbols.monitoring_rounded;
  static const IconData budgets = Symbols.savings_rounded;
  static const IconData profile = Symbols.person_rounded;
  static const IconData calendar = Symbols.calendar_month_rounded;
  static const IconData expand = Symbols.keyboard_arrow_down_rounded;
  static const IconData back = Symbols.arrow_back_rounded;
  static const IconData forward = Symbols.arrow_forward_rounded;
  static const IconData close = Symbols.close_rounded;
  static const IconData check = Symbols.check_rounded;
  static const IconData subtract = Symbols.remove_rounded;
  static const IconData add = Symbols.add_rounded;
  static const IconData search = Symbols.search_rounded;
  static const IconData receiptCamera = Symbols.photo_camera_rounded;
  static const IconData upload = Symbols.upload_rounded;
  static const IconData info = Symbols.info_rounded;
  static const IconData warning = Symbols.error_rounded;
  static const IconData delete = Symbols.delete_rounded;
  static const IconData settings = Symbols.settings_rounded;
  static const IconData visibility = Symbols.visibility_rounded;
  static const IconData visibilityOff = Symbols.visibility_off_rounded;
  static const IconData more = Symbols.more_horiz_rounded;

  static const _byId = <String, IconData>{
    'wallet': account,
    'account_balance_wallet': account,
    'account_balance': Symbols.account_balance_rounded,
    'credit_card': Symbols.credit_card_rounded,
    'savings': Symbols.savings_rounded,
    'home': home,
    'shopping_cart': Symbols.shopping_cart_rounded,
    'restaurant': Symbols.restaurant_rounded,
    'directions_car': Symbols.directions_car_rounded,
    'shopping_bag': Symbols.shopping_bag_rounded,
    'medical_services': Symbols.medical_services_rounded,
    'movie': Symbols.movie_rounded,
    'school': Symbols.school_rounded,
    'more_horiz': more,
    'payments': Symbols.payments_rounded,
    'work': Symbols.work_rounded,
    'trending_up': income,
    'trending_down': expense,
    'swap_horiz': transfer,
    'redeem': Symbols.redeem_rounded,
    'category': category,
    'receipt_long': transactions,
  };

  static IconData forId(String id) => _byId[id] ?? category;
}
