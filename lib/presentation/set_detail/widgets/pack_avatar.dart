import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/images/app_image_cache_manager.dart';
import '../../../core/images/pokemon_go_hub_images.dart';
import '../../../core/utils/app_logger.dart';

/// Icône ronde d'un booster (utilisée par
/// [PackFilterBar][pack_filter_bar.dart] et par la liste des
/// boosters prioritaires des statistiques).
///
/// L'image vient de Pokémon GO Hub, retrouvée par code de set (voir
/// [PokemonGoHubImages.boosterUrl]) :
/// - set à plusieurs boosters : [packName] désigne le booster (ex:
///   "A1" + "Mewtwo") ;
/// - set à un seul booster : [packName] reste `null`, le code du set
///   suffit.
///
/// Affiche une icône générique quand aucune image n'est répertoriée
/// (boosters promo, set trop récent pour la table) ou que le
/// chargement échoue. Un échec de chargement est signalé par
/// [AppLogger], signe qu'un fichier a été renommé sur le site.
class PackAvatar extends StatelessWidget {
  const PackAvatar({
    required this.setId,
    this.packName,
    this.radius = 12,
    super.key,
  });

  final String setId;

  /// `null` pour l'icône du booster unique d'un set à un seul
  /// booster.
  final String? packName;

  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = PokemonGoHubImages.boosterUrl(setId, packName: packName);
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.black12,
      child: ClipOval(
        child: url == null
            ? const _FallbackIcon()
            : CachedNetworkImage(
                imageUrl: url,
                cacheManager: AppImageCacheManager.instance,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                placeholder: (context, _) => const SizedBox.shrink(),
                errorWidget: (context, failedUrl, error) {
                  AppLogger.log(
                    'ERROR',
                    'Icône de booster introuvable : $failedUrl ($error)',
                  );
                  return const _FallbackIcon();
                },
              ),
      ),
    );
  }
}

/// Icône générique d'un booster sans image.
class _FallbackIcon extends StatelessWidget {
  const _FallbackIcon();

  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.inventory_2_outlined, size: 14);
  }
}
