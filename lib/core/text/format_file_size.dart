String formatFileSize(int sizeBytes) =>
    '${(sizeBytes / 1024 / 1024).toStringAsFixed(2)} MiB';
