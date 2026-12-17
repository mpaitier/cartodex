import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/images/app_image_cache_manager.dart';
import '../../../core/images/pokemon_tcg_exchange_images.dart';
import '../../../core/utils/app_logger.dart';

/// Icône ronde d'un booster (utilisée par
/// [PackFilterBar][pack_filter_bar.dart] et par la liste des
/// boosters prioritaires des statistiques).
///
/// L'image vient de pokemon-tcg.exchange, retrouvée par le seul nom du
/// booster [packName], tel qu'écrit dans `sets.json` (voir
/// [PokemonTcgExchangeImages.boosterUrl]) : aucun nom n'est partagé
/// entre deux sets.
///
/// Affiche une icône générique pour un booster promo, que le site
/// n'illustre pas, ou quand le chargement échoue. Un échec de
/// chargement est signalé par [AppLogger].
class PackAvatar extends StatelessWidget {
  const PackAvatar({
    required this.packName,
    this.radius = 12,
    super.key,
  });

  final String packName;

  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = PokemonTcgExchangeImages.boosterUrl(packName);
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
