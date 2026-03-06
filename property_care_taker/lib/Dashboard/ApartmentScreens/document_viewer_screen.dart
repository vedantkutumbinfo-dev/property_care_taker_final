import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DocumentViewerScreen extends StatelessWidget {
  final String url;

  const DocumentViewerScreen({
    super.key,
    required this.url,
  });

  bool get _isImage {
    final lower = url.toLowerCase();
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg');
  }

  bool get _isPdf {
    return url.toLowerCase().endsWith('.pdf');
  }

  Future<void> _openInBrowser(BuildContext context) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to open document")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Document"),
        backgroundColor: const Color(0xFF1FB198),
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_browser),
            onPressed: () => _openInBrowser(context),
            tooltip: "Open in browser",
          ),
        ],
      ),
      body: Center(
        child: _isImage
            ? InteractiveViewer(
                minScale: 0.5,
                maxScale: 4,
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const CircularProgressIndicator();
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Text(
                      "Failed to load image",
                      style: TextStyle(color: Colors.red),
                    );
                  },
                ),
              )
            : _isPdf
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.picture_as_pdf,
                        size: 80,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "PDF preview not supported",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1FB198),
                        ),
                        icon: const Icon(Icons.open_in_browser),
                        label: const Text("Open PDF"),
                        onPressed: () => _openInBrowser(context),
                      ),
                    ],
                  )
                : const Text(
                    "Unsupported file format",
                    style: TextStyle(fontSize: 16),
                  ),
      ),
    );
  }
}
