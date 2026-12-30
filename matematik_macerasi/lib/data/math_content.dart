import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Resmî T.C. MEB Türkiye Yüzyılı Maarif Modeli (İlkokul Matematik Dersi
/// Öğretim Programı) öğrenme çıktısı / kazanım modeli.
class MebOutcome {
  const MebOutcome({
    required this.code,
    required this.grade,
    required this.themeId,
    required this.title,
    required this.kidSummary,
  });

  /// Resmî MEB kodu: örn. 'MAT.1.1.1', 'MAT.2.2.4'
  final String code;

  /// 1 veya 2
  final int grade;
  final String themeId;

  /// Resmî MEB öğrenme çıktısı ifadesi (Veli paneli ve kazanım detayı için)
  final String title;

  /// Çocuk ekranlarında az yazılı gösterim için kısa özet
  final String kidSummary;
}

/// Resmî MEB Teması (1. sınıfta 7 tema, 2. sınıfta 6 tema ayrı tanımlıdır).
class MathThemeItem {
  const MathThemeItem({
    required this.id,
    required this.grade,
    required this.order,
    required this.officialName,
    required this.mapTitle,
    required this.shortTopic,
    required this.color,
    required this.icon,
  });

  final String id;
  final int grade;
  final int order;

  /// MEB öğretim programındaki birebir resmî tema adı
  final String officialName;

  /// Harita madalyonu üzerinde taşmadan görünen kısa başlık
  final String mapTitle;

  /// İçerik çerçevesi kısa özeti (az yazı kuralına uygun)
  final String shortTopic;
  final Color color;
  final IconData icon;
}

// ============================================================================
// 1. SINIF VE 2. SINIF RESMÎ MEB TEMALARI (Türkiye Yüzyılı Maarif Modeli)
// ============================================================================

const mebThemes = <MathThemeItem>[
  // ----------------------------- 1. SINIF (7 TEMA) --------------------------
  MathThemeItem(
    id: 'g1_t1',
    grade: 1,
    order: 1,
    officialName: '1. Tema: Sayılar ve Nicelikler (1)',
    mapTitle: 'Sayılar ve\nNicelikler 1',
    shortTopic: "20'ye kadar sayılar, ritmik sayma, örüntü",
    color: AppColors.blue,
    icon: Icons.looks_one_rounded,
  ),
  MathThemeItem(
    id: 'g1_t2',
    grade: 1,
    order: 2,
    officialName: '2. Tema: Sayılar ve Nicelikler (2)',
    mapTitle: 'Sayılar ve\nNicelikler 2',
    shortTopic: 'Uzunluk ve kütle ölçme (tahmin)',
    color: AppColors.orange,
    icon: Icons.straighten_rounded,
  ),
  MathThemeItem(
    id: 'g1_t3',
    grade: 1,
    order: 3,
    officialName: '3. Tema: Sayılar ve Nicelikler (3)',
    mapTitle: 'Sayılar ve\nNicelikler 3',
    shortTopic: 'Paralarımız (1 TL – 200 TL)',
    color: AppColors.star,
    icon: Icons.paid_rounded,
  ),
  MathThemeItem(
    id: 'g1_t4',
    grade: 1,
    order: 4,
    officialName: '4. Tema: İşlemlerden Cebirsel Düşünmeye',
    mapTitle: 'İşlemlerden\nCebire',
    shortTopic: "20'ye kadar toplama, çıkarma ve eşitlik",
    color: AppColors.green,
    icon: Icons.calculate_rounded,
  ),
  MathThemeItem(
    id: 'g1_t5',
    grade: 1,
    order: 5,
    officialName: '5. Tema: Nesnelerin Geometrisi (1)',
    mapTitle: 'Nesnelerin\nGeometrisi 1',
    shortTopic: 'Uzamsal ilişkiler, yön ve eş nesneler',
    color: AppColors.purple,
    icon: Icons.explore_rounded,
  ),
  MathThemeItem(
    id: 'g1_t6',
    grade: 1,
    order: 6,
    officialName: '6. Tema: Nesnelerin Geometrisi (2)',
    mapTitle: 'Nesnelerin\nGeometrisi 2',
    shortTopic: 'Üçgen, kare, dikdörtgen ve çember',
    color: AppColors.pink,
    icon: Icons.category_rounded,
  ),
  MathThemeItem(
    id: 'g1_t7',
    grade: 1,
    order: 7,
    officialName: '7. Tema: Veriye Dayalı Araştırma',
    mapTitle: 'Veriye Dayalı\nAraştırma',
    shortTopic: 'Çetele, sıklık tablosu ve nesne grafiği',
    color: AppColors.blue,
    icon: Icons.bar_chart_rounded,
  ),

  // ----------------------------- 2. SINIF (6 TEMA) --------------------------
  MathThemeItem(
    id: 'g2_t1',
    grade: 2,
    order: 1,
    officialName: '1. Tema: Sayılar ve Nicelikler (1)',
    mapTitle: 'Sayılar ve\nNicelikler 1',
    shortTopic: "100'e kadar sayılar, basamak, sayı doğrusu",
    color: AppColors.blue,
    icon: Icons.looks_two_rounded,
  ),
  MathThemeItem(
    id: 'g2_t2',
    grade: 2,
    order: 2,
    officialName: '2. Tema: Sayılar ve Nicelikler (2)',
    mapTitle: 'Sayılar ve\nNicelikler 2',
    shortTopic: 'Kesirler, paralar, zaman, standart ölçme',
    color: AppColors.orange,
    icon: Icons.schedule_rounded,
  ),
  MathThemeItem(
    id: 'g2_t3',
    grade: 2,
    order: 3,
    officialName: '3. Tema: İşlemlerden Cebirsel Düşünmeye',
    mapTitle: 'İşlemlerden\nCebire',
    shortTopic: 'Toplama, çıkarma, çarpma, bölme ve eşitlik',
    color: AppColors.green,
    icon: Icons.calculate_rounded,
  ),
  MathThemeItem(
    id: 'g2_t4',
    grade: 2,
    order: 4,
    officialName: '4. Tema: Nesnelerin Geometrisi (1)',
    mapTitle: 'Nesnelerin\nGeometrisi 1',
    shortTopic: 'Geometrik cisimler, şekiller ve sıvı ölçme',
    color: AppColors.purple,
    icon: Icons.view_in_ar_rounded,
  ),
  MathThemeItem(
    id: 'g2_t5',
    grade: 2,
    order: 5,
    officialName: '5. Tema: Nesnelerin Geometrisi (2)',
    mapTitle: 'Nesnelerin\nGeometrisi 2',
    shortTopic: 'Yön-mesafe stratejileri ve simetri',
    color: AppColors.pink,
    icon: Icons.flip_rounded,
  ),
  MathThemeItem(
    id: 'g2_t6',
    grade: 2,
    order: 6,
    officialName: '6. Tema: Veriye Dayalı Araştırma',
    mapTitle: 'Veriye Dayalı\nAraştırma',
    shortTopic: 'İki veri grubu, tablo ve şekil grafiği',
    color: AppColors.blue,
    icon: Icons.leaderboard_rounded,
  ),
];

// ============================================================================
// RESMÎ MEB ÖĞRENME ÇIKTILARI / KAZANIMLAR (MAT.1.* ve MAT.2.* BİREBİR)
// ============================================================================

const mebOutcomes = <MebOutcome>[
  // --- 1. Sınıf 1. Tema: Sayılar ve Nicelikler (1) ---
  MebOutcome(
    code: 'MAT.1.1.1',
    grade: 1,
    themeId: 'g1_t1',
    title:
        "Rakamları ve 20'ye kadar olan sayıları (20 dâhil), niceliklerin büyüklüklerini temsil etmek için kullanabilme",
    kidSummary: "20'ye kadar sayıları okuma ve gösterme",
  ),
  MebOutcome(
    code: 'MAT.1.1.2',
    grade: 1,
    themeId: 'g1_t1',
    title:
        'Ögeleri dağınık veya düzenli bir şekilde bulunan bir nesne grubunu sayarken parçalar arasında ilişkileri çözümleyebilme',
    kidSummary: 'Nesneleri onluk ve birlik gruplarla sayma',
  ),
  MebOutcome(
    code: 'MAT.1.1.3',
    grade: 1,
    themeId: 'g1_t1',
    title: 'Nesnelerin sıra sayısını gösterebilme',
    kidSummary: 'Sıra sayılarını (1., 2., 3. ...) bulma',
  ),
  MebOutcome(
    code: 'MAT.1.1.4',
    grade: 1,
    themeId: 'g1_t1',
    title:
        'İki niceliğin büyüklüğünü "çok", "daha çok", "az", "daha az" veya "eşit" terimleriyle karşılaştırabilme',
    kidSummary: 'Çoklukları az, çok ve eşit olarak karşılaştırma',
  ),
  MebOutcome(
    code: 'MAT.1.1.5',
    grade: 1,
    themeId: 'g1_t1',
    title: "100'e kadar ileriye ve 20'den geriye doğru ritmik sayabilme",
    kidSummary: 'İleriye ve geriye ritmik sayma',
  ),
  MebOutcome(
    code: 'MAT.1.1.6',
    grade: 1,
    themeId: 'g1_t1',
    title: 'Artan veya azalan sayı ve şekil örüntülerini çözümleyebilme',
    kidSummary: 'Sayı ve şekil örüntülerini tamamlama',
  ),
  MebOutcome(
    code: 'MAT.1.1.7',
    grade: 1,
    themeId: 'g1_t1',
    title:
        "Verilen bir çokluktaki ilişkilerden yararlanarak 20'ye kadar (20 dâhil) olan nesnelerin sayısını tahmin edebilme",
    kidSummary: 'Nesne sayısını tahmin etme ve sayma',
  ),

  // --- 1. Sınıf 2. Tema: Sayılar ve Nicelikler (2) ---
  MebOutcome(
    code: 'MAT.1.1.8',
    grade: 1,
    themeId: 'g1_t2',
    title:
        'Standart olmayan uygun ölçme araçları ile nesnelerin uzunluğunu ve tartacağı kütlenin ölçüm sonuçlarını tahmin edebilme',
    kidSummary: 'Karış, adım ve eşit kollu terazi ile ölçme',
  ),

  // --- 1. Sınıf 3. Tema: Sayılar ve Nicelikler (3) ---
  MebOutcome(
    code: 'MAT.1.1.9',
    grade: 1,
    themeId: 'g1_t3',
    title:
        'Paraların (1 TL, 5 TL, 10 TL, 20 TL, 50 TL, 100 TL ve 200 TL) temsil ettiği büyüklükleri tanıyabilme',
    kidSummary: 'Türk lirası paralarımızı tanıma',
  ),

  // --- 1. Sınıf 4. Tema: İşlemlerden Cebirsel Düşünmeye ---
  MebOutcome(
    code: 'MAT.1.2.1',
    grade: 1,
    themeId: 'g1_t4',
    title: 'Günlük yaşamın içerdiği toplama ve çıkarma işlemlerini çözümleyebilme',
    kidSummary: "20'ye kadar eldesiz toplama ve çıkarma",
  ),
  MebOutcome(
    code: 'MAT.1.2.2',
    grade: 1,
    themeId: 'g1_t4',
    title:
        'Toplama ve çıkarma işlemlerinin sonuçlarını tahminde bulunarak ve zihinden işlem yaparak muhakeme edebilme',
    kidSummary: 'Zihinden toplama-çıkarma ve tahmin',
  ),
  MebOutcome(
    code: 'MAT.1.2.3',
    grade: 1,
    themeId: 'g1_t4',
    title:
        'Eşit işaretinin anlamını toplama ve çıkarma işlemi bağlamında yorumlayabilme',
    kidSummary: 'İşlemlerde eşitlik (=) ve denge',
  ),
  MebOutcome(
    code: 'MAT.1.2.4',
    grade: 1,
    themeId: 'g1_t4',
    title: 'Toplama ve çıkarma işlemlerinin ilişkisini yorumlayabilme',
    kidSummary: 'Toplama ve çıkarmanın ters işlem ilişkisi',
  ),

  // --- 1. Sınıf 5. Tema: Nesnelerin Geometrisi (1) ---
  MebOutcome(
    code: 'MAT.1.3.1',
    grade: 1,
    themeId: 'g1_t5',
    title:
        'Hedefe ulaşmak için mesafeleri ve yönleri içeren yönergeleri çözümleyebilme',
    kidSummary: 'Yer, yön ve mesafe yönergeleri',
  ),
  MebOutcome(
    code: 'MAT.1.3.2',
    grade: 1,
    themeId: 'g1_t5',
    title: 'Nesnelerin eşliğini değerlendirebilme',
    kidSummary: 'Birbiriyle eş olan nesneleri bulma',
  ),

  // --- 1. Sınıf 6. Tema: Nesnelerin Geometrisi (2) ---
  MebOutcome(
    code: 'MAT.1.3.3',
    grade: 1,
    themeId: 'g1_t6',
    title: 'Günlük yaşamdaki nesneleri biçimsel özelliklerine göre ayırt edebilme',
    kidSummary: 'Nesnelerin biçimsel özelliklerini ayırt etme',
  ),
  MebOutcome(
    code: 'MAT.1.3.4',
    grade: 1,
    themeId: 'g1_t6',
    title:
        'Günlük yaşamda karşılaşılan geometrik yapılardaki geometrik şekilleri çözümleyebilme',
    kidSummary: 'Yapılardaki geometrik şekilleri keşfetme',
  ),
  MebOutcome(
    code: 'MAT.1.3.5',
    grade: 1,
    themeId: 'g1_t6',
    title: 'Biçimsel özelliklerine göre geometrik şekilleri sınıflandırabilme',
    kidSummary: 'Üçgen, kare, dikdörtgen ve çemberi sınıflandırma',
  ),

  // --- 1. Sınıf 7. Tema: Veriye Dayalı Araştırma ---
  MebOutcome(
    code: 'MAT.1.4.1',
    grade: 1,
    themeId: 'g1_t7',
    title:
        'Kategorik veriye dayalı temel veri grubu ile çalışabilme ve veriye dayalı karar verebilme',
    kidSummary: 'Çetele, sıklık tablosu ve nesne grafiği',
  ),

  // ==========================================================================
  // 2. SINIF ÖĞRENME ÇIKTILARI (MAT.2.*)
  // ==========================================================================

  // --- 2. Sınıf 1. Tema: Sayılar ve Nicelikler (1) ---
  MebOutcome(
    code: 'MAT.2.1.1',
    grade: 2,
    themeId: 'g2_t1',
    title:
        "100'e kadar olan niceliklerin büyüklüklerini temsil etmede sayıların sembolik temsillerinden yararlanabilme",
    kidSummary: "100'e kadar sayıları okuma ve yazma",
  ),
  MebOutcome(
    code: 'MAT.2.1.2',
    grade: 2,
    themeId: 'g2_t1',
    title: 'İki basamaklı sayıları çözümleyebilme',
    kidSummary: 'Onluk, birlik ve basamak değeri',
  ),
  MebOutcome(
    code: 'MAT.2.1.3',
    grade: 2,
    themeId: 'g2_t1',
    title: 'Sayıların sırasını belirleyebilme',
    kidSummary: 'Sayı doğrusu, sıralama ve en yakın onluk',
  ),
  MebOutcome(
    code: 'MAT.2.1.4',
    grade: 2,
    themeId: 'g2_t1',
    title: 'İleriye ve geriye doğru ritmik sayabilme',
    kidSummary: 'İkişer, üçer, dörder, beşer ve onar ritmik sayma',
  ),
  MebOutcome(
    code: 'MAT.2.1.5',
    grade: 2,
    themeId: 'g2_t1',
    title:
        'Sayı ve sayı temsiline dönüşen şekil örüntülerine dayalı çıkarım yapabilme',
    kidSummary: 'Sayı ve şekil örüntüsü kuralları',
  ),
  MebOutcome(
    code: 'MAT.2.1.6',
    grade: 2,
    themeId: 'g2_t1',
    title:
        "Bir çokluktaki ilişkilerden yararlanarak 50'ye kadar olan nesnelerin sayısını tahmin edebilme",
    kidSummary: "50'ye kadar nesne sayısını tahmin etme",
  ),

  // --- 2. Sınıf 2. Tema: Sayılar ve Nicelikler (2) ---
  MebOutcome(
    code: 'MAT.2.1.7',
    grade: 2,
    themeId: 'g2_t2',
    title: 'Bütün, yarım ve çeyrek arasındaki ilişkiyi çözümleyebilme',
    kidSummary: 'Bütün, yarım ve çeyrek kesirler',
  ),
  MebOutcome(
    code: 'MAT.2.1.8',
    grade: 2,
    themeId: 'g2_t2',
    title: 'Paraları değerlerine göre ilişkilendirerek çözümleyebilme',
    kidSummary: 'Kuruş ve Türk lirası ilişkisi',
  ),
  MebOutcome(
    code: 'MAT.2.1.9',
    grade: 2,
    themeId: 'g2_t2',
    title: 'Zaman ölçü birimlerini okuyabilme ve yazabilme',
    kidSummary: 'Tam, yarım ve çeyrek saatleri okuma',
  ),
  MebOutcome(
    code: 'MAT.2.1.10',
    grade: 2,
    themeId: 'g2_t2',
    title:
        'Standart uzunluk ve kütle ölçme araçlarının ve birimlerinin gerekliliğini yansıtabilme',
    kidSummary: 'Metre-santimetre ve kilogram-gram birimleri',
  ),
  MebOutcome(
    code: 'MAT.2.1.11',
    grade: 2,
    themeId: 'g2_t2',
    title:
        'Standart uzunluk ve kütle ölçü birimleri cinsinden uzunlukları ve kütleleri tahmin edebilme',
    kidSummary: 'Standart birimlerle uzunluk ve kütle tahmini',
  ),

  // --- 2. Sınıf 3. Tema: İşlemlerden Cebirsel Düşünmeye ---
  MebOutcome(
    code: 'MAT.2.2.1',
    grade: 2,
    themeId: 'g2_t3',
    title:
        'Toplama ve çıkarma işlemleri gerektiren günlük yaşam problemlerini çözebilme',
    kidSummary: "100'e kadar toplama ve çıkarma problemleri",
  ),
  MebOutcome(
    code: 'MAT.2.2.2',
    grade: 2,
    themeId: 'g2_t3',
    title:
        'Toplama ve çıkarma işlemlerinin sonuçlarını tahminde bulunarak ve zihinden işlem yaparak muhakeme edebilme',
    kidSummary: 'İki basamaklı sayılarla zihinden işlem',
  ),
  MebOutcome(
    code: 'MAT.2.2.3',
    grade: 2,
    themeId: 'g2_t3',
    title: 'Toplama ve çıkarma işlemlerinin ilişkisini yorumlayabilme',
    kidSummary: 'Toplama ve çıkarmanın ters işlem ilişkisi',
  ),
  MebOutcome(
    code: 'MAT.2.2.4',
    grade: 2,
    themeId: 'g2_t3',
    title:
        'Çarpma ve bölme işlemlerini toplama ve çıkarma işlemlerine dayalı olarak çözümleyebilme',
    kidSummary: "5'e kadar çarpma ve 20 içinde kalansız bölme",
  ),
  MebOutcome(
    code: 'MAT.2.2.5',
    grade: 2,
    themeId: 'g2_t3',
    title:
        'Çarpma ve bölme işlemlerinin sonuçlarını tahminde bulunarak ve zihinden işlem yaparak muhakeme edebilme',
    kidSummary: 'Zihinden çarpma ve bölme muhakemesi',
  ),
  MebOutcome(
    code: 'MAT.2.2.6',
    grade: 2,
    themeId: 'g2_t3',
    title: 'Dört işlem bağlamında eşitliğin farklı anlamlarını yorumlayabilme',
    kidSummary: 'Dört işlemde eşitlik ve denge',
  ),

  // --- 2. Sınıf 4. Tema: Nesnelerin Geometrisi (1) ---
  MebOutcome(
    code: 'MAT.2.3.1',
    grade: 2,
    themeId: 'g2_t4',
    title:
        'Günlük yaşamda kullanılan nesneleri biçimsel özelliklerine göre geometrik cisim olarak sınıflandırabilme',
    kidSummary: 'Küp, prizma, küre ve silindiri sınıflandırma',
  ),
  MebOutcome(
    code: 'MAT.2.3.2',
    grade: 2,
    themeId: 'g2_t4',
    title: 'Geometrik cisim modellerini kullanarak yapılar sentezleyebilme',
    kidSummary: 'Geometrik cisimlerle yapı oluşturma',
  ),
  MebOutcome(
    code: 'MAT.2.3.3',
    grade: 2,
    themeId: 'g2_t4',
    title: 'Geometrik şekiller kullanarak modeller sentezleyebilme',
    kidSummary: 'Üçgen, kare, dikdörtgen, çember ve daire modelleri',
  ),
  MebOutcome(
    code: 'MAT.2.3.4',
    grade: 2,
    themeId: 'g2_t4',
    title:
        'Geometrik şekil ve cisimlerin yön, konum veya büyüklükleri değiştiğinde biçimsel özelliklerinin değişmediğini yorumlayabilme',
    kidSummary: 'Dönse veya büyüse de değişmeyen şekiller',
  ),
  MebOutcome(
    code: 'MAT.2.3.5',
    grade: 2,
    themeId: 'g2_t4',
    title:
        'Standart olmayan sıvı ölçme araçları ile sıvı miktarını tahmin edebilme',
    kidSummary: 'Bardak ve sürahi ile sıvı ölçme tahmini',
  ),

  // --- 2. Sınıf 5. Tema: Nesnelerin Geometrisi (2) ---
  MebOutcome(
    code: 'MAT.2.3.6',
    grade: 2,
    themeId: 'g2_t5',
    title:
        'Mesafe ve yönleri içerecek şekilde hedefe ulaşmak için kullanacağı uygun stratejilere karar verebilme',
    kidSummary: 'Haritada yön ve mesafe stratejileri',
  ),
  MebOutcome(
    code: 'MAT.2.3.7',
    grade: 2,
    themeId: 'g2_t5',
    title: 'Verilen şekiller arasından simetrik olanları ayırt edebilme',
    kidSummary: 'Simetrik şekilleri ve eş yarıları bulma',
  ),

  // --- 2. Sınıf 6. Tema: Veriye Dayalı Araştırma ---
  MebOutcome(
    code: 'MAT.2.4.1',
    grade: 2,
    themeId: 'g2_t6',
    title:
        'Kategorik veriye dayalı en çok iki veri grubu ile çalışabilme ve veriye dayalı karar verebilme',
    kidSummary: 'Çetele, sıklık tablosu ve şekil grafiği',
  ),
];

List<MathThemeItem> themesForGrade(int grade) =>
    mebThemes.where((t) => t.grade == grade).toList();

MathThemeItem? findThemeById(String? id) {
  if (id == null) return null;
  for (final t in mebThemes) {
    if (t.id == id) return t;
  }
  return null;
}

List<MebOutcome> outcomesForTheme(String themeId) =>
    mebOutcomes.where((o) => o.themeId == themeId).toList();

List<MebOutcome> outcomesForGrade(int grade) =>
    mebOutcomes.where((o) => o.grade == grade).toList();

// ============================================================================
// OYUNLAR VE MEB TEMA / KAZANIM EŞLEŞTİRMELERİ
// ============================================================================

enum GameKind { appleAdd, appleSub, numberLine, shapeMatch, miniQuiz }

class GameInfo {
  const GameInfo({
    required this.id,
    required this.kind,
    required this.title,
    required this.grade1Subtitle,
    required this.grade2Subtitle,
    required this.grade1OutcomeCodes,
    required this.grade2OutcomeCodes,
    required this.color,
    required this.themeIds,
    required this.shortInstruction,
  });

  final String id;
  final GameKind kind;
  final String title;
  final String grade1Subtitle;
  final String grade2Subtitle;
  final List<String> grade1OutcomeCodes;
  final List<String> grade2OutcomeCodes;
  final Color color;
  final Set<String> themeIds;
  final String shortInstruction;

  String subtitleFor(int grade) =>
      grade == 1 ? grade1Subtitle : grade2Subtitle;

  List<String> outcomeCodesFor(int grade) =>
      grade == 1 ? grade1OutcomeCodes : grade2OutcomeCodes;
}

const allGames = <GameInfo>[
  GameInfo(
    id: 'apple_add',
    kind: GameKind.appleAdd,
    title: 'Elma Ağacı',
    grade1Subtitle: "Toplamı 20'yi geçmeyen eldesiz toplama",
    grade2Subtitle: "100'e kadar toplama ve tekrarlı toplama",
    grade1OutcomeCodes: ['MAT.1.2.1', 'MAT.1.2.2', 'MAT.1.2.3'],
    grade2OutcomeCodes: ['MAT.2.2.1', 'MAT.2.2.2', 'MAT.2.2.4'],
    color: AppColors.green,
    themeIds: {'g1_t4', 'g2_t3'},
    shortInstruction: 'Ağaca elma ekle ve toplamını bul!',
  ),
  GameInfo(
    id: 'apple_sub',
    kind: GameKind.appleSub,
    title: 'Düşen Elmalar',
    grade1Subtitle: "20'ye kadar onluk bozmasız çıkarma",
    grade2Subtitle: "100'e kadar çıkarma ve ardışık çıkarma",
    grade1OutcomeCodes: ['MAT.1.2.1', 'MAT.1.2.2', 'MAT.1.2.4'],
    grade2OutcomeCodes: ['MAT.2.2.1', 'MAT.2.2.3', 'MAT.2.2.4'],
    color: AppColors.pink,
    themeIds: {'g1_t4', 'g2_t3'},
    shortInstruction: 'Düşen elmaları çıkar, ağaçta kaç elma kaldı bul!',
  ),
  GameInfo(
    id: 'number_line',
    kind: GameKind.numberLine,
    title: 'Sayı Doğrusu',
    grade1Subtitle: "20'ye kadar sayma, sıra sayısı ve ritmik sayma",
    grade2Subtitle: "100'e kadar sayı doğrusu, en yakın onluk ve örüntü",
    grade1OutcomeCodes: ['MAT.1.1.1', 'MAT.1.1.3', 'MAT.1.1.5', 'MAT.1.1.6'],
    grade2OutcomeCodes: ['MAT.2.1.1', 'MAT.2.1.3', 'MAT.2.1.4', 'MAT.2.1.5'],
    color: AppColors.blue,
    themeIds: {'g1_t1', 'g2_t1'},
    shortInstruction: 'Sayı doğrusunda istenen sayıyı bul!',
  ),
  GameInfo(
    id: 'shape_match',
    kind: GameKind.shapeMatch,
    title: 'Şekilleri Eşleştir',
    grade1Subtitle: 'Eş nesneler; üçgen, kare, dikdörtgen ve çember',
    grade2Subtitle: 'Geometrik cisimler, şekiller ve simetri eşleştirme',
    grade1OutcomeCodes: ['MAT.1.3.2', 'MAT.1.3.3', 'MAT.1.3.5'],
    grade2OutcomeCodes: ['MAT.2.3.1', 'MAT.2.3.3', 'MAT.2.3.4', 'MAT.2.3.7'],
    color: AppColors.purple,
    themeIds: {'g1_t5', 'g1_t6', 'g2_t4', 'g2_t5'},
    shortInstruction: 'Biçimsel özellikleri aynı olan şekilleri eşleştir!',
  ),
  GameInfo(
    id: 'mini_quiz',
    kind: GameKind.miniQuiz,
    title: 'Mini Test',
    grade1Subtitle: '1. sınıf MEB kazanım pekiştirme soruları',
    grade2Subtitle: '2. sınıf MEB kazanım pekiştirme soruları',
    grade1OutcomeCodes: [
      'MAT.1.1.4',
      'MAT.1.1.8',
      'MAT.1.1.9',
      'MAT.1.2.1',
      'MAT.1.3.1',
      'MAT.1.4.1',
    ],
    grade2OutcomeCodes: [
      'MAT.2.1.2',
      'MAT.2.1.7',
      'MAT.2.1.8',
      'MAT.2.1.9',
      'MAT.2.1.10',
      'MAT.2.2.6',
      'MAT.2.3.5',
      'MAT.2.4.1',
    ],
    color: AppColors.orange,
    themeIds: {
      'g1_t1',
      'g1_t2',
      'g1_t3',
      'g1_t4',
      'g1_t5',
      'g1_t6',
      'g1_t7',
      'g2_t1',
      'g2_t2',
      'g2_t3',
      'g2_t4',
      'g2_t5',
      'g2_t6',
    },
    shortInstruction: 'Soruyu incele, doğru cevaba dokun ve yıldızları topla!',
  ),
];

List<GameInfo> gamesForTheme(String? themeId) {
  if (themeId == null) return allGames;
  return allGames.where((g) => g.themeIds.contains(themeId)).toList();
}