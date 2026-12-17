import 'dart:io';
import 'dart:typed_data';
import 'package:ask_jimmy/core/secret/secret.dart';
import 'package:ask_jimmy/shared/utls/mime_res.dart';
import 'package:minio/minio.dart';

class R2PackageService {
  late final Minio _minio;

  R2PackageService() {
    _minio = Minio(
      endPoint: endPoint,
      accessKey: accessKey,
      secretKey: secretKey,
      region: 'auto',
      useSSL: true,
    );
  }

  String _formatPublicUrl(String objectKey) {
    final domain = publicDomain.replaceAll(RegExp(r'/$'), '');
    final key = objectKey.replaceAll(RegExp(r'^/'), '');
    return '$domain/$key';
  }

  Future<String> _uploadFileBytes({
    required String objectKey,
    required File file,
    required String contentType,
  }) async {
    if (!await file.exists()) {
      throw FileSystemException('File does not exist at path', file.path);
    }

    final int fileSize = await file.length();
    final Stream<Uint8List> fileStream = file.openRead().cast<Uint8List>();

    await _minio.putObject(
      bucketName,
      objectKey,
      fileStream,
      size: fileSize,
      metadata: {'content-type': contentType},
    );

    return _formatPublicUrl(objectKey);
  }

  Future<String> uploadAvatar({
    required File file,
    required String uid,
    required String name,
  }) async {
    final extension = file.path.split('.').last.toLowerCase();
    final objectKey = 'users/avatars/$uid/${DateTime.now()}/$name.$extension';
    final contentType = mimeMap[extension] ?? 'application/octet-stream';

    return await _uploadFileBytes(
      objectKey: objectKey,
      file: file,
      contentType: contentType,
    );
  }
}
