import 'dart:io';

import 'package:ledger_server/src/cache_busting.dart';
import 'package:ledger_server/src/generated/serverpod.dart';
import 'package:ledger_server/src/web/routes/app_config_route.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:serverpod_cloud_storage/serverpod_cloud_storage.dart';

/// The starting point of the Serverpod server.
Future<void> run(List<String> args) async {
  // Initialize Serverpod. The generated Serverpod class is already connected
  // with your project's generated code.
  final pod = Serverpod(args);

  // Initialize authentication services for the server.
  // Token managers will be used to validate and issue authentication keys,
  // and the identity providers will be the authentication options available for users.
  pod
    ..initializeAuthServices(
      tokenManagerBuilders: [
        // Use JWT for authentication keys towards the server.
        JwtConfigFromPasswords(),
      ],
      identityProviderBuilders: [
        // Configure the email identity provider for email/password authentication.
        // The default setup works with Serverpod Cloud without configuration. In
        // development the verification codes are logged to the console, and in
        // staging and production they are sent through the Serverpod Cloud email
        // service. If you want to use a custom provider for sending emails, use
        // `EmailIdpConfigFromPasswords`.
        ServerpodCloudEmailIdpConfig(
          appDisplayName: 'ledger',
        ),
      ],
    )
    // Serve the default web page's static files under /web.
    ..webServer.addRoute(
      StaticRoute.withCacheBusting(cacheBustingConfig),
      cacheBustingConfig.mountPrefix,
    )
    // Serve the server's API URL to the Flutter app.
    ..webServer.addRoute(
      AppConfigRoute(apiConfig: pod.config.apiServer),
      '/assets/assets/config.json',
    );

  // Checks if the flutter web app has been built and serves it if it has.
  final appDir = Directory(Uri(path: 'web/app').toFilePath());
  if (appDir.existsSync()) {
    // Serve the Flutter web app under /.
    // For WASM builds, pass enableWasmHeaders: true to FlutterRoute and
    // build the Flutter app with --wasm.
    pod.webServer.addRoute(
      FlutterRoute(appDir),
    );
  } else {
    // If the flutter web app has not been built, serve the build app page.
    final defaultRoute = StaticRoute.file(
      File(
        Uri(path: 'web/pages/build_flutter_app.html').toFilePath(),
      ),
    );

    pod.webServer.addMiddleware(
      FallbackMiddleware(
        fallback: defaultRoute,
        on: (response) => response.statusCode == 404,
      ).call,
      '/',
    );

    pod.webServer.addRoute(
      defaultRoute,
      '/**',
    );
  }

  // Configure cloud storage.
  // This setup works with Serverpod Cloud without extra configuration.
  // If you want to use a custom provider for cloud storage, replace these
  // with your preferred provider.
  pod
    ..addCloudStorage(
      await ServerpodCloudProvider.private(
        fallback: () => DatabaseCloudStorage('private'),
      ),
    )
    ..addCloudStorage(
      await ServerpodCloudProvider.public(
        fallback: () => DatabaseCloudStorage('public'),
      ),
    );

  // Start the server.
  await pod.start();
}
