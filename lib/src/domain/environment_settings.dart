class EnvironmentSettings {
  const EnvironmentSettings({
    this.isProduction = const bool.fromEnvironment('IS_PRODUCTION'),
  });

  final bool isProduction;
}
