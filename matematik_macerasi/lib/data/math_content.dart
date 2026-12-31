import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Resmî T.C. MEB Türkiye Yüzyılı Maarif Modeli (İlkokul Matematik Dersi
/// Öğretim Programı) öğrenme çıktısı / kazanım modeli.
///
/// Her kazanım, Öğrenme Döngüsündeki:
/// - Adım 2: Kısa görsel konu anlatımı ([lessonRule]) ve somut örnek ([lessonExample])
/// - Adım 3: İlgili önerilen oyun(lar) ([recommendedGameIds])
/// ile doğrudan eşleştirilmiştir.
class MebOutcome {
  const MebOutcome({
    required this.code,
    required this.grade,
    required this.themeId,
    required this.title,
    required this.kidSummary,
    required this.lessonRule,
    required this.lessonExample,
    required this.recommendedGameIds,
  });

  /// Resmî MEB kodu: örn. 'MAT.1.1.1', 'MAT.2.2.4'
  final String code;

  /// 1 veya 2
  final int grade;
  final String themeId;

  /// Resmî MEB öğrenme çıktısı ifadesi
  final String title;

  /// Çocuk ekranlarında az yazılı gösterim için kısa özet
  final String kidSummary;

  /// Öğrenme döngüsü 2. adım: Çocuğu yormayan kısa konu özeti (sesli okunur)
  final String lessonRule;

  /// Öğrenme döngüsü 2. adım: Renkli kutuda gösterilen somut görsel örnek
  final String lessonExample;

  /// Öğrenme döngüsü 3. adım: Bu kazanıma hizmet eden önerilen oyun ID'leri
  final List<String> recommendedGameIds;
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
// RESMÎ MEB ÖĞRENME ÇIKTILARI / KAZANIMLAR VE OYUN EŞLEŞTİRMELERİ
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
    lessonRule:
        'Her sayı bir nesne grubunun kaç tane olduğunu gösterir. Hiç nesne yoksa 0 deriz.',
    lessonExample: '🍎🍎🍎🍎🍎  →  5 tane elma   |   10 + 4  →  14',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.1.1.2',
    grade: 1,
    themeId: 'g1_t1',
    title:
        'Ögeleri dağınık veya düzenli bir şekilde bulunan bir nesne grubunu sayarken parçalar arasında ilişkileri çözümleyebilme',
    kidSummary: 'Nesneleri gruplayarak kolayca sayma',
    lessonRule:
        'Dağınık nesneleri iki gruba ayırıp birleştirirsek çok daha hızlı sayarız!',
    lessonExample: '🚂 [🧸🧸🧸] ve [🧸🧸]  →  3 ve 2 birlikte 5 eder',
    recommendedGameIds: ['train_add'],
  ),
  MebOutcome(
    code: 'MAT.1.1.3',
    grade: 1,
    themeId: 'g1_t1',
    title: 'Nesnelerin sıra sayısını gösterebilme',
    kidSummary: 'Sıra sayılarını (1., 2., 3. ...) bulma',
    lessonRule:
        'Yarışta veya sırada yerimizi söylerken sayının yanına nokta koyarız: 1. (birinci), 2. (ikinci).',
    lessonExample: '🦊 1.   🐰 2.   🐼 3.   🐻 4.',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.1.1.4',
    grade: 1,
    themeId: 'g1_t1',
    title:
        'İki niceliğin büyüklüğünü "çok", "daha çok", "az", "daha az" veya "eşit" terimleriyle karşılaştırabilme',
    kidSummary: 'Çoklukları az, çok ve eşit olarak karşılaştırma',
    lessonRule:
        'Sayı doğrusunda sağa gittikçe sayılar büyür (daha çok), sola gittikçe küçülür (daha az).',
    lessonExample: '8 elma, 5 elmadan DAHA ÇOKTUR  (8 > 5)',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.1.1.5',
    grade: 1,
    themeId: 'g1_t1',
    title: "100'e kadar ileriye ve 20'den geriye doğru ritmik sayabilme",
    kidSummary: 'İleriye ve geriye ritmik sayma',
    lessonRule:
        'Eşit adımlarla zıplayarak saymaya ritmik sayma denir: beşer, onar ileriye veya ikişer geriye!',
    lessonExample: '5 → 10 → 15 → 20   |   20 → 18 → 16 → 14',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.1.1.6',
    grade: 1,
    themeId: 'g1_t1',
    title: 'Artan veya azalan sayı ve şekil örüntülerini çözümleyebilme',
    kidSummary: 'Sayı ve şekil örüntülerini tamamlama',
    lessonRule:
        'Belirli bir kurala göre düzenli artan, azalan veya tekrar eden dizilere örüntü denir.',
    lessonExample: '2 → 4 → 6 → 8 → ?  (Her adımda +2 artıyor: 10)',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.1.1.7',
    grade: 1,
    themeId: 'g1_t1',
    title:
        "Verilen bir çokluktaki ilişkilerden yararlanarak 20'ye kadar (20 dâhil) olan nesnelerin sayısını tahmin edebilme",
    kidSummary: 'Nesne sayısını tahmin etme ve sayma',
    lessonRule:
        'Önce 5 veya 10 nesnelik bir gruba bakıp tahmin ederiz, sonra tek tek sayarak kontrol ederiz.',
    lessonExample: 'Tahminim: 10 civarı  →  Saydım: Tam 11 tane!',
    recommendedGameIds: ['number_line'],
  ),

  // --- 1. Sınıf 2. Tema: Sayılar ve Nicelikler (2) ---
  MebOutcome(
    code: 'MAT.1.1.8',
    grade: 1,
    themeId: 'g1_t2',
    title:
        'Standart olmayan uygun ölçme araçları ile nesnelerin uzunluğunu ve tartacağı kütlenin ölçüm sonuçlarını tahmin edebilme',
    kidSummary: 'Karış, adım ve eşit kollu terazi ile ölçme',
    lessonRule:
        'Masanın boyunu karışla, sınıfın boyunu adımla ölçebiliriz. Terazide ağır olan kefesi aşağı iner.',
    lessonExample: '✋ Sıramın boyu: 6 karış   |   ⚖️ Karpuz elmadan ağırdır',
    recommendedGameIds: ['number_line'],
  ),

  // --- 1. Sınıf 3. Tema: Sayılar ve Nicelikler (3) ---
  MebOutcome(
    code: 'MAT.1.1.9',
    grade: 1,
    themeId: 'g1_t3',
    title:
        'Paraların (1 TL, 5 TL, 10 TL, 20 TL, 50 TL, 100 TL ve 200 TL) temsil ettiği büyüklükleri tanıyabilme',
    kidSummary: 'Türk lirası paralarımızı tanıma',
    lessonRule:
        'Alışverişte Türk lirası (TL) kullanırız. Küçük paraları birleştirerek büyük değerler elde ederiz.',
    lessonExample:
        '🪙 5 TL + 10 TL = 15 TL   |   💵 En büyük kâğıt para: 200 TL',
    recommendedGameIds: ['money_count'],
  ),

  // --- 1. Sınıf 4. Tema: İşlemlerden Cebirsel Düşünmeye ---
  MebOutcome(
    code: 'MAT.1.2.1',
    grade: 1,
    themeId: 'g1_t4',
    title:
        'Günlük yaşamın içerdiği toplama ve çıkarma işlemlerini çözümleyebilme',
    kidSummary: "20'ye kadar eldesiz toplama ve çıkarma",
    lessonRule:
        'Nesneleri bir araya getirince TOPLAMA (+), nesneler azalıp ayrılınca ÇIKARMA (−) yaparız.',
    lessonExample:
        '🚂 3 + 4 = 7 (Vagonlar birleşti)  |  🍎 8 − 3 = 5 (Elma düştü)',
    recommendedGameIds: ['train_add', 'apple_sub'],
  ),
  MebOutcome(
    code: 'MAT.1.2.2',
    grade: 1,
    themeId: 'g1_t4',
    title:
        'Toplama ve çıkarma işlemlerinin sonuçlarını tahminde bulunarak ve zihinden işlem yaparak muhakeme edebilme',
    kidSummary: 'Zihinden toplama-çıkarma ve tahmin',
    lessonRule:
        'Sayıları 10 sayısına tamamlayarak zihnimizden çok hızlı toplama ve çıkarma yapabiliriz.',
    lessonExample: '8 + 5  →  (8 + 2) + 3  →  10 + 3 = 13',
    recommendedGameIds: ['train_add', 'apple_sub'],
  ),
  MebOutcome(
    code: 'MAT.1.2.3',
    grade: 1,
    themeId: 'g1_t4',
    title:
        'Eşit işaretinin anlamını toplama ve çıkarma işlemi bağlamında yorumlayabilme',
    kidSummary: 'İşlemlerde eşitlik (=) ve denge',
    lessonRule:
        'Eşittir (=) işareti bir terazinin dengede olması gibidir; iki tarafın değeri birbirine aynıdır.',
    lessonExample: '⚖️ 4 + 3 = 7   ve   5 + 2 = 4 + 3',
    recommendedGameIds: ['train_add'],
  ),
  MebOutcome(
    code: 'MAT.1.2.4',
    grade: 1,
    themeId: 'g1_t4',
    title: 'Toplama ve çıkarma işlemlerinin ilişkisini yorumlayabilme',
    kidSummary: 'Toplama ve çıkarmanın ters işlem ilişkisi',
    lessonRule:
        'Toplama ile çıkarma birbirinin tersidir. Birleştirdiğimiz nesneleri ayırırsak başa döneriz.',
    lessonExample: '6 + 4 = 10   ⇔   10 − 4 = 6',
    recommendedGameIds: ['apple_sub', 'train_add'],
  ),

  // --- 1. Sınıf 5. Tema: Nesnelerin Geometrisi (1) ---
  MebOutcome(
    code: 'MAT.1.3.1',
    grade: 1,
    themeId: 'g1_t5',
    title:
        'Hedefe ulaşmak için mesafeleri ve yönleri içeren yönergeleri çözümleyebilme',
    kidSummary: 'Yer, yön ve mesafe yönergeleri',
    lessonRule:
        'Hedefe ulaşmak için sağ, sol, ileri, geri gibi yön ve adım yönergelerini sayı doğrusunda takip ederiz.',
    lessonExample: '🦊 2 noktasından 3 adım sağa (ileri) git → 5 noktası!',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.1.3.2',
    grade: 1,
    themeId: 'g1_t5',
    title: 'Nesnelerin eşliğini değerlendirebilme',
    kidSummary: 'Birbiriyle eş olan nesneleri bulma',
    lessonRule:
        'Biçimi ve büyüklüğü birebir aynı olan nesnelere EŞ NESNELER denir.',
    lessonExample: '🔷 Büyük Mavi Kare  ≅  🔷 Büyük Mavi Kare (Eş!)',
    recommendedGameIds: ['shape_match'],
  ),

  // --- 1. Sınıf 6. Tema: Nesnelerin Geometrisi (2) ---
  MebOutcome(
    code: 'MAT.1.3.3',
    grade: 1,
    themeId: 'g1_t6',
    title:
        'Günlük yaşamdaki nesneleri biçimsel özelliklerine göre ayırt edebilme',
    kidSummary: 'Nesnelerin biçimsel özelliklerini ayırt etme',
    lessonRule:
        'Bazı nesnelerin düz yüzleri ve köşeleri vardır (kutu gibi), bazıları ise yuvarlaktır (top gibi).',
    lessonExample: '📦 Kutu → Köşeli ve düz yüzlü   |   ⚽ Top → Yuvarlak',
    recommendedGameIds: ['shape_match'],
  ),
  MebOutcome(
    code: 'MAT.1.3.4',
    grade: 1,
    themeId: 'g1_t6',
    title:
        'Günlük yaşamda karşılaşılan geometrik yapılardaki geometrik şekilleri çözümleyebilme',
    kidSummary: 'Yapılardaki geometrik şekilleri keşfetme',
    lessonRule:
        'Evlerin çatısı üçgene, pencereleri kareye, kapıları dikdörtgene, tekerlekler çembere benzer!',
    lessonExample: '🏠 Çatı: Üçgen  |  Pencere: Kare  |  Kapı: Dikdörtgen',
    recommendedGameIds: ['shape_match'],
  ),
  MebOutcome(
    code: 'MAT.1.3.5',
    grade: 1,
    themeId: 'g1_t6',
    title: 'Biçimsel özelliklerine göre geometrik şekilleri sınıflandırabilme',
    kidSummary: 'Üçgen, kare, dikdörtgen ve çemberi sınıflandırma',
    lessonRule:
        'Üçgenin 3 kenarı, kare ve dikdörtgenin 4 kenarı vardır. Çemberin ise kenarı ve köşesi yoktur.',
    lessonExample: '🔺 Üçgen (3)  |  🟦 Kare (4 eşit)  |  ⭕ Çember (0 köşe)',
    recommendedGameIds: ['shape_match'],
  ),

  // --- 1. Sınıf 7. Tema: Veriye Dayalı Araştırma ---
  MebOutcome(
    code: 'MAT.1.4.1',
    grade: 1,
    themeId: 'g1_t7',
    title:
        'Kategorik veriye dayalı temel veri grubu ile çalışabilme ve veriye dayalı karar verebilme',
    kidSummary: 'Çetele, sıklık tablosu ve nesne grafiği',
    lessonRule:
        'Araştırma sonuçlarını çizgilerle çetele tablosunda, sembollerle nesne grafiğinde gösteririz.',
    lessonExample:
        'Elma sevenler: |||| (4 kişi)   |   Çilek sevenler: ||| (3 kişi)',
    recommendedGameIds: ['data_graph'],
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
    lessonRule:
        "10 tane birlik birleşip 1 onluk yapar. 10 tane onluk ise 100 sayısını oluşturur.",
    lessonExample: '4 onluk ve 7 birlik  →  47 ("Kırk yedi")',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.2.1.2',
    grade: 2,
    themeId: 'g2_t1',
    title: 'İki basamaklı sayıları çözümleyebilme',
    kidSummary: 'Onluk, birlik ve basamak değeri',
    lessonRule:
        'İki basamaklı sayıda sol basamak ONLAR, sağ basamak BİRLER basamağıdır.',
    lessonExample: '53 = 5 Onluk (50) + 3 Birlik (3)',
    recommendedGameIds: ['train_add'],
  ),
  MebOutcome(
    code: 'MAT.2.1.3',
    grade: 2,
    themeId: 'g2_t1',
    title: 'Sayıların sırasını belirleyebilme',
    kidSummary: 'Sayı doğrusu, sıralama ve en yakın onluk',
    lessonRule:
        'Birler basamağı 1, 2, 3, 4 ise kendi onluğuna; 5, 6, 7, 8, 9 ise sonraki onluğa yuvarlanır.',
    lessonExample: '34 → 30 (en yakın onluk)   |   37 → 40 (en yakın onluk)',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.2.1.4',
    grade: 2,
    themeId: 'g2_t1',
    title: 'İleriye ve geriye doğru ritmik sayabilme',
    kidSummary: 'İkişer, üçer, dörder, beşer ve onar ritmik sayma',
    lessonRule:
        "2'şer (20'ye), 3'er (30'a), 4'er (40'a), 5'er ve 10'ar (100'e kadar) ileri ve geri sayarız.",
    lessonExample: '3 → 6 → 9 → 12 → 15   |   4 → 8 → 12 → 16 → 20',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.2.1.5',
    grade: 2,
    themeId: 'g2_t1',
    title:
        'Sayı ve sayı temsiline dönüşen şekil örüntülerine dayalı çıkarım yapabilme',
    kidSummary: 'Sayı ve şekil örüntüsü kuralları',
    lessonRule:
        'Örüntüdeki ardışık sayılar arasındaki farkı bularak kuralı keşfeder ve eksik terimi tamamlarız.',
    lessonExample: '15 → 20 → 25 → 30 → ?  (Kural: +5, Cevap: 35)',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.2.1.6',
    grade: 2,
    themeId: 'g2_t1',
    title:
        "Bir çokluktaki ilişkilerden yararlanarak 50'ye kadar olan nesnelerin sayısını tahmin edebilme",
    kidSummary: "50'ye kadar nesne sayısını tahmin etme",
    lessonRule:
        '10 nesnelik bir referans grubuna bakarak daha büyük gruplarda kaç nesne olduğunu tahmin ederiz.',
    lessonExample: '1 kavanozda 10 bilye varsa, 3 dolu kavanoz ≈ 30 bilye!',
    recommendedGameIds: ['number_line'],
  ),

  // --- 2. Sınıf 2. Tema: Sayılar ve Nicelikler (2) ---
  MebOutcome(
    code: 'MAT.2.1.7',
    grade: 2,
    themeId: 'g2_t2',
    title: 'Bütün, yarım ve çeyrek arasındaki ilişkiyi çözümleyebilme',
    kidSummary: 'Bütün, yarım ve çeyrek kesirler',
    lessonRule:
        '1 bütün, 2 eş YARIMA veya 4 eş ÇEYREĞE ayrılır. 1 yarım ise 2 çeyreğe eşittir.',
    lessonExample: '🍕 1 Bütün = 2 Yarım = 4 Çeyrek',
    recommendedGameIds: ['shape_match'],
  ),
  MebOutcome(
    code: 'MAT.2.1.8',
    grade: 2,
    themeId: 'g2_t2',
    title: 'Paraları değerlerine göre ilişkilendirerek çözümleyebilme',
    kidSummary: 'Kuruş ve Türk lirası ilişkisi',
    lessonRule:
        '100 kuruş (kr) birleştiğinde 1 Türk lirası (1 TL) eder. İki tane 50 kr = 1 TL!',
    lessonExample: '🪙 50 kr + 50 kr = 100 kr = 1 TL',
    recommendedGameIds: ['money_count'],
  ),
  MebOutcome(
    code: 'MAT.2.1.9',
    grade: 2,
    themeId: 'g2_t2',
    title: 'Zaman ölçü birimlerini okuyabilme ve yazabilme',
    kidSummary: 'Tam, yarım ve çeyrek saatleri okuma',
    lessonRule:
        '1 saat 60 dakikadır. Yelkovan 12’de tam saat, 6’da buçuk (30 dk), 3’te çeyrek geçedir (15 dk).',
    lessonExample: '🕒 03:00 Tam  |  03:30 Buçuk  |  03:15 Çeyrek geçiyor',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.2.1.10',
    grade: 2,
    themeId: 'g2_t2',
    title:
        'Standart uzunluk ve kütle ölçme araçlarının ve birimlerinin gerekliliğini yansıtabilme',
    kidSummary: 'Metre-santimetre ve kilogram-gram birimleri',
    lessonRule:
        'Herkesin aynı sonucu bulması için uzunlukta metre (m) ve santimetre (cm), kütlede kilogram (kg) kullanırız.',
    lessonExample: '📏 1 metre (m) = 100 santimetre (cm)',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.2.1.11',
    grade: 2,
    themeId: 'g2_t2',
    title:
        'Standart uzunluk ve kütle ölçü birimleri cinsinden uzunlukları ve kütleleri tahmin edebilme',
    kidSummary: 'Standart birimlerle uzunluk ve kütle tahmini',
    lessonRule:
        'Kalemin boyunu cm cetveliyle ölçer, sayı doğrusunda başlangıç ve bitiş farkına bakarız.',
    lessonExample: '✏️ Kalem ≈ 15 cm   |   🍉 Karpuz ≈ 4 kg',
    recommendedGameIds: ['number_line'],
  ),

  // --- 2. Sınıf 3. Tema: İşlemlerden Cebirsel Düşünmeye ---
  MebOutcome(
    code: 'MAT.2.2.1',
    grade: 2,
    themeId: 'g2_t3',
    title:
        'Toplama ve çıkarma işlemleri gerektiren günlük yaşam problemlerini çözebilme',
    kidSummary: "100'e kadar toplama ve çıkarma problemleri",
    lessonRule:
        'Önce onlukları ve birlikleri birleştirir (toplama) veya ayırırız (çıkarma).',
    lessonExample: '🚂 24 + 15 = 39   |   🍎 46 − 14 = 32',
    recommendedGameIds: ['train_add', 'apple_sub'],
  ),
  MebOutcome(
    code: 'MAT.2.2.2',
    grade: 2,
    themeId: 'g2_t3',
    title:
        'Toplama ve çıkarma işlemlerinin sonuçlarını tahminde bulunarak ve zihinden işlem yaparak muhakeme edebilme',
    kidSummary: 'İki basamaklı sayılarla zihinden işlem',
    lessonRule:
        'Sayıları en yakın onluğa yuvarlayarak sonucu kolayca tahmin edebilir, onluk-birlik ayırarak zihinden çözebiliriz.',
    lessonExample: '30 + 20 = 50   |   50 − 20 = 30',
    recommendedGameIds: ['train_add', 'apple_sub'],
  ),
  MebOutcome(
    code: 'MAT.2.2.3',
    grade: 2,
    themeId: 'g2_t3',
    title: 'Toplama ve çıkarma işlemlerinin ilişkisini yorumlayabilme',
    kidSummary: 'Toplama ve çıkarmanın ters işlem ilişkisi',
    lessonRule:
        'Toplamada verilmeyen toplananı bulmak için toplamdan diğer toplananı çıkarırız.',
    lessonExample: '25 + ? = 40   ⇒   40 − 25 = 15',
    recommendedGameIds: ['apple_sub', 'train_add'],
  ),
  MebOutcome(
    code: 'MAT.2.2.4',
    grade: 2,
    themeId: 'g2_t3',
    title:
        'Çarpma ve bölme işlemlerini toplama ve çıkarma işlemlerine dayalı olarak çözümleyebilme',
    kidSummary: "5'e kadar çarpma ve 20 içinde kalansız bölme",
    lessonRule:
        'Çarpma eşit grupların tekrarlı toplamasıdır; bölme ise eşit paylaştırma (ardışık çıkarma) işlemidir.',
    lessonExample: '3 + 3 + 3 + 3  →  4 × 3 = 12   |   12 ÷ 3 = 4',
    recommendedGameIds: ['train_add', 'apple_sub'],
  ),
  MebOutcome(
    code: 'MAT.2.2.5',
    grade: 2,
    themeId: 'g2_t3',
    title:
        'Çarpma ve bölme işlemlerinin sonuçlarını tahminde bulunarak ve zihinden işlem yaparak muhakeme edebilme',
    kidSummary: 'Zihinden çarpma ve bölme muhakemesi',
    lessonRule:
        'Bir sayıyı 10 ile kısa yoldan çarpar, ikiye bölerek yarısını zihinden bulabiliriz.',
    lessonExample: '4 × 5 = 20   |   20 ÷ 2 = 10 (yarısı)',
    recommendedGameIds: ['train_add', 'apple_sub'],
  ),
  MebOutcome(
    code: 'MAT.2.2.6',
    grade: 2,
    themeId: 'g2_t3',
    title: 'Dört işlem bağlamında eşitliğin farklı anlamlarını yorumlayabilme',
    kidSummary: 'Dört işlemde eşitlik ve denge',
    lessonRule:
        'Eşitliğin (=) her iki yanındaki işlemler aynı sonucu veriyorsa eşitlik korunur.',
    lessonExample: '⚖️ 12 + 8 = 25 − 5  (İki taraf da 20!)',
    recommendedGameIds: ['train_add'],
  ),

  // --- 2. Sınıf 4. Tema: Nesnelerin Geometrisi (1) ---
  MebOutcome(
    code: 'MAT.2.3.1',
    grade: 2,
    themeId: 'g2_t4',
    title:
        'Günlük yaşamda kullanılan nesneleri biçimsel özelliklerine göre geometrik cisim olarak sınıflandırabilme',
    kidSummary: 'Küp, prizma, küre ve silindiri sınıflandırma',
    lessonRule:
        'Zar KÜP, kibrit kutusu PRİZMA, konserve kutusu SİLİNDİR, top ise KÜRE modelidir.',
    lessonExample: '🎲 Küp  |  🥫 Silindir  |  ⚽ Küre  |  📦 Prizma',
    recommendedGameIds: ['shape_match'],
  ),
  MebOutcome(
    code: 'MAT.2.3.2',
    grade: 2,
    themeId: 'g2_t4',
    title: 'Geometrik cisim modellerini kullanarak yapılar sentezleyebilme',
    kidSummary: 'Geometrik cisimlerle yapı oluşturma',
    lessonRule:
        'Düz yüzlü prizma ve küpleri üst üste koyarak sağlam kuleler ve ev modelleri kurabiliriz.',
    lessonExample: '📦 Prizma gövde + 🔺 Üçgen prizma çatı = Ev modeli',
    recommendedGameIds: ['shape_match'],
  ),
  MebOutcome(
    code: 'MAT.2.3.3',
    grade: 2,
    themeId: 'g2_t4',
    title: 'Geometrik şekiller kullanarak modeller sentezleyebilme',
    kidSummary: 'Üçgen, kare, dikdörtgen, çember ve daire modelleri',
    lessonRule:
        'İçi boş halkaya ÇEMBER (simit gibi), içi dolu yuvarlak şekle DAİRE (madeni para gibi) denir.',
    lessonExample: '⭕ Çember (içi boş)   |   🟠 Daire (içi dolu)',
    recommendedGameIds: ['shape_match'],
  ),
  MebOutcome(
    code: 'MAT.2.3.4',
    grade: 2,
    themeId: 'g2_t4',
    title:
        'Geometrik şekil ve cisimlerin yön, konum veya büyüklükleri değiştiğinde biçimsel özelliklerinin değişmediğini yorumlayabilme',
    kidSummary: 'Dönse veya büyüse de değişmeyen şekiller',
    lessonRule:
        'Bir üçgeni döndürsek de büyütsek de yine 3 kenarı ve 3 köşesi vardır; üçgen olmaya devam eder!',
    lessonExample: '🔺 Düz Üçgen  ↔  🔻 Ters Üçgen  (İkisi de Üçgen!)',
    recommendedGameIds: ['shape_match'],
  ),
  MebOutcome(
    code: 'MAT.2.3.5',
    grade: 2,
    themeId: 'g2_t4',
    title:
        'Standart olmayan sıvı ölçme araçları ile sıvı miktarını tahmin edebilme',
    kidSummary: 'Bardak ve sürahi ile sıvı ölçme tahmini',
    lessonRule:
        'Su ve süt gibi sıvıları bardak ve sürahi ölçeğiyle sayı doğrusunda ölçüp karşılaştırabiliriz.',
    lessonExample: '🫗 1 Sürahi su = 4 Bardak su  →  2 Sürahi = 8 Bardak',
    recommendedGameIds: ['number_line'],
  ),

  // --- 2. Sınıf 5. Tema: Nesnelerin Geometrisi (2) ---
  MebOutcome(
    code: 'MAT.2.3.6',
    grade: 2,
    themeId: 'g2_t5',
    title:
        'Mesafe ve yönleri içerecek şekilde hedefe ulaşmak için kullanacağı uygun stratejilere karar verebilme',
    kidSummary: 'Sayı doğrusunda yön ve mesafe adımları',
    lessonRule:
        'Hedefe ulaşmak için başlangıç noktasından ileri (sağa) ve geri (sola) atılan adımları sayı doğrusunda takip ederiz.',
    lessonExample: '🦊 20 noktasından 3 onluk adım ileri → 50 noktası!',
    recommendedGameIds: ['number_line'],
  ),
  MebOutcome(
    code: 'MAT.2.3.7',
    grade: 2,
    themeId: 'g2_t5',
    title: 'Verilen şekiller arasından simetrik olanları ayırt edebilme',
    kidSummary: 'Simetrik şekilleri ve eş yarıları bulma',
    lessonRule:
        'Ortadan katlandığında iki yarısı üst üste tam çakışan şekillere SİMETRİK şekiller denir.',
    lessonExample: '🦋 Kelebek kanatları  |  ❤️ Kalp  (Ortadan iki eş yarı!)',
    recommendedGameIds: ['shape_match'],
  ),

  // --- 2. Sınıf 6. Tema: Veriye Dayalı Araştırma ---
  MebOutcome(
    code: 'MAT.2.4.1',
    grade: 2,
    themeId: 'g2_t6',
    title:
        'Kategorik veriye dayalı en çok iki veri grubu ile çalışabilme ve veriye dayalı karar verebilme',
    kidSummary: 'Çetele, sıklık tablosu ve şekil grafiği',
    lessonRule:
        'Şekil grafiğinde her sembolün kaç nesneyi gösterdiğine (notuna) dikkat ederek verileri karşılaştırırız.',
    lessonExample: '📊 Her ⭐ = 2 öğrenci ise: ⭐⭐⭐ = 6 öğrenci',
    recommendedGameIds: ['data_graph'],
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

MebOutcome? findOutcomeByCode(String? code) {
  if (code == null) return null;
  for (final o in mebOutcomes) {
    if (o.code == code) return o;
  }
  return null;
}

List<MebOutcome> outcomesForTheme(String themeId) =>
    mebOutcomes.where((o) => o.themeId == themeId).toList();

List<MebOutcome> outcomesForGrade(int grade) =>
    mebOutcomes.where((o) => o.grade == grade).toList();

// ============================================================================
// 7 ETKİLEŞİMLİ OYUN VE ÇOKLU MEB KAZANIM BAĞLANTILARI
// ============================================================================

enum GameKind {
  trainAdd,
  appleSub,
  numberLine,
  shapeMatch,
  moneyCount,
  dataGraph,
  miniQuiz,
}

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

  /// Bu oyunun hizmet ettiği resmî MEB kazanım kodları
  final List<String> grade1OutcomeCodes;
  final List<String> grade2OutcomeCodes;
  final Color color;

  /// İlişkili olduğu MEB tema ID'leri
  final Set<String> themeIds;

  /// Kısa görsel yönerge
  final String shortInstruction;

  String subtitleFor(int grade) => grade == 1 ? grade1Subtitle : grade2Subtitle;

  List<String> outcomeCodesFor(int grade) =>
      grade == 1 ? grade1OutcomeCodes : grade2OutcomeCodes;
}

const allGames = <GameInfo>[
  GameInfo(
    id: 'train_add',
    kind: GameKind.trainAdd,
    title: 'Vagonları Birleştir',
    grade1Subtitle: "Trenini tamamla: 20'ye kadar toplama işlemi",
    grade2Subtitle: "Trenini tamamla: 100'e kadar toplama ve eşitlik",
    grade1OutcomeCodes: [
      'MAT.1.1.2',
      'MAT.1.2.1',
      'MAT.1.2.2',
      'MAT.1.2.3',
      'MAT.1.2.4',
    ],
    grade2OutcomeCodes: [
      'MAT.2.1.2',
      'MAT.2.2.1',
      'MAT.2.2.2',
      'MAT.2.2.3',
      'MAT.2.2.4',
      'MAT.2.2.5',
      'MAT.2.2.6',
    ],
    color: AppColors.green,
    themeIds: {'g1_t1', 'g1_t4', 'g2_t1', 'g2_t3'},
    shortInstruction:
        'Vagonlardaki oyuncakları bir araya getir, toplamı bul ve treni yola çıkar!',
  ),
  GameInfo(
    id: 'apple_sub',
    kind: GameKind.appleSub,
    title: 'Elma Ağacı',
    grade1Subtitle: "Ağacı salla: 20'ye kadar çıkarma işlemi",
    grade2Subtitle: "Ağacı salla: 100'e kadar çıkarma işlemi",
    grade1OutcomeCodes: ['MAT.1.2.1', 'MAT.1.2.2', 'MAT.1.2.4'],
    grade2OutcomeCodes: [
      'MAT.2.2.1',
      'MAT.2.2.2',
      'MAT.2.2.3',
      'MAT.2.2.4',
      'MAT.2.2.5',
    ],
    color: AppColors.pink,
    themeIds: {'g1_t4', 'g2_t3'},
    shortInstruction:
        'Telefonu salla veya ağaca dokun; düşen elmaları çıkarıp kalanı bul!',
  ),
  GameInfo(
    id: 'number_line',
    kind: GameKind.numberLine,
    title: 'Sayı Doğrusu',
    grade1Subtitle: 'Maskot adımları, karışla ölçme, sıralama ve örüntü',
    grade2Subtitle: 'Adım-yön, cetvelle ölçme, saat ölçeği ve en yakın onluk',
    grade1OutcomeCodes: [
      'MAT.1.1.1',
      'MAT.1.1.3',
      'MAT.1.1.4',
      'MAT.1.1.5',
      'MAT.1.1.6',
      'MAT.1.1.7',
      'MAT.1.1.8',
      'MAT.1.3.1',
    ],
    grade2OutcomeCodes: [
      'MAT.2.1.1',
      'MAT.2.1.3',
      'MAT.2.1.4',
      'MAT.2.1.5',
      'MAT.2.1.6',
      'MAT.2.1.9',
      'MAT.2.1.10',
      'MAT.2.1.11',
      'MAT.2.3.5',
      'MAT.2.3.6',
    ],
    color: AppColors.blue,
    themeIds: {
      'g1_t1',
      'g1_t2',
      'g1_t5',
      'g2_t1',
      'g2_t2',
      'g2_t4',
      'g2_t5',
    },
    shortInstruction:
        'Maskotun adımlarını ve ölçülen uzunluğu sayı doğrusunda bul!',
  ),
  GameInfo(
    id: 'shape_match',
    kind: GameKind.shapeMatch,
    title: 'Şekil Eşleştirme',
    grade1Subtitle: 'Ok sürükle: Eş nesneler, üçgen, kare, dikdörtgen, çember',
    grade2Subtitle: 'Ok sürükle: Cisimler, şekiller, kesirler ve simetri',
    grade1OutcomeCodes: [
      'MAT.1.3.2',
      'MAT.1.3.3',
      'MAT.1.3.4',
      'MAT.1.3.5',
    ],
    grade2OutcomeCodes: [
      'MAT.2.1.7',
      'MAT.2.3.1',
      'MAT.2.3.2',
      'MAT.2.3.3',
      'MAT.2.3.4',
      'MAT.2.3.7',
    ],
    color: AppColors.purple,
    themeIds: {'g1_t5', 'g1_t6', 'g2_t2', 'g2_t4', 'g2_t5'},
    shortInstruction: 'Soldaki şekilden sağdaki eşine parmağınla ok sürükle!',
  ),
  GameInfo(
    id: 'money_count',
    kind: GameKind.moneyCount,
    title: 'Kumbara ve Paralar',
    grade1Subtitle: '1 TL – 200 TL paralarımızı tanıma ve birleştirme',
    grade2Subtitle: 'Kuruş – Türk lirası ilişkisi ve kumbara hesabı',
    grade1OutcomeCodes: ['MAT.1.1.9'],
    grade2OutcomeCodes: ['MAT.2.1.8'],
    color: AppColors.star,
    themeIds: {'g1_t3', 'g2_t2'},
    shortInstruction:
        'Doğru madeni ve kâğıt paraları kumbaraya atarak tutarı tamamla!',
  ),
  GameInfo(
    id: 'data_graph',
    kind: GameKind.dataGraph,
    title: 'Orman Grafiği',
    grade1Subtitle: 'Çetele tablosu, sıklık tablosu ve nesne grafiği',
    grade2Subtitle: 'Çetele tablosu ve ölçekli şekil grafiği yorumlama',
    grade1OutcomeCodes: ['MAT.1.4.1'],
    grade2OutcomeCodes: ['MAT.2.4.1'],
    color: AppColors.blue,
    themeIds: {'g1_t7', 'g2_t6'},
    shortInstruction:
        'Çetele tablosuna göre grafiği oluştur ve soruları yanıtla!',
  ),
  GameInfo(
    id: 'mini_quiz',
    kind: GameKind.miniQuiz,
    title: 'Mini Test',
    grade1Subtitle: '1. sınıf kazanım testi ve tema değerlendirmesi',
    grade2Subtitle: '2. sınıf kazanım testi ve tema değerlendirmesi',
    grade1OutcomeCodes: [
      'MAT.1.1.1',
      'MAT.1.1.8',
      'MAT.1.1.9',
      'MAT.1.2.1',
      'MAT.1.3.5',
      'MAT.1.4.1',
    ],
    grade2OutcomeCodes: [
      'MAT.2.1.2',
      'MAT.2.1.7',
      'MAT.2.1.8',
      'MAT.2.1.9',
      'MAT.2.1.11',
      'MAT.2.2.5',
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
    shortInstruction: 'Kazanım ve tema değerlendirme sorularını çöz!',
  ),
];

GameInfo findGameById(String id) {
  for (final g in allGames) {
    if (g.id == id) return g;
  }
  return allGames.first;
}

List<GameInfo> gamesForTheme(String? themeId) {
  if (themeId == null) return allGames;
  return allGames.where((g) => g.themeIds.contains(themeId)).toList();
}