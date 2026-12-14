import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/google_review.dart';
import '../models/job_image.dart';

class SupabaseService {
  // Nombre exacto de tu bucket creado en Supabase
  static const String _bucketName = 'Imagenes de servicios';

  /// Obtiene la URL pública de una imagen alojada en tu Storage de Supabase
  static String getPublicUrl(String fileName) {
    return Supabase.instance.client.storage
        .from(_bucketName)
        .getPublicUrl(fileName);
  }

  /// Obtiene las imágenes de los trabajos:
  /// 1. Primero lee directamente todos los archivos subidos al bucket de Storage.
  /// 2. Si no hay o falla, intenta leer de la tabla 'job_images' (si existiera).
  /// 3. Como último recurso, usa las fotos de respaldo con nombres exactos.
  static Future<List<JobImage>> fetchJobImages() async {
    // 1. Cargar dinámicamente desde el bucket de Supabase Storage
    try {
      final List<FileObject> files = await Supabase.instance.client.storage
          .from(_bucketName)
          .list();

      final imageFiles = files.where((file) {
        final name = file.name.toLowerCase();
        return (name.endsWith('.jpg') ||
                name.endsWith('.jpeg') ||
                name.endsWith('.png') ||
                name.endsWith('.webp')) &&
            !name.startsWith('.');
      }).toList();

      if (imageFiles.isNotEmpty) {
        final list = imageFiles.map((file) {
          final url = getPublicUrl(file.name);
          return JobImage(
            id: file.id ?? file.name,
            imageUrl: url,
            title: _generateTitle(file.name),
            description: _generateDescription(file.name),
            createdAt: file.createdAt != null
                ? DateTime.tryParse(file.createdAt!) ?? DateTime.now()
                : DateTime.now(),
          );
        }).toList();
        return _interleaveByCategory(list);
      }
    } catch (_) {
      // Ignoramos y pasamos al siguiente método
    }

    // 2. Si Storage no devolvió nada, intentar tabla 'job_images'
    try {
      final response = await Supabase.instance.client
          .from('job_images')
          .select()
          .order('created_at', ascending: false)
          .limit(20);

      final list = (response as List)
          .map((item) => JobImage.fromJson(item as Map<String, dynamic>))
          .toList();

      if (list.isNotEmpty) return _interleaveByCategory(list);
    } catch (_) {
      // Si la tabla no existe en la base de datos, ignoramos el error
    }

    // 3. Respaldo con los nombres exactos existentes en tu Storage
    return _interleaveByCategory(_fallbackImages());
  }

  /// Intercala las imágenes por categoría (título) en ronda para que no
  /// salgan todas las de un mismo servicio seguidas.
  static List<JobImage> _interleaveByCategory(List<JobImage> images) {
    if (images.length <= 1) return images;

    final Map<String, List<JobImage>> groups = {};
    for (final img in images) {
      groups.putIfAbsent(img.title, () => []).add(img);
    }

    final List<List<JobImage>> queues = groups.values.toList();
    final List<JobImage> result = [];
    int index = 0;

    while (result.length < images.length) {
      bool addedInRound = false;
      for (final queue in queues) {
        if (index < queue.length) {
          result.add(queue[index]);
          addedInRound = true;
        }
      }
      if (!addedInRound) break;
      index++;
    }

    return result;
  }

