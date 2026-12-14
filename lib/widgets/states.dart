import 'package:flutter/material.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../app/theme.dart';

/// Shared loading / empty / error looks, so every screen behaves the
/// same when there is nothing to show or the data can't be loaded.

/// What a screen shows for [snap] while it can't draw data yet:
/// a spinner while waiting, [ErrorState] after an error, or `null` when
/// the caller should draw the data itself (note: for a `Stream<X?>` the
/// data may still be null, e.g. "no plan yet", and that is the caller's
/// empty state, not an error).
///
/// Data beats an error: Firestore keeps serving its offline cache, so if
/// we have something, we show it.
Widget? snapshotState(AsyncSnapshot<Object?> snap, {VoidCallback? onRetry}) {
  if (snap.hasData) return null;
  if (snap.hasError) return ErrorState(error: snap.error, onRetry: onRetry);
  return switch (snap.connectionState) {
    ConnectionState.none || ConnectionState.waiting => const LoadingState(),
    _ => null,
  };
}

/// Wraps a stream for a `StreamProvider`, which holds ONE value type:
/// every event becomes an [AsyncSnapshot] with data, and an error becomes
/// one with the error (instead of Provider throwing it at the reader).
/// Use with `initialData: const AsyncSnapshot.waiting()` and
/// `catchError: snapshotError`.
Stream<AsyncSnapshot<T>> asSnapshots<T>(Stream<T> stream) =>
    stream.map((v) => AsyncSnapshot.withData(ConnectionState.active, v));

AsyncSnapshot<T> snapshotError<T>(BuildContext _, Object? error) =>
    AsyncSnapshot.withError(ConnectionState.active, error ?? StateError('?'));

class LoadingState extends StatelessWidget {
  const LoadingState({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(32),
    child: Center(child: CircularProgressIndicator()),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) =>
      _Message(icon: icon, title: null, body: message, action: action);
}

class ErrorState extends StatefulWidget {
  const ErrorState({super.key, this.error, this.onRetry});

  final Object? error;

  /// Re-listens (a Firestore listener is dead after an error).
  /// Null = no button, e.g. when the error can't go away by retrying.
  final VoidCallback? onRetry;

  @override
  State<ErrorState> createState() => _ErrorStateState();
}

class _ErrorStateState extends State<ErrorState> {
  @override
  void initState() {
    super.initState();
    // Once per error, not on every rebuild: the real reason
    // (e.g. permission-denied) for the developer, never for the user.
    debugPrint('load failed: ${widget.error}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Message(
      icon: Icons.cloud_off_outlined,
      title: l10n.loadErrorTitle,
      body: l10n.loadErrorBody,
      action: widget.onRetry == null
          ? null
          : OutlinedButton.icon(
              onPressed: widget.onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });

  final IconData icon;
  final String? title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Center(
        child: ConstrainedBox(
          // Short lines read better, also on a tablet or in landscape.
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colors.soft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 30, color: colors.onSoft),
              ),
              const SizedBox(height: 14),
              if (title != null) ...[
                Text(
                  title!,
                  style: text.titleMedium,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
              ],
              Text(
                body,
                style: text.bodyMedium?.copyWith(color: colors.muted),
                textAlign: TextAlign.center,
              ),
              if (action != null) ...[const SizedBox(height: 16), action!],
            ],
          ),
        ),
      ),
    );
  }
}
