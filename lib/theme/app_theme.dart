import 'package:flutter/material.dart';

class SayacHalkaDurumu {
  final Color halkaRengi;
  final Color metinRengi;
  final String mesaj;

  const SayacHalkaDurumu({
    required this.halkaRengi,
    required this.metinRengi,
    required this.mesaj,
  });
}

class IpucuMaddesi {
  final String emoji;
  final String baslik;
  final String aciklama;

  const IpucuMaddesi({
    required this.emoji,
    required this.baslik,
    required this.aciklama,
  });
}

class SayfaIpucuButonu extends StatelessWidget {
  final String baslik;
  final List<IpucuMaddesi> ipuclari;
  final bool karanlik;

  const SayfaIpucuButonu({
    super.key,
    required this.baslik,
    required this.ipuclari,
    required this.karanlik,
  });

  Future<void> _ipucuPenceresiniAc(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: karanlik
                            ? AppTheme.koyuKenarlik
                            : AppTheme.acikKenarlik,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppTheme.ormanYesili.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '?',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: karanlik
                                  ? AppTheme.parlakYesil
                                  : AppTheme.ormanYesili,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          baslik,
                          style: AppTheme.baslikStili(karanlik, boyut: 17.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...ipuclari.map(
                    (madde) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: karanlik
                            ? AppTheme.koyuArkaPlan
                            : AppTheme.acikArkaPlan,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: karanlik
                              ? AppTheme.koyuKenarlik
                              : AppTheme.acikKenarlik,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            madde.emoji,
                            style: const TextStyle(fontSize: 19),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  madde.baslik,
                                  style: AppTheme.baslikStili(
                                    karanlik,
                                    boyut: 14,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  madde.aciklama,
                                  style: AppTheme.aciklamaStili(
                                    karanlik,
                                    boyut: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.ormanYesili,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Anladım',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Nasıl Kullanılır?',
      child: InkWell(
        onTap: () => _ipucuPenceresiniAc(context),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppTheme.ormanYesili.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppTheme.ormanYesili.withValues(alpha: 0.3),
            ),
          ),
          child: Center(
            child: Text(
              '?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: karanlik ? AppTheme.parlakYesil : AppTheme.ormanYesili,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppTheme {
  // Ana tema renkleri
  static const Color ormanYesili = Color(0xFF0B4F3A);
  static const Color parlakYesil = Color(0xFF34D399);
  static const Color ikincilYesil = Color(0xFF1E8A5E);
  static const Color vurguTuruncu = Color(0xFFF59E0B);
  static const Color vurguKirmizi = Color(0xFFD93636);

  // Açık tema yüzey ve kenarlık renkleri
  static const Color acikArkaPlan = Color(0xFFF6F8F7);
  static const Color acikKart = Color(0xFFFFFFFF);
  static const Color acikKenarlik = Color(0xFFE2E8E5);
  static const Color acikKartKenarlik = Color(0xFFE6ECE9);

  // Koyu tema yüzey ve kenarlık renkleri
  static const Color koyuArkaPlan = Color(0xFF101715);
  static const Color koyuKart = Color(0xFF18221F);
  static const Color koyuKenarlik = Color(0xFF283530);

  // İlerleme halkası sabit eşik değerleri
  static const double halkaEsikDusuk = 0.50;
  static const double halkaEsikOrta = 0.75;
  static const double halkaEsikSinir = 1.00;
  static const double halkaEsikAsim = 1.25;

  // İlerleme halkası merkezi renk sabitleri
  static const Color halkaYesil = Color(0xFF1E8A5E);
  static const Color halkaAcikYesil = Color(0xFF8BC34A);
  static const Color halkaSariTuruncu = Color(0xFFF5A623);
  static const Color halkaTuruncuKirmizi = Color(0xFFF26B3A);
  static const Color halkaKirmizi = Color(0xFFD93636);

  // Boş halka arka izi ve ortalamasız nötr renk sabitleri
  static const Color halkaArkaIzAcik = Color(0xFFE0E5E3);
  static const Color halkaArkaIzKoyu = Color(0xFF2B3531);
  static const Color halkaNotrGriYesil = Color(0xFF7D918A);

  static SayacHalkaDurumu sayacHalkaDurumuGetir({
    required int bugunIcilen,
    required double ortalama,
    required bool karanlik,
  }) {
    if (ortalama <= 0) {
      return SayacHalkaDurumu(
        halkaRengi: halkaNotrGriYesil,
        metinRengi: karanlik ? Colors.white70 : const Color(0xFF4A5854),
        mesaj: bugunIcilen == 0
            ? 'Bugün henüz hiç içmedin, harika!'
            : 'Bugün $bugunIcilen dal içtin',
      );
    }

    if (bugunIcilen == 0) {
      return const SayacHalkaDurumu(
        halkaRengi: halkaYesil,
        metinRengi: halkaYesil,
        mesaj: 'Bugün henüz hiç içmedin, harika!',
      );
    }

    final double oran = bugunIcilen / ortalama;

    if (oran < halkaEsikDusuk) {
      return const SayacHalkaDurumu(
        halkaRengi: halkaYesil,
        metinRengi: halkaYesil,
        mesaj: 'Harika gidiyorsun',
      );
    }
    if (oran < halkaEsikOrta) {
      return SayacHalkaDurumu(
        halkaRengi: halkaAcikYesil,
        metinRengi: karanlik ? halkaAcikYesil : const Color(0xFF558B2F),
        mesaj: 'Yarıyı geçtin',
      );
    }
    if (oran < halkaEsikSinir) {
      return SayacHalkaDurumu(
        halkaRengi: halkaSariTuruncu,
        metinRengi: karanlik ? halkaSariTuruncu : const Color(0xFFC77C02),
        mesaj: 'Ortalamana yaklaşıyorsun',
      );
    }
    if (oran < halkaEsikAsim) {
      return const SayacHalkaDurumu(
        halkaRengi: halkaTuruncuKirmizi,
        metinRengi: halkaTuruncuKirmizi,
        mesaj: 'Ortalamanı aştın',
      );
    }
    return const SayacHalkaDurumu(
      halkaRengi: halkaKirmizi,
      metinRengi: halkaKirmizi,
      mesaj: 'Bugün ortalamanın çok üstündesin',
    );
  }

  static TextStyle baslikStili(bool karanlik, {double boyut = 16}) {
    return TextStyle(
      fontSize: boyut,
      fontWeight: FontWeight.w700,
      color: karanlik ? Colors.white : const Color(0xFF1C2522),
    );
  }

  static TextStyle aciklamaStili(bool karanlik, {double boyut = 13}) {
    return TextStyle(
      fontSize: boyut,
      fontWeight: FontWeight.w500,
      color: karanlik ? Colors.white60 : const Color(0xFF64736E),
    );
  }

  static TextStyle vurguStili(bool karanlik, {double boyut = 14}) {
    return TextStyle(
      fontSize: boyut,
      fontWeight: FontWeight.w700,
      color: karanlik ? parlakYesil : ormanYesili,
    );
  }

  static ThemeData acikTema() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: acikArkaPlan,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ormanYesili,
        brightness: Brightness.light,
      ),
      cardColor: acikKart,
      dividerColor: acikKenarlik,
    );
  }

  static ThemeData koyuTema() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: koyuArkaPlan,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ormanYesili,
        brightness: Brightness.dark,
      ),
      cardColor: koyuKart,
      dividerColor: koyuKenarlik,
    );
  }
}