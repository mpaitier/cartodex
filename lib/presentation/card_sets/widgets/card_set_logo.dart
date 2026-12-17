import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/images/app_image_cache_manager.dart';
import '../../../core/images/pokemon_tcg_exchange_images.dart';
import '../../../core/utils/app_logger.dart';

/// Logo du set [setId], dans la langue de l'application, avec repli
/// sur une icône générique si le chargement échoue.
///
/// L'URL n'est pas stockée avec le set : elle est construite ici à
/// partir du code de set et de la langue courante (voir
/// [PokemonTcgExchangeImages.setLogoUrl]). Changer de langue dans les
/// paramètres change donc le logo tout de suite, sans resynchroniser.
///
/// Les logs (voir [AppLogger]) restent en place : INFO à l'affichage,
/// ERROR si le chargement échoue (set trop récent pour le site, par
/// exemple).
class CardSetLogo extends StatelessWidget {
  const CardSetLogo({required this.setId, super.key});

  final String setId;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final url = PokemonTcgExchangeImages.setLogoUrl(setId, languageCode);
    AppLogger.log('INFO', 'Logo de set : $url');
    return ColoredBox(
      color: Colors.black12,
      child: CachedNetworkImage(
        imageUrl: url,
        cacheManager: AppImageCacheManager.instance,
        fit: BoxFit.contain,
        placeholder: (context, _) => const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorWidget: (context, failedUrl, error) {
          AppLogger.log('ERROR', 'Logo de set introuvable : $failedUrl ($error)');
          return const Icon(Icons.broken_image_outlined);
        },
      ),
    );
  }
}
