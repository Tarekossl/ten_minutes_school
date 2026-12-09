/// Settings for the fake API.
abstract final class MockApiConfig {
  /// A made-up host. The mock interceptor answers every request, so nothing is
  /// ever sent over the network.
  static const baseUrl = 'https://api.notice101.mock';

  static const noticesAsset = 'assets/mock/notices.json';

  /// How long `GET /notices` takes. The brief asks for 5 seconds so the
  /// skeleton can be checked; its Mock API section says "about half a second".
  /// Change it here.
  static const loadDelay = Duration(seconds: 5);

  /// How long a save takes. Kept short: the UI updates optimistically, and a
  /// forced failure should roll back soon enough to be clear in a demo.
  static const saveDelay = Duration(milliseconds: 800);

  /// How long an offline request takes to fail, like a quick timeout.
  static const offlineDelay = Duration(seconds: 1);
}
