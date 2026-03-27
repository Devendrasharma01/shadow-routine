class DashboardRepository {
  // In a real app, this might fetch data from a local database or remote API.

  String getProfileImageUrl() {
    return 'https://static.wikia.nocookie.net/solo-leveling/images/e/e0/Jin-Woo_Manhwa_Profile.png';
  }

  List<Map<String, String>> getAttributeLabels() {
    return [
      {'label': 'STR', 'key': 'strength'},
      {'label': 'VIT', 'key': 'vitality'},
      {'label': 'AGI', 'key': 'agility'},
      {'label': 'INT', 'key': 'intelligence'},
    ];
  }
}
