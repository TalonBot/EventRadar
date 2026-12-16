class AuthConfig {
  const AuthConfig({required this.url, required this.publishableKey});
  const AuthConfig.environment()
    : url = const String.fromEnvironment('SUPABASE_URL'),
      publishableKey = const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  final String url, publishableKey;
  static const callback = 'si.eventradar://auth/callback';
  static const recoveryCallback = 'si.eventradar://auth/recovery';
  bool get valid {
    final uri = Uri.tryParse(url);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        (uri.path.isEmpty || uri.path == '/') &&
        publishableKey.startsWith('sb_publishable_') &&
        publishableKey.length > 25;
  }
}
