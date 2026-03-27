class XPCalculator {
  static int calculateLevel(int xp) {
    // Basic level calculation logic
    return (xp / 1000).floor() + 1;
  }
}
