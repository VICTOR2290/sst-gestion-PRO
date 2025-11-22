import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sst_management/features/iper/data/iper_model.dart';
import 'package:sst_management/features/iper/data/iper_repository.dart';


final iperProvider = AsyncNotifierProvider<IPERNotifier, List<IPER>>(
  IPERNotifier.new,
);

class IPERNotifier extends AsyncNotifier<List<IPER>> {
  @override
  Future<List<IPER>> build() async {
    final repo = IPERRepository();
    return await repo.getIperList('empresa_demo');
  }

  Future<void> add(IPER iper) async {
    final repo = IPERRepository();
    await repo.saveIper(iper);
    final current = state.value ?? [];
    state = AsyncData([...current, iper]);
  }
}