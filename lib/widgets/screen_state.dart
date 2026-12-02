import 'package:material_ui/material_ui.dart';

import '../viewmodels/screen_model.dart';

class ScreenState extends StatefulWidget {
  const ScreenState({
    super.key,
    required this.model,
    required this.child,
    this.retry,
  });

  final ScreenModel model;
  final Widget child;
  final VoidCallback? retry;

  @override
  State<ScreenState> createState() => _ScreenStateState();
}

class _ScreenStateState extends State<ScreenState> {
  @override
  void initState() {
    super.initState();
    widget.model.addListener(_onChange);
    if (widget.model.error != null) _onChange();
  }

  @override
  void didUpdateWidget(ScreenState oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.model == widget.model) return;
    oldWidget.model.removeListener(_onChange);
    widget.model.addListener(_onChange);
  }

  void _onChange() {
    final error = widget.model.error;
    if (error == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.model.error != error) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    });
  }

  @override
  void dispose() {
    widget.model.removeListener(_onChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    return Column(
      children: [
        if (model.loading) const LinearProgressIndicator(),
        if (model.error case final error?)
          ListTile(
            title: Text(error),
            trailing: widget.retry == null
                ? null
                : TextButton(
                    onPressed: widget.retry,
                    child: const Text('Reintentar'),
                  ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}
