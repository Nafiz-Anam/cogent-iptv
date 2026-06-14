import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/branding_config.dart';
import '../../config/isp_config.dart';

final brandingProvider = Provider<BrandingConfig>((_) => ispConfig);
