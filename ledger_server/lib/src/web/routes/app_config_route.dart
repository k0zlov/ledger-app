import 'package:serverpod/serverpod.dart';

class AppConfigWidget extends JsonWidget {
  AppConfigWidget({
    required this.apiUrl,
  }) : super(object: {'apiUrl': apiUrl});

  final String apiUrl;
}

class AppConfigRoute extends WidgetRoute {
  AppConfigRoute({
    required ServerConfig apiConfig,
  }) : widget = AppConfigWidget(apiUrl: apiConfig.apiUrl.toString());

  AppConfigWidget widget;

  @override
  Future<WebWidget> build(Session session, Request request) async {
    return widget;
  }
}

extension on ServerConfig {
  Uri get apiUrl => Uri(
    scheme: publicScheme,
    host: publicHost,
    port: publicPort,
  );
}
