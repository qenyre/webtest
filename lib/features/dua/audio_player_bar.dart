import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../l10n/app_localizations.dart';

/// Compact player for the recitation attached to a dua. Shown only when the
/// entry carries an `audioUrl`.
class AudioPlayerBar extends StatefulWidget {
  const AudioPlayerBar({super.key, required this.url});

  final String url;

  @override
  State<AudioPlayerBar> createState() => _AudioPlayerBarState();
}

class _AudioPlayerBarState extends State<AudioPlayerBar> {
  final AudioPlayer _player = AudioPlayer();
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant AudioPlayerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      await _player.setUrl(widget.url);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _format(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    if (_failed) {
      return Row(
        children: <Widget>[
          Icon(Icons.error_outline_rounded,
              size: 18, color: theme.colorScheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.audioUnavailable,
              style: theme.textTheme.bodySmall,
            ),
          ),
          TextButton(onPressed: _load, child: Text(l10n.retry)),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
      ),
      child: StreamBuilder<PlayerState>(
        stream: _player.playerStateStream,
        builder: (BuildContext context, AsyncSnapshot<PlayerState> snapshot) {
          final playerState = snapshot.data;
          final processing = playerState?.processingState;
          final playing = playerState?.playing ?? false;
          final loading = processing == ProcessingState.loading ||
              processing == ProcessingState.buffering;

          return Row(
            children: <Widget>[
              IconButton(
                iconSize: 32,
                tooltip: playing ? l10n.actionPause : l10n.actionPlay,
                icon: loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        playing
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                      ),
                color: theme.colorScheme.primary,
                onPressed: loading
                    ? null
                    : () async {
                        if (playing) {
                          await _player.pause();
                        } else {
                          if (processing == ProcessingState.completed) {
                            await _player.seek(Duration.zero);
                          }
                          await _player.play();
                        }
                      },
              ),
              Expanded(
                child: StreamBuilder<Duration>(
                  stream: _player.positionStream,
                  builder: (
                    BuildContext context,
                    AsyncSnapshot<Duration> positionSnapshot,
                  ) {
                    final duration = _player.duration ?? Duration.zero;
                    final position = positionSnapshot.data ?? Duration.zero;
                    final maxMs = duration.inMilliseconds.toDouble();
                    final valueMs =
                        position.inMilliseconds.toDouble().clamp(0, maxMs);
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 6,
                            ),
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 14,
                            ),
                          ),
                          child: Slider(
                            value: maxMs <= 0 ? 0 : valueMs.toDouble(),
                            max: maxMs <= 0 ? 1 : maxMs,
                            onChanged: maxMs <= 0
                                ? null
                                : (double value) => _player.seek(
                                      Duration(milliseconds: value.round()),
                                    ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 12,
                            right: 12,
                            bottom: 6,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(_format(position),
                                  style: theme.textTheme.labelSmall),
                              Text(_format(duration),
                                  style: theme.textTheme.labelSmall),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
