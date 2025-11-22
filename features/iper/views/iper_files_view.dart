import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;

class IperFilesView extends StatefulWidget {
  const IperFilesView({super.key});

  @override
  State<IperFilesView> createState() => _IperFilesViewState();
}

class _IperFilesViewState extends State<IperFilesView> {
  Map<String, List<FileSystemEntity>> archivosPorEmpresa = {};

  @override
  void initState() {
    super.initState();
    _cargarArchivos();
  }

  Future<void> _cargarArchivos() async {
    final dir = Directory('/storage/emulated/0/Download');
    if (!await dir.exists()) return;

    final files = dir
        .listSync()
        .where((f) => f.path.endsWith('.pdf') || f.path.endsWith('.xlsx'))
        .toList();

    final Map<String, List<FileSystemEntity>> agrupado = {};

    for (var file in files) {
      final nombre = p.basename(file.path);
      final partes = nombre.split('_');
      if (partes.length < 2) continue;

      final empresa = partes[1]; // ejemplo: iper_ENGINEERING...
      agrupado.putIfAbsent(empresa, () => []);
      agrupado[empresa]!.add(file);
    }

    setState(() => archivosPorEmpresa = agrupado);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Archivos IPER Generados',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF4CAF50),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: archivosPorEmpresa.isEmpty
          ? const Center(child: Text('No hay archivos generados aún'))
          : ListView(
        children: archivosPorEmpresa.entries.map((entry) {
          final empresa = entry.key;
          final files = entry.value;
          return ExpansionTile(
            leading: const Icon(Icons.folder, color: Color(0xFF4CAF50)),
            title: Text(
              empresa,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            children: files.map((file) {
              final nombre = p.basename(file.path);
              return ListTile(
                leading: Icon(
                  file.path.endsWith('.pdf')
                      ? Icons.picture_as_pdf
                      : Icons.table_chart,
                  color: file.path.endsWith('.pdf')
                      ? Colors.redAccent
                      : Colors.blueAccent,
                ),
                title: Text(nombre),
                onTap: () => OpenFile.open(file.path),
              );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }
}
