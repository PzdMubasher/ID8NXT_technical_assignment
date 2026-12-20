import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_sync_gateway.dart';

/// Sends a locally stored visit to the Firestore `visits` collection.
class SyncService implements VisitSyncGateway {
  const SyncService(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<bool> send(Visit visit) async {
    String? photoBase64;
    final photoPath = visit.photoPath;
    if (photoPath != null) {
      final photo = File(photoPath);
      if (!await photo.exists()) {
        throw FileSystemException('Visit photo is missing', photoPath);
      }
      final photoBytes = await photo.readAsBytes();
      if (photoBytes.length > maxSyncedPhotoBytes) {
        throw StateError('Compressed visit photo exceeds the sync size limit.');
      }
      photoBase64 = base64Encode(photoBytes);
    }

    final data = <String, Object?>{
      'localId': visit.id,
      'shopName': visit.shopName,
      'outcome': visit.outcome.name,
      'note': visit.note,
      'visitedAt': Timestamp.fromDate(visit.visitedAt),
      'syncedAt': FieldValue.serverTimestamp(),
      if (photoBase64 != null) ...{
        'photoBase64': photoBase64,
        'photoContentType': 'image/jpeg',
      },
    };
    await _firestore
        .collection('visits')
        .doc(visit.id.toString())
        .set(data)
        .timeout(const Duration(seconds: 15));
    return true;
  }
}

/// Keeps local logging available on platforms without Firebase configuration.
class UnavailableVisitSyncGateway implements VisitSyncGateway {
  const UnavailableVisitSyncGateway();

  @override
  Future<bool> send(Visit visit) async => false;
}
