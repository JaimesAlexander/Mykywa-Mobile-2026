import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/schedule_model.dart';
import 'package:mykywa_mobile/models/consultation_model.dart';

class SeedService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Seeds demo data into Firestore. Idempotent — skips if data already exists.
  /// Re-throws errors so the caller can display them in the UI.
  Future<void> seedDemoData() async {
    debugPrint('🌱 Starting database seed...');

    // Note: doc.set() overwrites data, making it inherently idempotent.
    // We removed the early-exit check here so if a previous seed
    // got interrupted halfway, this will repair the missing missing data.
    // 1. Seed Users
    final farmer = UserModel(
      uid: 'demo_farmer_1',
      email: 'farmer@mykywa.com',
      displayName: 'Carlos Ruiz',
      photoURL: 'https://i.pravatar.cc/150?u=demo_farmer_1',
      role: UserRole.farmer,
      walletBalance: 150.0,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      lastLogin: DateTime.now(),
    );

    final expert = UserModel(
      uid: 'demo_expert_1',
      email: 'expert@mykywa.com',
      displayName: 'Dra. María Gómez',
      photoURL: 'https://i.pravatar.cc/150?u=demo_expert_1',
      role: UserRole.expert,
      walletBalance: 2500.0,
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      lastLogin: DateTime.now(),
    );

    await _db.collection('users').doc(farmer.uid).set(farmer.toJson());
    await _db.collection('users').doc(expert.uid).set(expert.toJson());

    // 2. Seed Posts (Muro)
    final post1 = PostModel(
      id: 'post_1',
      authorId: farmer.uid,
      content:
          '¿Alguien ha probado este nuevo fertilizante orgánico para café? Me gustaría saber sus resultados. #agricultura #cafe',
      imageUrl:
          'https://images.unsplash.com/photo-1559825481-12a05cc00344?q=80&w=600&auto=format&fit=crop',
      likes: 12,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    );

    final post2 = PostModel(
      id: 'post_2',
      authorId: expert.uid,
      content:
          'Recordatorio: La temporada de lluvias se acerca. Es vital preparar el drenaje de sus cultivos de maíz rápido. ¡Consulten conmigo si necesitan ayuda!',
      likes: 45,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    );

    await _db.collection('posts').doc(post1.id).set(post1.toJson());
    await _db.collection('posts').doc(post2.id).set(post2.toJson());

    // 3. Seed Products — write createdAt as ISO string to match generated serializer
    final productData = {
      'id': 'product_1',
      'sellerId': expert.uid,
      'name': 'Fertilizante Premium NPK',
      'description':
          'Ideal para etapa de floración y frutos. Aumenta rendimiento hasta 30%.',
      'price': 45.0,
      'imageUrl':
          'https://images.unsplash.com/photo-1628352081506-83c43123ed6d?q=80&w=600&auto=format&fit=crop',
      'type': 'product',
      'createdAt':
          DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
    };

    await _db.collection('products').doc('product_1').set(productData);

    // 4. Seed Schedules
    final schedule1 = ScheduleModel(
      id: 'schedule_1',
      title: 'Asesoría en Control de Plagas',
      startTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
      instructorId: expert.uid,
      capacity: 10,
      currentBookings: 2,
    );

    await _db
        .collection('schedules')
        .doc(schedule1.id)
        .set(schedule1.toJson());

    // 5. Seed Consultations
    final consultation1 = ConsultationModel(
      id: 'consultation_1',
      expertId: expert.uid,
      farmerId: farmer.uid,
      status: ConsultationStatus.pending,
      durationMinutes: 30,
      price: 25.0,
      notes: 'Revisión de hojas amarillas en cultivo de tomate.',
      scheduledAt: DateTime.now().add(const Duration(days: 2)),
      createdAt: DateTime.now(),
    );

    await _db
        .collection('consultations')
        .doc(consultation1.id)
        .set(consultation1.toJson());

    debugPrint('✅ Database seed completed successfully!');
  }
}
