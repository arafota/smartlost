import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // TODO: Remplacez ces valeurs par vos propres credentials Supabase
  // Vous pouvez les trouver dans votre projet Supabase: Settings > API
  static const String supabaseUrl = 'https://avqbvuscqvstmmahuait.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImF2cWJ2dXNjcXZzdG1tYWh1YWl0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg1Nzc2OTEsImV4cCI6MjA4NDE1MzY5MX0.RnE1yRR_i0sWEmTHG5WuS5l_w_Es2a2WEitH182aW-8';

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }
}
