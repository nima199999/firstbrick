/// A moving weighted average over physical inventory movements.
/// Missing historic prices and inventory shortages keep the cost provisional.
class WarehouseCostBasis {
  double quantity = 0;
  double? unitCost;

  void apply({
    required double qty,
    required int direction,
    required int price,
  }) {
    if (qty <= 0 || direction == 0) return;
    if (direction > 0) {
      if (quantity <= 0) {
        unitCost = price > 0 ? price.toDouble() : null;
      } else if (unitCost != null && price > 0) {
        unitCost = (quantity * unitCost! + qty * price) / (quantity + qty);
      } else {
        unitCost = null;
      }
      quantity += qty;
      if (quantity <= 0) unitCost = null;
    } else {
      quantity -= qty;
      if (quantity <= 0) unitCost = null;
    }
  }

  bool canPrice(double qty) => qty > 0 && quantity >= qty && unitCost != null;
}
