import 'package:flutter/material.dart';

class LibraryLoadingComponent extends StatelessWidget {
  const LibraryLoadingComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}
