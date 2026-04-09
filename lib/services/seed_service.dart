import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/schedule_model.dart';
import 'package:mykywa_mobile/models/consultation_model.dart';
import 'package:mykywa_mobile/models/crop_model.dart';
import 'package:mykywa_mobile/models/pest_model.dart';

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
      bio: 'Agricultor con 10 años de experiencia en cultivos tropicales. Apasionado por la agricultura sostenible.',
      activityTitle: 'Agricultor (actividad principal)',
      location: 'Antioquia, Colombia',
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
      bio: 'Veterinaria especializada en sanidad vegetal y control biológico de plagas. Consultora independiente.',
      activityTitle: 'Veterinario (actividad principal)',
      location: 'Bogotá, Colombia',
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

    // 6. Seed Crops (Cultivos)
    await _seedCrops(expert.uid);

    // 7. Seed Pests (Plagas)
    await _seedPests(expert.uid);

    debugPrint('✅ Database seed completed successfully!');
  }

  Future<void> _seedCrops(String expertUid) async {
    final crops = [
      CropModel(
        id: 'crop_aguacate',
        name: 'Aguacate',
        scientificName: 'Persea americana',
        commonNames: ['Avocado', 'Palta', 'Aguaco'],
        imageUrl: 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?q=80&w=600&auto=format&fit=crop',
        category: 'Frutales',
        family: 'Lauraceae',
        classification: 'Frutales',
        description: 'El aguacate es un fruto originario de Mesoamérica, ampliamente cultivado en regiones tropicales y subtropicales.',
        morphology: 'Aproximadamente, el árbol de aguacate puede alcanzar de 10 a 12 metros de altura con troncos de diámetro de hasta 30-60 cm. Las hojas son alternas, de forma ovalada a elíptica.',
        roots: 'El aguacate se caracteriza por un sistema radicular superficial, por lo que necesita suelos bien drenados que faciliten la aireación.',
        stem: 'La corteza es de color gris parduzco, con tendencia a agrietarse de manera longitudinal y volverse rugosa.',
        leaves: 'Hojas persistentes, alternas, pecioladas, de 8-40 cm de longitud, coriáceas.',
        flowers: 'Flores perfectas en racimos, pequeñas de color amarillo verdoso.',
        fruits: 'El fruto de forma variable: periforme, globoso u ovoide, de 7 a 20 cm de largo.',
        fertilization: 'Requiere fertilización rica en nitrógeno, potasio y zinc. Se recomienda aplicar fertilizante 3 veces al año.',
        propagation: 'Se propaga por injerto de yema o por semilla. El injerto garantiza la calidad del fruto.',
        watering: 'Riego moderado pero constante. Evitar encharcamiento que provoca pudrición de raíz.',
        irrigationSystems: 'Se recomienda riego por goteo o microaspersión para mantener humedad uniforme.',
        soil: 'Prefiere suelos francos, profundos, bien drenados con pH entre 5.5 y 7.0.',
        monitoring: 'Monitoreo constante de plagas como trips, ácaros y barrenadores del hueso.',
        greenhouses: 'En climas fríos se puede cultivar en invernaderos con control de temperatura entre 20-25°C.',
        machinery: 'Cosecha manual con tijeras de podar. Para grandes extensiones se usan plataformas elevadoras.',
        certifications: 'Global GAP, Orgánico USDA, Rainforest Alliance.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
      CropModel(
        id: 'crop_tomate',
        name: 'Tomate',
        scientificName: 'Solanum lycopersicum',
        commonNames: ['Jitomate', 'Tomato'],
        imageUrl: 'https://images.unsplash.com/photo-1592841200221-a6898f307baa?q=80&w=600&auto=format&fit=crop',
        category: 'Hortalizas',
        family: 'Solanaceae',
        classification: 'Hortalizas',
        description: 'El tomate es una de las hortalizas más cultivadas y consumidas a nivel mundial.',
        morphology: 'Planta herbácea anual o perenne de corta vida, de porte rastrero o erecto según la variedad.',
        roots: 'Sistema radicular pivotante que puede alcanzar hasta 60 cm de profundidad, con abundantes raíces laterales.',
        stem: 'Tallo principal anguloso, pubescente, de 2-4 cm de diámetro.',
        leaves: 'Compuestas, imparipinnadas con 7-9 folíolos de bordes dentados.',
        flowers: 'Flores amarillas agrupadas en racimos, con 5 pétalos soldados.',
        fruits: 'Baya carnosa de forma variable, generalmente roja al madurar.',
        fertilization: 'Requiere alto aporte de potasio durante fructificación. NPK balanceado.',
        propagation: 'Por semilla en semillero, trasplante a los 30-40 días.',
        watering: 'Riego regular, 2-3 veces por semana. Evitar mojar el follaje.',
        soil: 'Suelos francos, ricos en materia orgánica, pH 5.8-7.0.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
      CropModel(
        id: 'crop_cafe',
        name: 'Café',
        scientificName: 'Coffea arabica',
        commonNames: ['Coffee', 'Cafeto'],
        imageUrl: 'https://images.unsplash.com/photo-1447933601403-0c6688de566e?q=80&w=600&auto=format&fit=crop',
        category: 'Frutales',
        family: 'Rubiaceae',
        classification: 'Frutales',
        description: 'El café es uno de los cultivos más importantes del trópico, base económica de muchas regiones.',
        morphology: 'Arbusto perenne de 2-5 metros, con ramas laterales opuestas y horizontales.',
        roots: 'Raíz pivotante con raíces laterales superficiales en los primeros 30 cm.',
        leaves: 'Hojas opuestas, ovaladas, brillantes, de color verde oscuro.',
        flowers: 'Flores blancas, fragantes, agrupadas en las axilas foliares.',
        fruits: 'Drupa ovoide (cereza) que contiene dos semillas (granos de café).',
        fertilization: 'Requiere nitrógeno, fósforo y potasio. Aplicar cada 3-4 meses.',
        propagation: 'Por semilla en germinador o por estaca. La semilla es el método más común.',
        watering: 'Necesita entre 1500-2000 mm de lluvia anuales, bien distribuidos.',
        soil: 'Suelos volcánicos, profundos, bien drenados. pH 4.5-5.5.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
      CropModel(
        id: 'crop_maiz',
        name: 'Maíz',
        scientificName: 'Zea mays',
        commonNames: ['Corn', 'Choclo', 'Elote'],
        imageUrl: 'https://images.unsplash.com/photo-1551754655-cd27e38d2076?q=80&w=600&auto=format&fit=crop',
        category: 'Cereales',
        family: 'Poaceae',
        classification: 'Cereales',
        description: 'El maíz es el cereal más producido en el mundo, fundamental en la alimentación de América Latina.',
        morphology: 'Planta anual robusta de 1-4 metros de altura, con tallo sólido y nudoso.',
        roots: 'Sistema radicular fibroso y adventicio, con raíces de sostén.',
        leaves: 'Hojas largas, lanceoladas, de 30-100 cm de largo.',
        flowers: 'Planta monoica: inflorescencia masculina (panoja) y femenina (mazorca).',
        fruits: 'Cariopsis (grano) dispuesto en hileras sobre la mazorca.',
        fertilization: 'Alto requerimiento de nitrógeno. Aplicar en dos dosis: siembra y aporque.',
        propagation: 'Siembra directa por semilla a 5-7 cm de profundidad.',
        watering: 'Necesita 500-800 mm durante el ciclo. Crítico durante floración.',
        soil: 'Suelos francos a franco-arcillosos, pH 5.5-7.0.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
      CropModel(
        id: 'crop_frijol',
        name: 'Fríjol',
        scientificName: 'Phaseolus vulgaris',
        commonNames: ['Bean', 'Poroto', 'Judía'],
        imageUrl: 'https://images.unsplash.com/photo-1551462147-ff29053bfc14?q=80&w=600&auto=format&fit=crop',
        category: 'Leguminosas',
        family: 'Fabaceae',
        classification: 'Leguminosas',
        description: 'El fríjol es la leguminosa más importante para consumo humano directo en América Latina.',
        morphology: 'Planta herbácea anual, de hábito determinado o indeterminado según la variedad.',
        roots: 'Raíz pivotante con nódulos de bacterias fijadoras de nitrógeno (Rhizobium).',
        leaves: 'Hojas trifoliadas con folíolos ovalados.',
        flowers: 'Flores papilionáceas blancas, rosadas o moradas.',
        fruits: 'Vaina dehiscente con 4-8 semillas.',
        fertilization: 'Bajo requerimiento de nitrógeno por fijación biológica. Requiere fósforo.',
        propagation: 'Siembra directa por semilla.',
        watering: 'Moderado, 400-600 mm durante el ciclo.',
        soil: 'Suelos francos, bien drenados, pH 5.5-6.5.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
      CropModel(
        id: 'crop_arroz',
        name: 'Arroz',
        scientificName: 'Oryza sativa',
        commonNames: ['Rice', 'Paddy'],
        imageUrl: 'https://images.unsplash.com/photo-1536304993881-460e32f50669?q=80&w=600&auto=format&fit=crop',
        category: 'Cereales',
        family: 'Poaceae',
        classification: 'Cereales',
        description: 'El arroz es el alimento básico para más de la mitad de la población mundial.',
        morphology: 'Planta herbácea anual, de 60-180 cm de altura con tallos cilíndricos huecos.',
        roots: 'Raíces fibrosas y superficiales adaptadas a condiciones de inundación.',
        leaves: 'Hojas alternas, lineales, de 50-100 cm de largo.',
        flowers: 'Panícula terminal con espiguillas unifloras.',
        fruits: 'Cariopsis envuelto en glumas (cascarilla).',
        fertilization: 'Alto requerimiento de nitrógeno. Aplicar urea fraccionada.',
        propagation: 'Trasplante de plántulas o siembra directa al voleo.',
        watering: 'Cultivo de inundación. Lámina de agua de 5-10 cm constante.',
        soil: 'Suelos arcillosos que retengan agua. pH 5.0-6.5.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
    ];

    for (final crop in crops) {
      await _db.collection('crops').doc(crop.id).set(crop.toJson()..remove('id'));
    }
    debugPrint('🌱 Seeded ${crops.length} crops');
  }

  Future<void> _seedPests(String expertUid) async {
    final pests = [
      PestModel(
        id: 'pest_antracnosis',
        name: 'Antracnosis',
        scientificName: 'Colletotrichum gloeosporioides',
        description: 'Enfermedad fúngica que afecta hojas, flores y frutos causando manchas oscuras necróticas. Es una de las enfermedades más comunes en cultivos tropicales.',
        imageUrl: 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?q=80&w=600&auto=format&fit=crop',
        associatedCropId: 'crop_aguacate',
        symptoms: 'Manchas oscuras irregulares en hojas y frutos. Lesiones hundidas de color negro. Caída prematura de frutos.',
        treatment: 'Aplicación de fungicidas a base de cobre. Poda de ramas infectadas. Tratamiento con mancozeb o clorotalonil.',
        prevention: 'Buena ventilación del cultivo. Poda sanitaria. Evitar riego por aspersión sobre el follaje.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
      PestModel(
        id: 'pest_trips',
        name: 'Trips',
        scientificName: 'Frankliniella occidentalis',
        description: 'Insecto diminuto que se alimenta de flores y hojas jóvenes, causando deformación y decoloración.',
        imageUrl: 'https://images.unsplash.com/photo-1471879832106-c7ab3e2d5b9f?q=80&w=600&auto=format&fit=crop',
        associatedCropId: 'crop_aguacate',
        symptoms: 'Hojas con aspecto plateado o bronceado. Deformación de brotes jóvenes. Cicatrices en frutos.',
        treatment: 'Insecticidas sistémicos como spinosad o imidacloprid. Trampas cromáticas azules.',
        prevention: 'Eliminar malezas hospederas. Monitoreo con trampas adhesivas. Control biológico con Orius spp.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
      PestModel(
        id: 'pest_phytophthora',
        name: 'Pudrición de raíz',
        scientificName: 'Phytophthora cinnamomi',
        description: 'Oomiceto que ataca las raíces causando pudrición y muerte progresiva del árbol.',
        imageUrl: 'https://images.unsplash.com/photo-1504567961542-e24d9439a724?q=80&w=600&auto=format&fit=crop',
        associatedCropId: 'crop_aguacate',
        symptoms: 'Marchitez progresiva. Hojas pequeñas y amarillentas. Muerte de ramas desde las puntas. Raíces negras y blandas.',
        treatment: 'Fosetil aluminio o metalaxil. Mejora del drenaje. Inyección al tronco con fosfonatos.',
        prevention: 'Evitar encharcamiento. Usar portainjertos tolerantes. No trasplantar en suelos contaminados.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
      PestModel(
        id: 'pest_tizon',
        name: 'Tizón tardío',
        scientificName: 'Phytophthora infestans',
        description: 'Enfermedad devastadora que afecta hojas, tallos y frutos del tomate con rapidez en condiciones húmedas.',
        imageUrl: 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?q=80&w=600&auto=format&fit=crop',
        associatedCropId: 'crop_tomate',
        symptoms: 'Manchas acuosas oscuras en hojas. Micelio blanco en el envés. Frutos con pudrición firme parda.',
        treatment: 'Fungicidas preventivos (mancozeb) y curativos (metalaxil). Eliminar plantas severamente afectadas.',
        prevention: 'Variedades resistentes. Rotación de cultivos. Evitar humedad excesiva en el follaje.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
      PestModel(
        id: 'pest_broca',
        name: 'Broca del café',
        scientificName: 'Hypothenemus hampei',
        description: 'El insecto plaga más dañino del café a nivel mundial. Perfora el fruto y se alimenta de la semilla.',
        imageUrl: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?q=80&w=600&auto=format&fit=crop',
        associatedCropId: 'crop_cafe',
        symptoms: 'Orificios en los frutos del café. Granos dañados internamente. Caída prematura de cerezas.',
        treatment: 'Control biológico con Beauveria bassiana. Trampas con atrayentes. Cosecha oportuna.',
        prevention: 'Re-re (recolección de frutos maduros y sobremaduros). Trampas con alcohol etílico y metílico.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
      PestModel(
        id: 'pest_gusano_cogollero',
        name: 'Gusano cogollero',
        scientificName: 'Spodoptera frugiperda',
        description: 'Larva que ataca el cogollo del maíz, causando daños severos en plantas jóvenes.',
        imageUrl: 'https://images.unsplash.com/photo-1560493676-04071c5f467b?q=80&w=600&auto=format&fit=crop',
        associatedCropId: 'crop_maiz',
        symptoms: 'Hojas con perforaciones irregulares. Presencia de excremento en el cogollo. Destrucción del punto de crecimiento.',
        treatment: 'Insecticidas como clorpirifos o spinosad. Control biológico con Trichogramma spp.',
        prevention: 'Siembra temprana. Eliminación de rastrojos. Monitoreo con trampas de feromonas.',
        createdAt: DateTime.now(),
        createdBy: expertUid,
      ),
    ];

    for (final pest in pests) {
      await _db.collection('pests').doc(pest.id).set(pest.toJson()..remove('id'));
    }
    debugPrint('🌱 Seeded ${pests.length} pests');
  }
}
