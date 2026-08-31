import 'media_storage_service.dart';
import 'media_storage_service_stub.dart'
    if (dart.library.io) 'media_storage_service_io.dart'
    if (dart.library.js_interop) 'media_storage_service_web.dart'
    as implementation;

MediaStorageService createMediaStorageService() =>
    implementation.createMediaStorageService();
