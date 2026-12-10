import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

export 'app/app.dart' show FreshLifeApp;

void main() => runApp(const ProviderScope(child: FreshLifeApp()));
