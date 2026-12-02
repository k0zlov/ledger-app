import 'package:ledger_server/src/generated/protocol.dart';

const defaultCategories =
    <CategoryType, List<({String name, String icon, String color})>>{
      CategoryType.expense: [
        (name: 'Housing', icon: 'home', color: '#4F46E5'),
        (name: 'Groceries', icon: 'shopping_cart', color: '#15803D'),
        (name: 'Dining', icon: 'restaurant', color: '#C2410C'),
        (name: 'Transportation', icon: 'directions_car', color: '#0369A1'),
        (name: 'Shopping', icon: 'shopping_bag', color: '#BE185D'),
        (name: 'Health', icon: 'medical_services', color: '#B91C1C'),
        (name: 'Entertainment', icon: 'movie', color: '#7E22CE'),
        (name: 'Education', icon: 'school', color: '#4338CA'),
        (name: 'Other', icon: 'more_horiz', color: '#64748B'),
      ],
      CategoryType.income: [
        (name: 'Salary', icon: 'payments', color: '#15803D'),
        (name: 'Freelance', icon: 'work', color: '#0F766E'),
        (name: 'Investments', icon: 'trending_up', color: '#0369A1'),
        (name: 'Gifts', icon: 'redeem', color: '#BE185D'),
        (name: 'Other', icon: 'more_horiz', color: '#64748B'),
      ],
    };
