import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/images/app_image_cache_manager.dart';
import '../../../core/utils/app_logger.dart';

/// Logo du set, avec repli sur une icône générique tant que [url]
/// est `null` ou que le chargement échoue.
///
/// [url] est l'adresse complète du logo sur Pokémon GO Hub (voir
/// `CardSetModel.fromJson` et `PokemonGoHubImages`). Les logs (voir
/// [AppLogger]) restent en place : INFO à l'affichage, ERROR si le
/// chargement échoue, pour repérer un fichier renommé sur le site.
class CardSetLogo extends StatelessWidget {
  const CardSetLogo({required this.url, super.key});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null) {
      return const ColoredBox(
        color: Colors.black12,
        child: Icon(Icons.style_outlined),
      );
    }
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