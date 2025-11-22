// ===============================================================
// 🖼 EVIDENCIA DETAIL VIEW – PREMIUM
// Autor: Victor Arroyo
// Descripción:
// Visualiza imágenes, PDFs y videos como evidencia de capacitación.
// Incluye metadatos, zoom, visor pro y opción de eliminar.
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdfx/pdfx.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';            // 🔥 Necesario para PDFs desde URL
import 'dart:typed_data';   // 🔥 Necesario para bytes del PDF
import 'package:flutter/foundation.dart';

class EvidenciaDetailView extends StatefulWidget {
  final String capacitacionId;
  final String evidenciaId;

  const EvidenciaDetailView({
    super.key,
    required this.capacitacionId,
    required this.evidenciaId,
  });

  @override
  State<EvidenciaDetailView> createState() => _EvidenciaDetailViewState();
}

class _EvidenciaDetailViewState extends State<EvidenciaDetailView> {
  VideoPlayerController? _videoController;

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final evidenciaRef = FirebaseFirestore.instance
        .collection("capacitaciones")
        .doc(widget.capacitacionId)
        .collection("evidencias")
        .doc(widget.evidenciaId);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Evidencia"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Eliminar evidencia"),
                  content: const Text(
                      "¿Deseas eliminar esta evidencia? Esta acción no se puede deshacer."),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancelar")),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text("Eliminar",
                          style: TextStyle(color: Colors.red)),
                    )
                  ],
                ),
              );

              if (confirm == true) {
                await evidenciaRef.delete();
                if (mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),

      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: evidenciaRef.snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snap.data!.exists) {
            return const Center(child: Text("La evidencia no existe."));
          }

          final data = snap.data!.data()!;
          final tipo = data["tipo"];
          final url = data["url"];
          final nombre = data["nombre"] ?? "Evidencia";

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  nombre,
                  style: GoogleFonts.montserrat(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),

              Expanded(child: _buildViewer(tipo, url)),
            ],
          );
        },
      ),
    );
  }

  // -----------------------------------------------------------
  // VIEWER SEGÚN TIPO
  // -----------------------------------------------------------
  Widget _buildViewer(String tipo, String url) {
    switch (tipo) {
      case "imagen":
        return _imageViewer(url);

      case "pdf":
        return _pdfViewer(url);

      case "video":
        return _videoViewer(url);

      default:
        return const Center(child: Text("Tipo no soportado."));
    }
  }

  // -----------------------------------------------------------
  // IMAGEN — Zoom + pan (SIN CAMBIOS)
  // -----------------------------------------------------------
  Widget _imageViewer(String url) {
    return InteractiveViewer(
      maxScale: 5,
      child: Center(
        child: Image.network(
          url,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  // -----------------------------------------------------------
  // PDF – CORREGIDO (YA FUNCIONA)
  // -----------------------------------------------------------
  Widget _pdfViewer(String url) {
    return FutureBuilder<Uint8List>(
      future: _loadPdfBytes(url),   // 🔥 carga real del archivo
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return PdfView(
          controller: PdfController(
            document: PdfDocument.openData(snap.data!), // 🔥 documento válido
          ),
        );
      },
    );
  }

  // 🔥 FUNCIÓN REAL PARA DESCARGAR PDF DESDE INTERNET
  Future<Uint8List> _loadPdfBytes(String url) async {
    final client = HttpClient();
    final req = await client.getUrl(Uri.parse(url));
    final res = await req.close();
    return consolidateHttpClientResponseBytes(res);
  }

  // -----------------------------------------------------------
  // VIDEO – Reproductor (SE MANTIENE IGUAL)
  // -----------------------------------------------------------
  Widget _videoViewer(String url) {
    if (_videoController == null) {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(url))
        ..initialize().then((_) {
          setState(() {});
          _videoController!.play();
        });
    }

    if (!_videoController!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        ),
        VideoProgressIndicator(_videoController!, allowScrubbing: true),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(
                _videoController!.value.isPlaying
                    ? Icons.pause
                    : Icons.play_arrow,
              ),
              onPressed: () {
                setState(() {
                  _videoController!.value.isPlaying
                      ? _videoController!.pause()
                      : _videoController!.play();
                });
              },
            ),
          ],
        )
      ],
    );
  }
}
