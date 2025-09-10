class AppSecrets {
  // Pass at runtime:  --dart-define=OPENAI_API_KEY=your_key_here
  static const openaiApiKey = String.fromEnvironment('OPENAI_API_KEY');
}
