import 'service.dart';

class ServiceSection {
  final String id;
  final String name;
  final String icon;
  final List<Service> services;

  ServiceSection({
    required this.id,
    required this.name,
    required this.icon,
    required this.services,
  });
}

class ServiceCategory {
  final String id;
  final String name;
  final String description;
  final String icon;
  final List<ServiceSection> sections;

  ServiceCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.sections,
  });

  List<Service> get allServices {
    return sections.expand((section) => section.services).toList();
  }
}

class AllServices {
  static final List<ServiceCategory> categories = [
    // 1-الرجال
    ServiceCategory(
      id: 'men',
      name: 'للرجال',
      description: 'تصفيفات وعناية خاصة بالرجال',
      icon: 'men',
      sections: [
        ServiceSection(
          id: 'men_hair',
          name: '✂️ حلاقة الشعر',
          icon: 'cut',
          services: [
            Service(
              id: 'men_haircut_basic',
              name: 'حلاقة عادية',
              price: 20.0,
              durationMinutes: 20,
              imageUrl: 'images/services/men_haircut_basic.png',
              sectionId: 'men_hair',
            ),
            Service(
              id: 'men_haircut_machine',
              name: 'حلاقة بالمكينة',
              price: 25.0,
              durationMinutes: 25,
              sectionId: 'men_hair',
            ),
            Service(
              id: 'men_haircut_scissors',
              name: 'حلاقة بالمقص',
              price: 30.0,
              durationMinutes: 30,
              sectionId: 'men_hair',
            ),
            Service(
              id: 'men_fade',
              name: 'تدريج',
              price: 35.0,
              durationMinutes: 35,
              imageUrl: 'images/services/men_fade.png',
              sectionId: 'men_hair',
            ),
            Service(
              id: 'men_american_fade',
              name: 'تدريج أمريكي',
              price: 40.0,
              durationMinutes: 40,
              sectionId: 'men_hair',
            ),

            Service(
              id: 'men_side_burns',
              name: 'تحديد الجوانب',
              price: 15.0,
              durationMinutes: 15,
              sectionId: 'men_hair',
            ),
            Service(
              id: 'men_styling',
              name: 'تصفيف الشعر',
              price: 25.0,
              durationMinutes: 30,
              sectionId: 'men_hair',
            ),
            Service(
              id: 'men_wash',
              name: 'غسيل الشعر',
              price: 15.0,
              durationMinutes: 15,
              sectionId: 'men_hair',
            ),
            Service(
              id: 'men_occasion_style',
              name: 'تسريحة مناسبة',
              price: 45.0,
              durationMinutes: 45,
              sectionId: 'men_hair',
            ),
          ],
        ),
        ServiceSection(
          id: 'men_beard',
          name: '🧔‍♂️ اللحية',
          icon: 'beard',
          services: [
            Service(
              id: 'men_beard_trim',
              name: 'تحديد لحية',
              price: 25.0,
              durationMinutes: 20,
              imageUrl:
                  'https://images.unsplash.com/photo-1621600411688-4be93cd68504?w=400',
              sectionId: 'men_beard',
            ),
            Service(
              id: 'men_beard_shave',
              name: 'حلاقة لحية',
              price: 30.0,
              durationMinutes: 25,
              sectionId: 'men_beard',
            ),
            Service(
              id: 'men_beard_dye',
              name: 'صباغة اللحية',
              price: 35.0,
              durationMinutes: 30,
              sectionId: 'men_beard',
            ),
          ],
        ),
        ServiceSection(
          id: 'men_skin',
          name: '💆‍♂️ البشرة',
          icon: 'skin',
          services: [
            Service(
              id: 'men_face_cleaning',
              name: 'تنظيف الوجه',
              price: 30.0,
              durationMinutes: 30,
              imageUrl:
                  'https://images.unsplash.com/photo-1512290923902-8a9f81dc2069?w=400',
              sectionId: 'men_skin',
            ),
            Service(
              id: 'men_deep_cleaning',
              name: 'تنظيف عميق',
              price: 45.0,
              durationMinutes: 45,
              sectionId: 'men_skin',
            ),
            Service(
              id: 'men_face_mask',
              name: 'ماسك الوجه',
              price: 25.0,
              durationMinutes: 20,
              sectionId: 'men_skin',
            ),
            Service(
              id: 'men_face_steam',
              name: 'بخار الوجه',
              price: 20.0,
              durationMinutes: 15,
              sectionId: 'men_skin',
            ),
            Service(
              id: 'men_face_peeling',
              name: 'تقشير الوجه',
              price: 35.0,
              durationMinutes: 25,
              sectionId: 'men_skin',
            ),
            Service(
              id: 'men_blackhead_removal',
              name: 'إزالة الرؤوس السوداء',
              price: 30.0,
              durationMinutes: 20,
              sectionId: 'men_skin',
            ),
          ],
        ),
        ServiceSection(
          id: 'men_extra',
          name: '🧴 خدمات إضافية',
          icon: 'extra',
          services: [
            Service(
              id: 'men_hair_dye',
              name: 'صباغة الشعر',
              price: 40.0,
              durationMinutes: 60,
              sectionId: 'men_extra',
            ),
            Service(
              id: 'men_gray_dye',
              name: 'صباغة الشيب',
              price: 45.0,
              durationMinutes: 60,
              sectionId: 'men_extra',
            ),
            Service(
              id: 'men_protein',
              name: 'بروتين الشعر',
              price: 80.0,
              durationMinutes: 90,
              sectionId: 'men_extra',
            ),
            Service(
              id: 'men_keratin',
              name: 'كيراتين',
              price: 120.0,
              durationMinutes: 120,
              sectionId: 'men_extra',
            ),
            Service(
              id: 'men_oil_bath',
              name: 'حمام زيت',
              price: 35.0,
              durationMinutes: 30,
              sectionId: 'men_extra',
            ),
            Service(
              id: 'men_cream_bath',
              name: 'حمام كريم',
              price: 40.0,
              durationMinutes: 30,
              sectionId: 'men_extra',
            ),
            Service(
              id: 'men_straightening',
              name: 'فرد الشعر',
              price: 60.0,
              durationMinutes: 90,
              sectionId: 'men_extra',
            ),
          ],
        ),
      ],
    ),

    // 2-النساء
    ServiceCategory(
      id: 'women',
      name: 'النساء',
      description: 'تصفيفات وعناية خاصة بالنساء',
      icon: 'women',
      sections: [
        ServiceSection(
          id: 'women_hair',
          name: '💇‍♀️ الشعر',
          icon: 'hair',
          services: [
            Service(
              id: 'women_haircut_basic',
              name: 'قص شعر نسائي',
              price: 35.0,
              durationMinutes: 45,
              imageUrl: 'images/services/women_haircut_basic.png',
              sectionId: 'women_hair',
            ),
            Service(
              id: 'women_haircut_ends',
              name: 'قص أطراف',
              price: 25.0,
              durationMinutes: 30,
              sectionId: 'women_hair',
            ),
            Service(
              id: 'women_daily_style',
              name: 'تسريحة يومية',
              price: 40.0,
              durationMinutes: 45,
              sectionId: 'women_hair',
            ),
            Service(
              id: 'women_bridal_style',
              name: 'تسريحة عروس',
              price: 150.0,
              durationMinutes: 180,
              sectionId: 'women_hair',
            ),
            Service(
              id: 'women_evening_style',
              name: 'تسريحة سهرة',
              price: 80.0,
              durationMinutes: 90,
              sectionId: 'women_hair',
            ),
            Service(
              id: 'women_wavy_style',
              name: 'ستايل ويڤي',
              price: 50.0,
              durationMinutes: 60,
              sectionId: 'women_hair',
            ),
            Service(
              id: 'women_curly_style',
              name: 'ستايل كيرلي',
              price: 55.0,
              durationMinutes: 60,
              sectionId: 'women_hair',
            ),
            Service(
              id: 'women_brushing',
              name: 'براشينغ',
              price: 30.0,
              durationMinutes: 30,
              sectionId: 'women_hair',
            ),
            Service(
              id: 'women_flat_iron',
              name: 'ويفي بالمكواة',
              price: 45.0,
              durationMinutes: 45,
              sectionId: 'women_hair',
            ),
          ],
        ),
        ServiceSection(
          id: 'women_color_treat',
          name: '🎨 صباغة وعلاج الشعر',
          icon: 'color',
          services: [
            Service(
              id: 'women_full_dye',
              name: 'صباغة شعر كاملة',
              price: 60.0,
              durationMinutes: 90,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_root_dye',
              name: 'صباغة الجذور',
              price: 45.0,
              durationMinutes: 60,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_highlight',
              name: 'هايلايت',
              price: 80.0,
              durationMinutes: 120,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_lowlight',
              name: 'لو لايت',
              price: 75.0,
              durationMinutes: 120,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_balayage',
              name: 'بالياج',
              price: 120.0,
              durationMinutes: 180,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_ombre',
              name: 'أومبري',
              price: 100.0,
              durationMinutes: 150,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_mash',
              name: 'ميش',
              price: 90.0,
              durationMinutes: 120,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_keratin_treatment',
              name: 'كيراتين',
              price: 200.0,
              durationMinutes: 180,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_protein_treatment',
              name: 'بروتين',
              price: 150.0,
              durationMinutes: 120,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_botox',
              name: 'بوتوكس الشعر',
              price: 120.0,
              durationMinutes: 90,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_oil_bath_women',
              name: 'حمام زيت',
              price: 50.0,
              durationMinutes: 45,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_cream_bath_women',
              name: 'حمام كريم',
              price: 55.0,
              durationMinutes: 45,
              sectionId: 'women_color_treat',
            ),
            Service(
              id: 'women_split_end_repair',
              name: 'علاج التقصف',
              price: 40.0,
              durationMinutes: 60,
              sectionId: 'women_color_treat',
            ),
          ],
        ),
        ServiceSection(
          id: 'women_nails',
          name: '💅 الأظافر',
          icon: 'nails',
          services: [
            Service(
              id: 'women_manicure',
              name: 'مانكير',
              price: 30.0,
              durationMinutes: 30,
              imageUrl:
                  'https://images.unsplash.com/photo-1610992015732-2449b0c26670?w=400',
              sectionId: 'women_nails',
            ),
            Service(
              id: 'women_pedicure',
              name: 'باديكير',
              price: 35.0,
              durationMinutes: 35,
              sectionId: 'women_nails',
            ),
            Service(
              id: 'women_manicure_pedicure',
              name: 'مانكير + باديكير',
              price: 60.0,
              durationMinutes: 60,
              sectionId: 'women_nails',
            ),
            Service(
              id: 'women_nail_extension',
              name: 'تركيب أظافر',
              price: 80.0,
              durationMinutes: 60,
              sectionId: 'women_nails',
            ),
            Service(
              id: 'women_gel_nails',
              name: 'جيل',
              price: 45.0,
              durationMinutes: 45,
              sectionId: 'women_nails',
            ),
            Service(
              id: 'women_acrylic_nails',
              name: 'أكريليك',
              price: 50.0,
              durationMinutes: 45,
              sectionId: 'women_nails',
            ),
            Service(
              id: 'women_nail_art',
              name: 'نيل آرت',
              price: 25.0,
              durationMinutes: 30,
              sectionId: 'women_nails',
            ),
            Service(
              id: 'women_gel_removal',
              name: 'إزالة الجيل',
              price: 20.0,
              durationMinutes: 15,
              sectionId: 'women_nails',
            ),
          ],
        ),
        ServiceSection(
          id: 'women_makeup',
          name: '💄 المكياج',
          icon: 'makeup',
          services: [
            Service(
              id: 'women_light_makeup',
              name: 'مكياج خفيف',
              price: 50.0,
              durationMinutes: 45,
              sectionId: 'women_makeup',
            ),
            Service(
              id: 'women_evening_makeup',
              name: 'مكياج سهرة',
              price: 80.0,
              durationMinutes: 60,
              sectionId: 'women_makeup',
            ),
            Service(
              id: 'women_bridal_makeup',
              name: 'مكياج عروس',
              price: 200.0,
              durationMinutes: 120,
              sectionId: 'women_makeup',
            ),
            Service(
              id: 'women_traditional_makeup',
              name: 'مكياج تقليدي',
              price: 60.0,
              durationMinutes: 60,
              sectionId: 'women_makeup',
            ),
            Service(
              id: 'women_makeup_fixing',
              name: 'تثبيت المكياج',
              price: 25.0,
              durationMinutes: 15,
              sectionId: 'women_makeup',
            ),
          ],
        ),
        ServiceSection(
          id: 'women_skin',
          name: '🧖‍♀️ البشرة',
          icon: 'skin',
          services: [
            Service(
              id: 'women_skin_cleaning',
              name: 'تنظيف بشرة',
              price: 40.0,
              durationMinutes: 45,
              sectionId: 'women_skin',
            ),
            Service(
              id: 'women_deep_skin_cleaning',
              name: 'تنظيف عميق',
              price: 60.0,
              durationMinutes: 60,
              sectionId: 'women_skin',
            ),
            Service(
              id: 'women_skin_mask',
              name: 'ماسك',
              price: 35.0,
              durationMinutes: 30,
              sectionId: 'women_skin',
            ),
            Service(
              id: 'women_skin_peeling_women',
              name: 'تقشير',
              price: 45.0,
              durationMinutes: 30,
              sectionId: 'women_skin',
            ),
            Service(
              id: 'women_skin_steam_women',
              name: 'بخار',
              price: 30.0,
              durationMinutes: 20,
              sectionId: 'women_skin',
            ),
            Service(
              id: 'women_blackhead_removal_women',
              name: 'إزالة الرؤوس السوداء',
              price: 40.0,
              durationMinutes: 25,
              sectionId: 'women_skin',
            ),
            Service(
              id: 'women_acne_treatment',
              name: 'علاج حب الشباب',
              price: 50.0,
              durationMinutes: 45,
              sectionId: 'women_skin',
            ),
          ],
        ),
        ServiceSection(
          id: 'women_hair_removal',
          name: '🧴 إزالة الشعر',
          icon: 'removal',
          services: [
            Service(
              id: 'women_face_hair_removal',
              name: 'إزالة شعر الوجه',
              price: 25.0,
              durationMinutes: 20,
              sectionId: 'women_hair_removal',
            ),
            Service(
              id: 'women_eyebrow_hair_removal',
              name: 'إزالة شعر الحواجب',
              price: 20.0,
              durationMinutes: 15,
              sectionId: 'women_hair_removal',
            ),
            Service(
              id: 'women_body_hair_removal',
              name: 'إزالة شعر الجسم',
              price: 60.0,
              durationMinutes: 45,
              sectionId: 'women_hair_removal',
            ),
            Service(
              id: 'women_waxing',
              name: 'بالشمع',
              price: 45.0,
              durationMinutes: 30,
              sectionId: 'women_hair_removal',
            ),
            Service(
              id: 'women_sugar_waxing',
              name: 'بالسكر',
              price: 40.0,
              durationMinutes: 30,
              sectionId: 'women_hair_removal',
            ),
            Service(
              id: 'women_threading',
              name: 'بالخيط',
              price: 30.0,
              durationMinutes: 25,
              sectionId: 'women_hair_removal',
            ),
            Service(
              id: 'women_laser_hair_removal',
              name: 'بالليزر',
              price: 150.0,
              durationMinutes: 30,
              sectionId: 'women_hair_removal',
            ),
          ],
        ),
      ],
    ),

    // 3-الأطفال
    ServiceCategory(
      id: 'children',
      name: 'الأطفال',
      description: 'تصفيفات خاصة بالأطفال',
      icon: 'children',
      sections: [
        ServiceSection(
          id: 'children_all',
          name: '🧒 الأطفال',
          icon: 'child',
          services: [
            Service(
              id: 'children_basic_cut',
              name: 'قص شعر أطفال',
              price: 15.0,
              durationMinutes: 20,
              sectionId: 'children_all',
            ),
            Service(
              id: 'children_haircut',
              name: 'قص شعر أطفال',
              price: 18.0,
              durationMinutes: 25,
              sectionId: 'children_all',
            ),
            Service(
              id: 'children_light_shaping',
              name: 'تحديد خفيف',
              price: 12.0,
              durationMinutes: 15,
              sectionId: 'children_all',
            ),
            Service(
              id: 'children_school_style',
              name: 'تسريحة مدرسية',
              price: 20.0,
              durationMinutes: 20,
              sectionId: 'children_all',
            ),
          ],
        ),
      ],
    ),

    // 4-خدمات مشتركة (رجال ونساء)
    ServiceCategory(
      id: 'unisex',
      name: 'خدمات',
      description: 'خدمات للرجال والنساء',
      icon: 'unisex',
      sections: [
        ServiceSection(
          id: 'unisex_all',
          name: '⭐ خدمات',
          icon: 'star',
          services: [
            Service(
              id: 'unisex_hair_wash',
              name: 'غسيل شعر',
              price: 20.0,
              durationMinutes: 20,
              sectionId: 'unisex_all',
            ),
            Service(
              id: 'unisex_styling',
              name: 'تصفيف',
              price: 30.0,
              durationMinutes: 30,
              sectionId: 'unisex_all',
            ),
            Service(
              id: 'unisex_hair_loss_treatment',
              name: 'علاج تساقط الشعر',
              price: 60.0,
              durationMinutes: 45,
              sectionId: 'unisex_all',
            ),
            Service(
              id: 'unisex_head_massage',
              name: 'تدليك الرأس',
              price: 25.0,
              durationMinutes: 20,
              sectionId: 'unisex_all',
            ),
            Service(
              id: 'unisex_head_spa',
              name: 'سبا الرأس',
              price: 40.0,
              durationMinutes: 30,
              sectionId: 'unisex_all',
            ),
            Service(
              id: 'unisex_steam',
              name: 'بخار',
              price: 20.0,
              durationMinutes: 15,
              sectionId: 'unisex_all',
            ),
          ],
        ),
      ],
    ),

    // 5-باكيجات وعروض
    ServiceCategory(
      id: 'packages',
      name: 'باكيجات وعروض',
      description: 'عروض خاصة وباكيجات متكاملة',
      icon: 'packages',
      sections: [
        ServiceSection(
          id: 'packages_all',
          name: '🎁 باكيجات وعروض',
          icon: 'gift',
          services: [
            Service(
              id: 'package_hair_beard',
              name: 'باكيج شعر + ذقن',
              price: 50.0,
              durationMinutes: 50,
              sectionId: 'packages_all',
            ),
            Service(
              id: 'package_bridal',
              name: 'باكيج عروس',
              price: 300.0,
              durationMinutes: 240,
              sectionId: 'packages_all',
            ),
            Service(
              id: 'package_full_care',
              name: 'باكيج عناية كاملة',
              price: 120.0,
              durationMinutes: 120,
              sectionId: 'packages_all',
            ),
            Service(
              id: 'package_vip',
              name: 'باكيج VIP',
              price: 200.0,
              durationMinutes: 180,
              sectionId: 'packages_all',
            ),
            Service(
              id: 'package_seasonal',
              name: 'عروض موسمية',
              price: 0.0,
              durationMinutes: 0,
              sectionId: 'packages_all',
            ),
          ],
        ),
      ],
    ),
  ];

  static ServiceCategory? getCategoryById(String categoryId) {
    try {
      return categories.firstWhere((category) => category.id == categoryId);
    } catch (e) {
      return categories.isNotEmpty ? categories[0] : null;
    }
  }

  static Service? getServiceById(String serviceId) {
    for (final category in categories) {
      for (final section in category.sections) {
        try {
          return section.services.firstWhere(
            (service) => service.id == serviceId,
          );
        } catch (e) {
          continue;
        }
      }
    }
    return null;
  }

  static List<Service> getServicesByCategory(String categoryId) {
    final category = getCategoryById(categoryId);
    return category?.allServices ?? [];
  }

  static List<ServiceSection> getSectionsByCategory(String categoryId) {
    final category = getCategoryById(categoryId);
    return category?.sections ?? [];
  }
}
