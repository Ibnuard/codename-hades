import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/run/run_state.dart';
import '../notifiers/run_notifier.dart';

final runProvider = NotifierProvider<RunNotifier, RunState?>(RunNotifier.new);
