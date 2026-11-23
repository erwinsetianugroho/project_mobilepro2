import 'package:flutter/material.dart';
import 'package:ubsi_sport/models/event_model.dart';

class EventCover extends StatelessWidget {
  final EventModel event;
  final double? height;
  final double? width;

  const EventCover({super.key, required this.event, this.height, this.width});

  IconData get _icon {
    switch (event.primarySportType) {
      case 'futsal':
        return Icons.sports_soccer_rounded;
      case 'badminton':
        return Icons.sports_tennis_rounded;
      case 'basket':
        return Icons.sports_basketball_rounded;
      case 'voli':
        return Icons.sports_volleyball_rounded;
      case 'padel':
        return Icons.sports_tennis_rounded;
      default:
        return event.isTurnamen
            ? Icons.emoji_events_rounded
            : Icons.celebration_rounded;
    }
  }

  List<Color> get _colors {
    switch (event.primarySportType) {
      case 'futsal':
        return const [Color(0xFF34D399), Color(0xFF0F766E)];
      case 'badminton':
        return const [Color(0xFF60A5FA), Color(0xFF7C3AED)];
      case 'basket':
        return const [Color(0xFFFBBF24), Color(0xFFEA580C)];
      case 'voli':
        return const [Color(0xFFF472B6), Color(0xFFDB2777)];
      case 'padel':
        return const [Color(0xFF22D3EE), Color(0xFF0E7490)];
      default:
        return const [Color(0xFF0B5ED7), Color(0xFF00B4DB)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final poster = event.posterUrl?.trim() ?? '';
    if (poster.isEmpty) {
      return _buildArtwork();
    }

    return SizedBox(
      height: height,
      width: width ?? double.infinity,
      child: Image.network(
        poster,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _buildArtwork(showIcon: false);
        },
        errorBuilder: (_, __, ___) => _buildArtwork(),
      ),
    );
  }

  Widget _buildArtwork({bool showIcon = true}) {
    final colors = _colors;

    return SizedBox(
      height: height,
      width: width ?? double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shortest = constraints.biggest.shortestSide.isFinite
              ? constraints.biggest.shortestSide
              : 120.0;

          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  top: -shortest * 0.4,
                  right: -shortest * 0.2,
                  child: _buildBlob(
                    shortest * 1.1,
                    Colors.white.withOpacity(0.14),
                  ),
                ),
                Positioned(
                  bottom: -shortest * 0.5,
                  left: -shortest * 0.25,
                  child: _buildBlob(
                    shortest * 1.2,
                    Colors.white.withOpacity(0.10),
                  ),
                ),
                if (showIcon)
                  Center(
                    child: Icon(
                      _icon,
                      size: shortest * 0.48,
                      color: Colors.white.withOpacity(0.92),
                      shadows: [
                        Shadow(
                          color: colors.last.withOpacity(0.45),
                          blurRadius: shortest * 0.12,
                          offset: Offset(0, shortest * 0.04),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
      ),
    );
  }
}

class EventDateBadge extends StatelessWidget {
  final EventModel event;

  const EventDateBadge({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.16),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            event.dayNumber,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0A192F),
              height: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            event.monthShort,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D6EFD),
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class EventStatusChip extends StatelessWidget {
  final EventModel event;
  final bool compact;

  const EventStatusChip({super.key, required this.event, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final label = event.statusLabel;
    if (label == null) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: event.statusColor.withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule_rounded,
            size: compact ? 11 : 13,
            color: event.statusColor,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 9.5 : 10.5,
              fontWeight: FontWeight.w800,
              color: event.statusColor,
            ),
          ),
        ],
      ),
    );
  }
}

class EventCategoryChip extends StatelessWidget {
  final EventModel event;
  final bool compact;

  const EventCategoryChip({
    super.key,
    required this.event,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = event.isTurnamen
        ? const Color(0xFF0D6EFD)
        : const Color(0xFF7C3AED);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            event.isTurnamen
                ? Icons.emoji_events_rounded
                : Icons.celebration_rounded,
            size: compact ? 11 : 13,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            event.categoryDisplay,
            style: TextStyle(
              fontSize: compact ? 9.5 : 10.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
