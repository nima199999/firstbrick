const bool isMarketerBuild = bool.fromEnvironment(
  'MARKETER_BUILD',
  defaultValue: false,
);

const String initialMainAppSmsPhone = String.fromEnvironment('MAIN_APP_PHONE');
