enum OnlineRouteEnum {
  usage('/v1/usage'),
  fingering('/v1/fingering'),
  variation('/v1/variation');

  const OnlineRouteEnum(this.path);

  final String path;
}
