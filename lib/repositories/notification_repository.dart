import 'dart:async';
import 'package:mykywa_mobile/models/notification_model.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class NotificationRepository {
  // Mock data for immediate UI development.
  // In a real scenario, this would connect to Firebase Firestore.
  
  final _notificationsController = StreamController<List<NotificationModel>>.broadcast();
  List<NotificationModel> _mockNotifications = [];

  NotificationRepository() {
    _initializeMockData();
  }

  void _initializeMockData() {
    _mockNotifications = [
      NotificationModel(
        id: '1',
        title: 'Asesoría Confirmada',
        message: 'Tu asesoría "Asesoría de Café Especial" ha sido confirmada para mañana.',
        type: NotificationType.booking,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        isRead: false,
      ),
      NotificationModel(
        id: '2',
        title: 'Nuevo Mensaje',
        message: 'Carlos te ha enviado un mensaje sobre tu publicación.',
        type: NotificationType.message,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        isRead: false,
      ),
      NotificationModel(
        id: '3',
        title: 'Alerta del Clima',
        message: 'Se pronostican fuertes lluvias en tu zona para el fin de semana.',
        type: NotificationType.alert,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        isRead: true,
      ),
      NotificationModel(
        id: '4',
        title: 'Bienvenido a Agromapp',
        message: 'Completa tu perfil para acceder a todas las funciones de la comunidad.',
        type: NotificationType.system,
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
        isRead: true,
      ),
    ];
    
    // Simulate initial delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!_notificationsController.isClosed) {
        _notificationsController.add(_mockNotifications);
      }
    });
  }

  Stream<List<NotificationModel>> getUserNotifications() {
    final user = AuthService().currentUser;
    if (user == null) {
      return Stream.value([]);
    }
    
    // Re-emit current state to new subscribers
    Future.microtask(() {
      if (!_notificationsController.isClosed) {
        _notificationsController.add(_mockNotifications);
      }
    });
    
    return _notificationsController.stream;
  }

  Future<void> markAsRead(String notificationId) async {
    final index = _mockNotifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _mockNotifications[index] = _mockNotifications[index].copyWith(isRead: true);
      _notificationsController.add(_mockNotifications);
    }
  }

  Future<void> markAllAsRead() async {
    _mockNotifications = _mockNotifications.map((n) => n.copyWith(isRead: true)).toList();
    _notificationsController.add(_mockNotifications);
  }

  void dispose() {
    _notificationsController.close();
  }
}
