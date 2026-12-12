import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Copies a picked photo into the documents directory, which survives
/// restarts (the picker's own file lives in a temporary directory).
class PhotoStore {
  const PhotoStore();

  Future<String> keep(String pickedPath) async {
    final directory = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final target = '${directory.path}/profile_$stamp.jpg';
    await File(pickedPath).copy(target);
    return target;
  }
}
