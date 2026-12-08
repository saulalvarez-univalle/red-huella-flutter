import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/my_requests_model.dart';
import '../widgets/empty_state.dart';
import '../widgets/screen_state.dart';

class MyRequestsView extends StatelessWidget {
  const MyRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<MyRequestsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Mis solicitudes')),
      body: ScreenState(
        model: model,
        retry: model.load,
        child: RefreshIndicator(
          onRefresh: model.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            children: [
              if (!model.loading &&
                  model.error == null &&
                  model.requests.isEmpty)
                const EmptyState(
                  icon: Icons.assignment_outlined,
                  title: 'Todavía no enviaste solicitudes.',
                  hint: 'Elige una mascota del catálogo y toca '
                      '"Solicitar adopción".',
                ),
              for (final request in model.requests)
                ListTile(
                  title: Text(
                    request.mascotaNombre.isEmpty
                        ? 'Solicitud de adopción'
                        : request.mascotaNombre,
                  ),
                  subtitle: Text(request.estado),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
