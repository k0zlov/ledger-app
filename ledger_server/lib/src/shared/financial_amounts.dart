int checkedMoney(BigInt amount, Never Function() outOfRange) {
  if (!amount.isValidInt) outOfRange();
  return amount.toInt();
}

double percentageOf(int amount, int total) =>
    total == 0 ? 0 : amount / total * 100;
