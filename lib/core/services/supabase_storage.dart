import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart' as b;

import '../helper_functions/constant.dart';
import 'storage_service.dart';

class SupAbaseStorageService implements StorageService {
  static late Supabase _supAbase;

  static createBuckets(String bucketName) async {
    var buckets = await _supAbase.client.storage.listBuckets();

    bool isBucketExits = false;

    for (var bucket in buckets) {
      if (bucket.id == bucketName) {
        isBucketExits = true;
        break;
      }
    }
    if (!isBucketExits) {
      await _supAbase.client.storage.createBucket(bucketName);
    }
  }

  static initSupAbase() async {
    _supAbase = await Supabase.initialize(
      url: kSupabaseUrl,
      anonKey: kSupabaseKey,
    );
  }

  @override
  Future<String> upLoadFile(File file, String path) async {
    try {
      final extension = b.extension(file.path);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}$extension';
      final storage = _supAbase.client.storage.from('fruits_images');
      await storage.upload('$path/$fileName', file);
      final publicUrl = storage.getPublicUrl('$path/$fileName');
      return publicUrl;
    } on Exception catch (e) {
      print('Supabase upload error: $e');
      rethrow;
    }
  }
}
