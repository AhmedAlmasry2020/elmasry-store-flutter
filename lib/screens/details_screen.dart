// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/details_screen.dart - full game details + screenshots gallery.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../bloc/favorites_cubit.dart';
import '../models/game.dart';
import '../services/games_api.dart';
import '../theme.dart';

class DetailsScreen extends StatefulWidget {
  final Game game;

  const DetailsScreen({super.key, required this.game});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late final Future<GameDetail> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture =
        context.read<GamesApi>().fetchGameDetail(widget.game.id);
  }

  Future<void> _openGamePage() async {
    final uri = Uri.parse(widget.game.gameUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    return Scaffold(
      appBar: AppBar(
        title: Text(game.title,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, favs) {
              final isFav = favs.contains(game.id);
              return IconButton(
                tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.redAccent : Colors.white,
                ),
                onPressed: () =>
                    context.read<FavoritesCubit>().toggle(game),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<GameDetail>(
        future: _detailFuture,
        builder: (context, snapshot) {
          final detail = snapshot.data;
          return ListView(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: CachedNetworkImage(
                  imageUrl: game.thumbnail,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => Container(
                    color: AppTheme.surface,
                    child: const Icon(Icons.sports_esports, size: 64),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _InfoChip(Icons.category, game.genre),
                        _InfoChip(Icons.computer, game.platform),
                        _InfoChip(Icons.calendar_month, game.releaseDate),
                        if (detail != null && detail.status.isNotEmpty)
                          _InfoChip(Icons.circle, detail.status),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(game.shortDescription,
                        style: TextStyle(color: Colors.grey.shade300)),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _openGamePage,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.gold,
                        foregroundColor: Colors.black,
                      ),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Play for free'),
                    ),
                    const SizedBox(height: 24),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Center(
                        child: CircularProgressIndicator(
                            color: AppTheme.gold),
                      )
                    else if (snapshot.hasError)
                      Text('Could not load full details.',
                          style: TextStyle(color: Colors.grey.shade500))
                    else if (detail != null) ...[
                      if (detail.screenshots.isNotEmpty) ...[
                        const Text('Screenshots',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 160,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: detail.screenshots.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) => ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: detail.screenshots[index],
                                width: 260,
                                fit: BoxFit.cover,
                                errorWidget: (_, _, _) => Container(
                                  width: 260,
                                  color: AppTheme.surface,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      const Text('About this game',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        detail.description.trim(),
                        style: TextStyle(
                            color: Colors.grey.shade300, height: 1.5),
                      ),
                      const SizedBox(height: 24),
                      _InfoRow('Developer', game.developer),
                      _InfoRow('Publisher', game.publisher),
                      _InfoRow('Release date', game.releaseDate),
                      _InfoRow('Platform', game.platform),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.gold),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: TextStyle(color: Colors.grey.shade500)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
