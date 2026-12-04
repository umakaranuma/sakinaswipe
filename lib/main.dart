import 'package:flutter/widgets.dart';
import 'package:sakina_swipe/app/bootstrap.dart';
import 'package:sakina_swipe/app/sakina_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(SakinaApp(dependencies: await bootstrap()));
}
