class AppConfig {
  static const supabaseUrl = 'https://bypijwamsuwhqygsaygv.supabase.co';
  static const supabaseAnonKey =
      'sb_publishable_hWOSyHbuJSE4hSzFHtbR6g_1noxJBD8';

  static bool get isConfigured =>
      supabaseUrl.startsWith('https://') &&
      !supabaseAnonKey.startsWith('YOUR_') &&
      supabaseAnonKey.isNotEmpty;
}
