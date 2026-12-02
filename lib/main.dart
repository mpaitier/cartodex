import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection_container.dart' as di;
import 'core/images/memory_image_cache_config.dart';
import 'firebase_options.dart';
import 'presentation/card_display/bloc/card_display_style_cubit.dart';
import 'presentation/language/bloc/language_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Plus de place pour les images décodées, pour qu'elles restent en
  // mémoire d'un écran à l'autre (voir MemoryImageCacheConfig).
  MemoryImageCacheConfig.apply();
  // Configuration générée par `flutterfire configure` (voir README) :
  // une seule source pour Android, iOS et, plus tard, le web, qui n'a
  // pas d'équivalent à google-services.json.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await di.init();
  // Langue enregistrée relue avant le premier affichage, pour que
  // l'app ne s'ouvre pas une fraction de seconde dans une autre langue.
  await di.sl<LanguageCubit>().load();
  // Même chose pour le style des cartes : la grille d'un set ne doit
  // pas changer de rendu juste après son ouverture.
  await di.sl<CardDisplayStyleCubit>().load();
  runApp(const CartodexApp());
}
