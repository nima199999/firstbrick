import 'package:flutter/material.dart';

/// Keeps account actions out of the page until the selected account is ready.
class SupplierOpeningView extends StatefulWidget {
  const SupplierOpeningView({
    super.key,
    required this.loading,
    required this.onRetry,
    required this.builder,
  });
  final Future<void>? loading;
  final Future<void> Function() onRetry;
  final WidgetBuilder builder;

  @override
  State<SupplierOpeningView> createState() => _SupplierOpeningViewState();
}

class _SupplierOpeningViewState extends State<SupplierOpeningView> {
  Future<void>? _loading;
  @override
  void initState() {
    super.initState();
    _loading = widget.loading;
  }

  @override
  void didUpdateWidget(covariant SupplierOpeningView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.loading, widget.loading))
      _loading = widget.loading;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _loading,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done &&
          _loading != null) {
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('در حال آماده‌سازی صورتحساب تأمین‌کننده…'),
            ],
          ),
        );
      }
      if (snapshot.hasError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('اطلاعات تأمین‌کننده بارگذاری نشد.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => setState(() {
                  _loading = widget.onRetry();
                }),
                child: const Text('تلاش دوباره'),
              ),
            ],
          ),
        );
      }
      return widget.builder(context);
    },
  );
}