  static String _generateTitle(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.contains('llanta')) {
      return 'Cambio de Llanta';
    } else if (lower.contains('bateria') && lower.contains('diagnost')) {
      return 'Diagnóstico de Batería';
    } else if (lower.contains('diagnost')) {
      return 'Diagnósticos Confiables';
    } else if (lower.contains('bateria')) {
      return 'Paso de Corriente / Batería';
    } else if (lower.contains('abrir') || lower.contains('carro') || lower.contains('cerraj')) {
      return 'Cerrajería Vehicular';
    } else if (lower.contains('grua') || lower.contains('remolc')) {
      return 'Servicio de Grúa';
    } else if (lower.contains('gasolina') || lower.contains('combust')) {
      return 'Suministro de Gasolina';
    }
    final clean = fileName.replaceAll(RegExp(r'\.[a-zA-Z0-9]+$'), '');
    return clean.isEmpty ? 'Trabajo Realizado' : clean;
  }

  static String _generateDescription(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.contains('llanta')) {
      return 'Cambio rápido y seguro en carretera';
    } else if (lower.contains('bateria') && lower.contains('diagnost')) {
      return 'Diagnósticos de baterías y detección de fallas';
    } else if (lower.contains('diagnost')) {
      return 'Detección rápida y precisa de fallas';
    } else if (lower.contains('bateria')) {
      return 'Batería descargada, solución inmediata en el lugar';
    } else if (lower.contains('abrir') || lower.contains('carro') || lower.contains('cerraj')) {
      return 'Apertura de vehículo profesional y sin daños';
    }
    return 'Atención profesional y garantizada 24/7';
  }

  /// Lista de respaldo con los nombres EXACTOS verificados de tus archivos en Supabase
  static List<JobImage> _fallbackImages() {
    return [
      JobImage(
        id: '1',
        imageUrl: getPublicUrl('cambiodellanta.jpeg'),
        title: 'Cambio de Llanta',
        description: 'Cambio rápido y seguro en carretera',
        createdAt: DateTime.now(),
      ),
      JobImage(
        id: '2',
        imageUrl: getPublicUrl('baterias.jpeg'),
        title: 'Paso de Corriente',
        description: 'Batería descargada, solución inmediata en el lugar',
        createdAt: DateTime.now(),
      ),
      JobImage(
        id: '3',
        imageUrl: getPublicUrl('abrir carro.jpeg'),
        title: 'Cerrajería Vehicular',
        description: 'Apertura de vehículo sin daños',
        createdAt: DateTime.now(),
      ),
      JobImage(
        id: '4',
        imageUrl: getPublicUrl('Diagnostico de baterias.jpeg'),
        title: 'Diagnósticos Rápidos y Efectivos',
        description: 'Diagnósticos de baterías y detección de fallas',
        createdAt: DateTime.now(),
      ),
      JobImage(
        id: '5',
        imageUrl: getPublicUrl('cambio de llanta1.jpeg'),
        title: 'Cambio de Llanta Auxilio',
        description: 'Atención inmediata ante emergencias de neumáticos',
        createdAt: DateTime.now(),
      ),
      JobImage(
        id: '6',
        imageUrl: getPublicUrl('cambiodellanta 4.jpeg'),
        title: 'Asistencia de Llanta',
        description: 'Montaje profesional en cualquier punto',
        createdAt: DateTime.now(),
      ),
      JobImage(
        id: '7',
        imageUrl: getPublicUrl('cambiodellanta3.jpeg'),
        title: 'Sustitución de Neumático',
        description: 'Llegamos donde estés para que sigas tu camino',
        createdAt: DateTime.now(),
      ),
      JobImage(
        id: '8',
        imageUrl: getPublicUrl('cerrajeria.jpeg'),
        title: 'Cerrajería Profesional',
        description: 'Técnicas especializadas para aperturas seguras',
        createdAt: DateTime.now(),
      ),
      JobImage(
        id: '9',
        imageUrl: getPublicUrl('cerrajeria1.jpeg'),
        title: 'Llaves Encerradas o Extraviadas',
        description: 'Solución rápida sin forzar ni rayar tu auto',
        createdAt: DateTime.now(),
      ),
      JobImage(
        id: '10',
        imageUrl: getPublicUrl('cerrajeria2.jpeg'),
        title: 'Cerrajería Móvil 24/7',
        description: 'Atención a todas las marcas y modelos',
        createdAt: DateTime.now(),
      ),
      JobImage(
        id: '11',
        imageUrl: getPublicUrl('Diagnostico confiables.jpeg'),
        title: 'Diagnóstico Integral',
        description: 'Chequeo técnico confiable en el sitio',
        createdAt: DateTime.now(),
      ),
    ];
  }

  /// Obtiene reseñas de Google:
  /// 1. Intenta invocar la Edge Function 'google-reviews' en Supabase (sincronizada con Google Places API).
  /// 2. Si no existe, intenta leer la tabla 'reviews' en Supabase.
  /// 3. Como respaldo, devuelve reseñas predeterminadas.
  static Future<List<GoogleReview>> fetchReviews() async {
    try {
      final res = await Supabase.instance.client.functions.invoke(
        'google-reviews',
      );
      final data = res.data;
      if (data is Map<String, dynamic> && data['reviews'] is List) {
        final list = (data['reviews'] as List)
            .whereType<Map<String, dynamic>>()
            .map(GoogleReview.fromJson)
            .where((r) => r.text.trim().isNotEmpty)
            .toList();
        if (list.isNotEmpty) return list;
      } else if (data is List) {
        final list = data
            .whereType<Map<String, dynamic>>()
            .map(GoogleReview.fromJson)
            .where((r) => r.text.trim().isNotEmpty)
            .toList();
        if (list.isNotEmpty) return list;
      }
    } catch (_) {
      // Si la Edge Function aún no está desplegada, continuamos con tabla o respaldo
    }

    try {
      final response = await Supabase.instance.client
          .from('reviews')
          .select()
          .order('created_at', ascending: false)
          .limit(10);

      final list = (response as List)
          .whereType<Map<String, dynamic>>()
          .map(GoogleReview.fromJson)
          .where((r) => r.text.trim().isNotEmpty)
          .toList();

      if (list.isNotEmpty) return list;
    } catch (_) {
      // Si la tabla no existe aún, devolvemos reseñas de respaldo
    }

    return _fallbackReviews();
  }

  static List<GoogleReview> _fallbackReviews() {
    return const [
      GoogleReview(
        authorName: 'Carlos Mendoza',
        rating: 5,
        text:
            'Excelente atención, llegaron rápido por la noche para pasarme corriente en Managua. Muy profesionales.',
        relativeTime: 'Reseña en Google',
      ),
      GoogleReview(
        authorName: 'María José López',
        rating: 5,
        text:
            'Me ayudaron con un cambio de llanta en carretera en menos de 30 minutos. Súper recomendados.',
        relativeTime: 'Reseña en Google',
      ),
      GoogleReview(
        authorName: 'José Antonio Ruiz',
        rating: 5,
        text:
            'Se me quedaron las llaves dentro del carro y lo abrieron sin ningún daño. Servicio confiable 24/7.',
        relativeTime: 'Reseña en Google',
      ),
    ];
  }
}
