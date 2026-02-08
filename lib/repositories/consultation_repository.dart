import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/consultation_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class ConsultationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<ConsultationModel> get _consultations =>
      _firestore.collection('consultations').withConverter<ConsultationModel>(
            fromFirestore: (snapshot, _) =>
                ConsultationModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (c, _) => c.toJson()..remove('id'),
          );

  // Get consultations for a farmer
  Stream<List<ConsultationModel>> getFarmerConsultations(String farmerId) {
    return _consultations
        .where('farmerId', isEqualTo: farmerId)
        .orderBy('scheduledAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  // Get consultations for an expert
  Stream<List<ConsultationModel>> getExpertConsultations(String expertId) {
    return _consultations
        .where('expertId', isEqualTo: expertId)
        .orderBy('scheduledAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  // Book a consultation
  Future<void> bookConsultation(ConsultationModel consultation) async {
    if (AuthService().currentUser == null) throw Exception('Unauthorized');
    await _consultations.add(consultation);
  }

  // Update status
  Future<void> updateStatus(String consultationId, ConsultationStatus status) async {
    await _consultations.doc(consultationId).update({'status': status.name});
  }

  // Cancel
  Future<void> cancelConsultation(String consultationId) async {
    await updateStatus(consultationId, ConsultationStatus.cancelled);
  }
}
