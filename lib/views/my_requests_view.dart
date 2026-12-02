import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/my_requests_model.dart';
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
                const ListTile(title: Text('Todavía no enviaste solicitudes.')),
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
