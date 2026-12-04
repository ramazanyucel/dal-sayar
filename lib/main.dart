import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/tasarruf_modelleri.dart';
import 'screens/tasarruf_sekmesi.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GunlukSigaraTakibiApp());
}

const List<String> _varsayilanNedenListesi = [
  'Kahve / Çay',
  'Yemek Sonrası',
  'Sosyal Ortam',
  'Stres / Gerginlik',
  'Can Sıkıntısı',
  'Yolculuk / Trafik',
  'İş Arası / Mola',
  'Uyanınca / Uyumadan Önce',
  'Alkol',
  'Nikotin İsteği',
  'Diğer / Farkında Değildim',
];

const Map<String, String> _varsayilanNedenEmojileri = {
  'Kahve / Çay': '☕',
  'Yemek Sonrası': '🍽️',
  'Sosyal Ortam': '👥',
  'Stres / Gerginlik': '😤',
  'Can Sıkıntısı': '😐',
  'Yolculuk / Trafik': '🚗',
  'İş Arası / Mola': '💼',
  'Uyanınca / Uyumadan Önce': '🌅',
  'Alkol': '🍻',
  'Nikotin İsteği': '⚡',
  'Diğer / Farkında Değildim': '🤷',
};

const Map<String, String> _varsayilanNedenAciklamalari = {
  'Kahve / Çay': 'Sıcak içecek eşliğinde gelen klasik alışkanlık.',
  'Yemek Sonrası': 'Öğünlerin ardından oluşan sindirim ve keyif rutini.',
  'Sosyal Ortam':
      'Arkadaş sohbetleri, buluşmalar ve çevredeki içicilerin etkisi.',
  'Stres / Gerginlik': 'Baskı, öfke ve kaygı anlarında rahatlama arayışı.',
  'Can Sıkıntısı': 'Yapacak bir şey olmadığında boşluğu doldurma refleksi.',
  'Yolculuk / Trafik':
      'Direksiyon başında ya da yolda geçen zamanın getirdiği alışkanlık.',
  'İş Arası / Mola':
      'Çalışma temposundan kısa süreliğine uzaklaşma bahanesi.',
  'Uyanınca / Uyumadan Önce':
      'Günün ilk ve son sigarası, rutinin başlangıcı ve bitişi.',
  'Alkol': 'Alkol yanında içme ve sigarayı tetikleyen gece ortamları.',
  'Nikotin İsteği': 'Fiziksel çekme hissi ve yoksunluk krizi.',
  'Diğer / Farkında Değildim': 'Otomatik, düşünmeden içilen sigaralar.',
};

const Set<String> _eskiVarsayilanNedenler = {
  'Stres',
  'Kahve / Çay',
  'Yemek Sonrası',
  'Sosyal Ortam',
  'Alışkanlık',
  'Sıkıntı',
  'Mola',
};

const Map<String, String> _eskiNedenDonusumu = {
  'Stres': 'Stres / Gerginlik',
  'Alışkanlık': 'Diğer / Farkında Değildim',
  'Sıkıntı': 'Can Sıkıntısı',
  'Mola': 'İş Arası / Mola',
};

Widget _kayitIkonuOlustur(String neden) {
  final String temiz = neden.trim();
  final String? emoji = _varsayilanNedenEmojileri[temiz];
  if (emoji != null) {
    return SizedBox(
      width: 26,
      child: Center(
        child: Text(
          emoji,
          style: const TextStyle(fontSize: 19),
        ),
      ),
    );
  }
  return const SizedBox(
    width: 26,
    child: Icon(
      Icons.smoking_rooms_rounded,
      size: 20,
      color: AppTheme.vurguTuruncu,
    ),
  );
}

class _EsnekOlmayanScrollBehavior extends MaterialScrollBehavior {
  const _EsnekOlmayanScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class GunlukSigaraTakibiApp extends StatefulWidget {
  const GunlukSigaraTakibiApp({super.key});

  @override
  State<GunlukSigaraTakibiApp> createState() => _GunlukSigaraTakibiAppState();
}

class _GunlukSigaraTakibiAppState extends State<GunlukSigaraTakibiApp> {
  bool _karanlikMod = false;

  @override
  void initState() {
    super.initState();
    _temayiYukle();
  }

  Future<void> _temayiYukle() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _karanlikMod = prefs.getBool('karanlik_mod') ?? false;
    });
  }

  Future<void> _temaDegistir() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool yeniDeger = !_karanlikMod;
    await prefs.setBool('karanlik_mod', yeniDeger);
    if (!mounted) return;
    setState(() {
      _karanlikMod = yeniDeger;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Günlük Sigara Takibi',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _EsnekOlmayanScrollBehavior(),
      theme: AppTheme.acikTema(),
      darkTheme: AppTheme.koyuTema(),
      themeMode: _karanlikMod ? ThemeMode.dark : ThemeMode.light,
      home: AnaEkran(
        karanlikMod: _karanlikMod,
        onTemaDegistir: _temaDegistir,
      ),
    );
  }
}

class AnaEkran extends StatefulWidget {
  final bool karanlikMod;
  final VoidCallback onTemaDegistir;

  const AnaEkran({
    super.key,
    required this.karanlikMod,
    required this.onTemaDegistir,
  });

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  // 0: Takvim, 1: Nedenler, 2: Sayaç (ORTADA - VARSAYILAN), 3: İstatistikler, 4: Tasarruf
  int _seciliSekme = 2;

  List<SigaraKaydi> _kayitlar = [];
  List<String> _nedenListesi = [..._varsayilanNedenListesi];
  TasarrufAyarlari _tasarrufAyarlari = TasarrufAyarlari.varsayilan();
  List<TasarrufHedefi> _hedefler = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String? kayitlarJson = prefs.getString('sigara_kayitlari');
    final List<String>? kayitliNedenler = prefs.getStringList('neden_listesi');
    final bool v2Guncellendi = prefs.getBool('nedenler_v2_guncellendi') ?? false;
    final String? ayarlarJson = prefs.getString('tasarruf_ayarlari');
    final String? hedeflerJson = prefs.getString('tasarruf_hedefleri');

    List<SigaraKaydi> yuklenenKayitlar = [];
    if (kayitlarJson != null) {
      final List<dynamic> liste = jsonDecode(kayitlarJson) as List<dynamic>;
      yuklenenKayitlar = liste
          .map((e) => SigaraKaydi.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    List<String> yuklenenNedenler = [..._varsayilanNedenListesi];
    if (!v2Guncellendi) {
      final List<String> ozelNedenler = (kayitliNedenler ?? [])
          .where(
            (n) =>
                !_eskiVarsayilanNedenler.contains(n) &&
                !_varsayilanNedenListesi.contains(n),
          )
          .toList();
      yuklenenNedenler = [..._varsayilanNedenListesi, ...ozelNedenler];

      if (yuklenenKayitlar.isNotEmpty) {
        yuklenenKayitlar = yuklenenKayitlar.map((k) {
          final String? yeniAd = _eskiNedenDonusumu[k.neden.trim()];
          if (yeniAd != null) {
            return SigaraKaydi(
              id: k.id,
              tarih: k.tarih,
              neden: yeniAd,
              not: k.not,
            );
          }
          return k;
        }).toList();
        await prefs.setString(
          'sigara_kayitlari',
          jsonEncode(yuklenenKayitlar.map((e) => e.toJson()).toList()),
        );
      }

      await prefs.setStringList('neden_listesi', yuklenenNedenler);
      await prefs.setBool('nedenler_v2_guncellendi', true);
    } else if (kayitliNedenler != null && kayitliNedenler.isNotEmpty) {
      yuklenenNedenler = kayitliNedenler;
    }

    if (!mounted) return;
    setState(() {
      _kayitlar = yuklenenKayitlar;
      _nedenListesi = yuklenenNedenler;
      if (ayarlarJson != null) {
        _tasarrufAyarlari = TasarrufAyarlari.fromJson(
          jsonDecode(ayarlarJson) as Map<String, dynamic>,
        );
      }
      if (hedeflerJson != null) {
        final List<dynamic> liste = jsonDecode(hedeflerJson) as List<dynamic>;
        _hedefler = liste
            .map((e) => TasarrufHedefi.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      _yukleniyor = false;
    });
  }

  Future<void> _kayitlariKaydet(List<SigaraKaydi> yeniListe) async {
    setState(() => _kayitlar = yeniListe);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'sigara_kayitlari',
      jsonEncode(yeniListe.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _nedenleriKaydet(List<String> yeniNedenler) async {
    setState(() => _nedenListesi = yeniNedenler);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('neden_listesi', yeniNedenler);
  }

  Future<void> _tasarrufAyarlariniKaydet(TasarrufAyarlari yeniAyarlar) async {
    setState(() => _tasarrufAyarlari = yeniAyarlar);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'tasarruf_ayarlari',
      jsonEncode(yeniAyarlar.toJson()),
    );
  }

  Future<void> _hedefleriKaydet(List<TasarrufHedefi> yeniHedefler) async {
    setState(() => _hedefler = yeniHedefler);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'tasarruf_hedefleri',
      jsonEncode(yeniHedefler.map((e) => e.toJson()).toList()),
    );
  }

  void _sigaraEkle({required DateTime tarih, required String neden, String? not}) {
    if (tarih.isAfter(DateTime.now())) return;
    final SigaraKaydi yeni = SigaraKaydi(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      tarih: tarih,
      neden: neden,
      not: not,
    );
    final List<SigaraKaydi> guncel = [yeni, ..._kayitlar]
      ..sort((a, b) => b.tarih.compareTo(a.tarih));
    _kayitlariKaydet(guncel);
  }

  void _sigaraSil(String id) {
    final List<SigaraKaydi> guncel =
        _kayitlar.where((k) => k.id != id).toList();
    _kayitlariKaydet(guncel);
  }

  void _nedenSil(String silinenNeden) {
    final List<String> guncelNedenler =
        _nedenListesi.where((n) => n != silinenNeden).toList();
    _nedenleriKaydet(guncelNedenler);

    final bool kayitDegisti =
        _kayitlar.any((k) => k.neden.trim() == silinenNeden);
    if (kayitDegisti) {
      final List<SigaraKaydi> guncelKayitlar = _kayitlar.map((k) {
        if (k.neden.trim() == silinenNeden) {
          return SigaraKaydi(
            id: k.id,
            tarih: k.tarih,
            neden: '',
            not: k.not,
          );
        }
        return k;
      }).toList();
      _kayitlariKaydet(guncelKayitlar);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_yukleniyor) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.ormanYesili),
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: _seciliSekme,
        children: [
          // 0: Takvim
          TakvimSekmesi(
            kayitlar: _kayitlar,
            nedenListesi: _nedenListesi,
            onSigaraEkle: _sigaraEkle,
            onSigaraSil: _sigaraSil,
          ),
          // 1: Nedenler
          NedenlerSekmesi(
            kayitlar: _kayitlar,
            nedenListesi: _nedenListesi,
            onNedenEkle: (yeniNeden) {
              if (!_nedenListesi.contains(yeniNeden)) {
                _nedenleriKaydet([..._nedenListesi, yeniNeden]);
              }
            },
            onNedenSil: _nedenSil,
          ),
          // 2: Sayaç (ORTADA - VARSAYILAN)
          SayacSekmesi(
            kayitlar: _kayitlar,
            nedenListesi: _nedenListesi,
            ayarlar: _tasarrufAyarlari,
            karanlikMod: widget.karanlikMod,
            onTemaDegistir: widget.onTemaDegistir,
            onTasarrufSekmesineGit: () {
              setState(() => _seciliSekme = 4);
            },
            onSigaraEkle: _sigaraEkle,
            onSonKaydiGeriAl: () {
              if (_kayitlar.isNotEmpty) {
                _sigaraSil(_kayitlar.first.id);
              }
            },
          ),
          // 3: İstatistikler
          IstatistiklerSekmesi(
            kayitlar: _kayitlar,
            ayarlar: _tasarrufAyarlari,
          ),
          // 4: Tasarruf
          TasarrufSekmesi(
            ayarlar: _tasarrufAyarlari,
            kayitlar: _kayitlar,
            hedefler: _hedefler,
            onAyarlarGuncellendi: _tasarrufAyarlariniKaydet,
            onHedeflerGuncellendi: _hedefleriKaydet,
          ),
        ],
      ),
      bottomNavigationBar: _OzelAltMenu(
        seciliIndeks: _seciliSekme,
        karanlik: widget.karanlikMod,
        onSekmeSecildi: (indeks) {
          setState(() => _seciliSekme = indeks);
        },
      ),
    );
  }
}

class _OzelAltMenu extends StatelessWidget {
  final int seciliIndeks;
  final bool karanlik;
  final ValueChanged<int> onSekmeSecildi;

  const _OzelAltMenu({
    required this.seciliIndeks,
    required this.karanlik,
    required this.onSekmeSecildi,
  });

  @override
  Widget build(BuildContext context) {
    final Color arkaPlan = karanlik ? AppTheme.koyuKart : Colors.white;
    final Color kenarlik =
        karanlik ? AppTheme.koyuKenarlik : AppTheme.acikKartKenarlik;

    return Container(
      decoration: BoxDecoration(
        color: arkaPlan,
        border: Border(top: BorderSide(color: kenarlik, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: karanlik ? 0.28 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _standartSekme(
                      indeks: 0,
                      etiket: 'Takvim',
                      ikon: Icons.calendar_today_outlined,
                      aktifIkon: Icons.calendar_today_rounded,
                    ),
                  ),
                  Expanded(
                    child: _standartSekme(
                      indeks: 1,
                      etiket: 'Nedenler',
                      ikon: Icons.psychology_outlined,
                      aktifIkon: Icons.psychology_rounded,
                    ),
                  ),
                  const SizedBox(width: 76),
                  Expanded(
                    child: _standartSekme(
                      indeks: 3,
                      etiket: 'İstatistikler',
                      ikon: Icons.bar_chart_outlined,
                      aktifIkon: Icons.bar_chart_rounded,
                    ),
                  ),
                  Expanded(
                    child: _standartSekme(
                      indeks: 4,
                      etiket: 'Tasarruf',
                      ikon: Icons.account_balance_wallet_outlined,
                      aktifIkon: Icons.account_balance_wallet_rounded,
                    ),
                  ),
                ],
              ),
              Positioned(
                top: -22,
                child: GestureDetector(
                  onTap: () => onSekmeSecildi(2),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          color: AppTheme.ormanYesili,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: arkaPlan,
                            width: 3.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.ormanYesili.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.timer_outlined,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Sayaç',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: seciliIndeks == 2
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: seciliIndeks == 2
                              ? (karanlik
                                  ? AppTheme.parlakYesil
                                  : AppTheme.ormanYesili)
                              : (karanlik ? Colors.white60 : Colors.black54),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _standartSekme({
    required int indeks,
    required String etiket,
    required IconData ikon,
    required IconData aktifIkon,
  }) {
    final bool aktif = seciliIndeks == indeks;
    final Color aktifRenk =
        karanlik ? AppTheme.parlakYesil : AppTheme.ormanYesili;
    final Color pasifRenk = karanlik ? Colors.white54 : Colors.black54;

    return InkWell(
      onTap: () => onSekmeSecildi(indeks),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: aktif ? 24 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: aktif ? aktifRenk : Colors.transparent,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Icon(
            aktif ? aktifIkon : ikon,
            size: 22,
            color: aktif ? aktifRenk : pasifRenk,
          ),
          const SizedBox(height: 3),
          Text(
            etiket,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
              color: aktif ? aktifRenk : pasifRenk,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 0. TAKVİM SEKMESİ
// ============================================================================
class TakvimSekmesi extends StatefulWidget {
  final List<SigaraKaydi> kayitlar;
  final List<String> nedenListesi;
  final void Function({required DateTime tarih, required String neden, String? not})
      onSigaraEkle;
  final ValueChanged<String> onSigaraSil;

  const TakvimSekmesi({
    super.key,
    required this.kayitlar,
    required this.nedenListesi,
    required this.onSigaraEkle,
    required this.onSigaraSil,
  });

  @override
  State<TakvimSekmesi> createState() => _TakvimSekmesiState();
}

class _TakvimSekmesiState extends State<TakvimSekmesi> {
  DateTime _goruntulenenAy = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _seciliGun = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  bool _ayniGun(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _gelecekGunMu(DateTime gun) {
    final DateTime simdi = DateTime.now();
    final DateTime bugun = DateTime(simdi.year, simdi.month, simdi.day);
    final DateTime hedef = DateTime(gun.year, gun.month, gun.day);
    return hedef.isAfter(bugun);
  }

  void _gelecekTarihUyarisiGoster(BuildContext context, String mesaj) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 90),
        backgroundColor: AppTheme.vurguKirmizi,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.white,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                mesaj,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _gunSayisi(DateTime gun) {
    return widget.kayitlar.where((k) => _ayniGun(k.tarih, gun)).length;
  }

  Future<void> _takvimKayitEklePenceresi(
    BuildContext context,
    bool karanlik,
  ) async {
    if (_gelecekGunMu(_seciliGun)) {
      _gelecekTarihUyarisiGoster(
        context,
        'Gelecek tarihe sigara kaydı eklenemez.',
      );
      return;
    }

    TimeOfDay seciliSaat = TimeOfDay.now();
    String seciliNeden = '';
    String? saatHatasi;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final String saatMetni =
                '${seciliSaat.hour.toString().padLeft(2, '0')}:${seciliSaat.minute.toString().padLeft(2, '0')}';

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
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
                    Text(
                      'Kayıt Ekle • ${TurkceBicim.kisaTarih(_seciliGun)}',
                      style: AppTheme.baslikStili(karanlik, boyut: 17),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Saat Bilgisi',
                      style: AppTheme.aciklamaStili(karanlik, boyut: 12.5),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final TimeOfDay? secilen = await showTimePicker(
                          context: ctx,
                          initialTime: seciliSaat,
                          builder: (context, child) {
                            return MediaQuery(
                              data: MediaQuery.of(context).copyWith(
                                alwaysUse24HourFormat: true,
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (secilen != null) {
                          setModalState(() {
                            seciliSaat = secilen;
                            saatHatasi = null;
                          });
                        }
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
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
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 20,
                              color: karanlik
                                  ? AppTheme.parlakYesil
                                  : AppTheme.ormanYesili,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              saatMetni,
                              style: AppTheme.baslikStili(karanlik, boyut: 17),
                            ),
                            const Spacer(),
                            Text(
                              'Saat Seç',
                              style: AppTheme.vurguStili(karanlik, boyut: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (saatHatasi != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 16,
                            color: AppTheme.vurguKirmizi,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              saatHatasi!,
                              style: const TextStyle(
                                color: AppTheme.vurguKirmizi,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      'Neden (İsteğe bağlı)',
                      style: AppTheme.aciklamaStili(karanlik, boyut: 12.5),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Belirtilmedi'),
                          selected: seciliNeden.isEmpty,
                          selectedColor: AppTheme.ormanYesili,
                          labelStyle: TextStyle(
                            color: seciliNeden.isEmpty
                                ? Colors.white
                                : (karanlik ? Colors.white70 : Colors.black87),
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                          onSelected: (_) {
                            setModalState(() => seciliNeden = '');
                          },
                        ),
                        ...widget.nedenListesi.map((neden) {
                          final bool secili = seciliNeden == neden;
                          final String? emoji =
                              _varsayilanNedenEmojileri[neden];
                          final String etiket =
                              emoji != null ? '$emoji $neden' : neden;

                          return ChoiceChip(
                            label: Text(etiket),
                            selected: secili,
                            selectedColor: AppTheme.ormanYesili,
                            labelStyle: TextStyle(
                              color: secili
                                  ? Colors.white
                                  : (karanlik
                                      ? Colors.white70
                                      : Colors.black87),
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                            onSelected: (_) {
                              setModalState(() => seciliNeden = neden);
                            },
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.ormanYesili,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        final DateTime olusturulanTarih = DateTime(
                          _seciliGun.year,
                          _seciliGun.month,
                          _seciliGun.day,
                          seciliSaat.hour,
                          seciliSaat.minute,
                        );

                        if (olusturulanTarih.isAfter(DateTime.now())) {
                          setModalState(() {
                            saatHatasi =
                                'Gelecek tarih veya saate sigara kaydı eklenemez.';
                          });
                          return;
                        }

                        widget.onSigaraEkle(
                          tarih: olusturulanTarih,
                          neden: seciliNeden,
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text(
                        'Kaydet',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool karanlik = Theme.of(context).brightness == Brightness.dark;
    final int aydakiGunSayisi =
        DateTime(_goruntulenenAy.year, _goruntulenenAy.month + 1, 0).day;
    final int ilkHaftaGunu =
        DateTime(_goruntulenenAy.year, _goruntulenenAy.month, 1).weekday;
    final bool seciliGunGelecek = _gelecekGunMu(_seciliGun);

    final List<SigaraKaydi> seciliGunKayitlari = widget.kayitlar
        .where((k) => _ayniGun(k.tarih, _seciliGun))
        .toList()
      ..sort((a, b) => b.tarih.compareTo(a.tarih));

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
            child: Row(
              children: [
                Text(
                  'Takvim',
                  style: AppTheme.baslikStili(karanlik, boyut: 24),
                ),
                const Spacer(),
                Text(
                  TurkceBicim.ayYil(_goruntulenenAy),
                  style: AppTheme.vurguStili(karanlik, boyut: 15),
                ),
                const SizedBox(width: 10),
                SayfaIpucuButonu(
                  baslik: 'Takvim • Nasıl Kullanılır?',
                  karanlik: karanlik,
                  ipuclari: const [
                    IpucuMaddesi(
                      emoji: '📅',
                      baslik: 'Günlük Yoğunluk Takibi',
                      aciklama:
                          'Takvimdeki günlerin altında yazan sayılar o gün kaç dal sigara içtiğini gösterir.',
                    ),
                    IpucuMaddesi(
                      emoji: '➕',
                      baslik: 'Geçmişe Kayıt Ekleme',
                      aciklama:
                          'Geçmiş bir güne dokunup sağ alttaki "Kayıt Ekle" butonundan saat ve neden seçerek kayıt ekleyebilirsin.',
                    ),
                    IpucuMaddesi(
                      emoji: '🗑️',
                      baslik: 'Hatalı Kayıtları Silme',
                      aciklama:
                          'Seçili günün altındaki listeden çöp kutusu simgesine basarak istediğin kaydı kaldırabilirsin.',
                    ),
                    IpucuMaddesi(
                      emoji: '⏳',
                      baslik: 'Gelecek Tarihler',
                      aciklama:
                          'Henüz gelmemiş ileri tarihli günlere sigara kaydı eklenemez.',
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: karanlik
                            ? AppTheme.koyuKenarlik
                            : AppTheme.acikKenarlik,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _goruntulenenAy = DateTime(
                                    _goruntulenenAy.year,
                                    _goruntulenenAy.month - 1,
                                  );
                                });
                              },
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            Text(
                              TurkceBicim.ayYil(_goruntulenenAy),
                              style: AppTheme.baslikStili(karanlik, boyut: 15),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _goruntulenenAy = DateTime(
                                    _goruntulenenAy.year,
                                    _goruntulenenAy.month + 1,
                                  );
                                });
                              },
                              icon: const Icon(Icons.chevron_right_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz']
                              .map(
                                (g) => Expanded(
                                  child: Center(
                                    child: Text(
                                      g,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 8),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: (ilkHaftaGunu - 1) + aydakiGunSayisi,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                          ),
                          itemBuilder: (_, index) {
                            if (index < ilkHaftaGunu - 1) {
                              return const SizedBox.shrink();
                            }
                            final int gunNo = index - (ilkHaftaGunu - 1) + 1;
                            final DateTime gun = DateTime(
                              _goruntulenenAy.year,
                              _goruntulenenAy.month,
                              gunNo,
                            );
                            final bool secili = _ayniGun(gun, _seciliGun);
                            final bool gelecek = _gelecekGunMu(gun);
                            final int adet = _gunSayisi(gun);

                            return GestureDetector(
                              onTap: () => setState(() => _seciliGun = gun),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: secili
                                      ? AppTheme.ormanYesili
                                      : (adet > 0
                                          ? AppTheme.vurguTuruncu
                                              .withValues(alpha: 0.14)
                                          : Colors.transparent),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: secili
                                        ? AppTheme.ormanYesili
                                        : (karanlik
                                            ? AppTheme.koyuKenarlik
                                            : AppTheme.acikKenarlik),
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '$gunNo',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: secili
                                            ? Colors.white
                                            : gelecek
                                                ? (karanlik
                                                    ? Colors.white30
                                                    : Colors.black26)
                                                : (karanlik
                                                    ? Colors.white
                                                    : Colors.black87),
                                      ),
                                    ),
                                    if (adet > 0)
                                      Text(
                                        '$adet',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: secili
                                              ? AppTheme.parlakYesil
                                              : AppTheme.vurguTuruncu,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${TurkceBicim.kisaTarih(_seciliGun)} (${seciliGunKayitlari.length} dal)',
                        style: AppTheme.baslikStili(karanlik, boyut: 15.5),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            _takvimKayitEklePenceresi(context, karanlik),
                        style: TextButton.styleFrom(
                          foregroundColor: seciliGunGelecek
                              ? (karanlik ? Colors.white38 : Colors.black38)
                              : (karanlik
                                  ? AppTheme.parlakYesil
                                  : AppTheme.ormanYesili),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Kayıt Ekle'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (seciliGunKayitlari.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: karanlik
                              ? AppTheme.koyuKenarlik
                              : AppTheme.acikKenarlik,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          seciliGunGelecek
                              ? 'Gelecek tarih için sigara kaydı eklenemez.'
                              : 'Bu tarihte sigara kaydı bulunmuyor.',
                          style: AppTheme.aciklamaStili(karanlik, boyut: 13),
                        ),
                      ),
                    )
                  else
                    ...seciliGunKayitlari.map((k) {
                      final String temizNeden = k.neden.trim();
                      final String satirMetni = temizNeden.isEmpty
                          ? TurkceBicim.saat(k.tarih)
                          : '${TurkceBicim.saat(k.tarih)} • $temizNeden';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color:
                              karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: karanlik
                                ? AppTheme.koyuKenarlik
                                : AppTheme.acikKenarlik,
                          ),
                        ),
                        child: Row(
                          children: [
                            _kayitIkonuOlustur(temizNeden),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                satirMetni,
                                style: AppTheme.baslikStili(karanlik, boyut: 14),
                              ),
                            ),
                            IconButton(
                              onPressed: () => widget.onSigaraSil(k.id),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: AppTheme.vurguKirmizi,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 1. NEDENLER SEKMESİ
// ============================================================================
class NedenlerSekmesi extends StatelessWidget {
  final List<SigaraKaydi> kayitlar;
  final List<String> nedenListesi;
  final ValueChanged<String> onNedenEkle;
  final ValueChanged<String> onNedenSil;

  const NedenlerSekmesi({
    super.key,
    required this.kayitlar,
    required this.nedenListesi,
    required this.onNedenEkle,
    required this.onNedenSil,
  });

  Future<void> _yeniNedenPenceresi(BuildContext context, bool karanlik) async {
    final TextEditingController ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
        title: Text(
          'Yeni Tetikleyici Neden',
          style: AppTheme.baslikStili(karanlik, boyut: 17),
        ),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'Örn: Spor Sonrası, Telefon Görüşmesi',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.ormanYesili,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final String metin = ctrl.text.trim();
              if (metin.isNotEmpty) {
                onNedenEkle(metin);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  Future<void> _nedenSilOnayi(
    BuildContext context,
    String neden,
    bool karanlik,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
        title: Text(
          'Nedeni Sil',
          style: AppTheme.baslikStili(karanlik, boyut: 17),
        ),
        content: Text(
          '"$neden" nedenini silmek istediğine emin misin? Geçmiş sigara kayıtların silinmez, yalnızca bu neden etiketi kaldırılır.',
          style: AppTheme.aciklamaStili(karanlik, boyut: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.vurguKirmizi,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              onNedenSil(neden);
              Navigator.pop(ctx);
            },
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool karanlik = Theme.of(context).brightness == Brightness.dark;
    final int toplam = kayitlar.length;

    final Map<String, int> dagilim = {
      for (final n in nedenListesi) n: 0,
    };
    for (final k in kayitlar) {
      final String temiz = k.neden.trim();
      if (temiz.isNotEmpty && dagilim.containsKey(temiz)) {
        dagilim[temiz] = (dagilim[temiz] ?? 0) + 1;
      }
    }

    final List<MapEntry<String, int>> sirali = dagilim.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
            child: Row(
              children: [
                Text(
                  'Nedenler',
                  style: AppTheme.baslikStili(karanlik, boyut: 24),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _yeniNedenPenceresi(context, karanlik),
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text('Neden Ekle'),
                ),
                const SizedBox(width: 4),
                SayfaIpucuButonu(
                  baslik: 'Nedenler • Nasıl Kullanılır?',
                  karanlik: karanlik,
                  ipuclari: const [
                    IpucuMaddesi(
                      emoji: '🧠',
                      baslik: 'Tetikleyici Analizi',
                      aciklama:
                          'Sigara kaydederken seçtiğin nedenlerin toplam içim içindeki dal sayısını ve yüzdesini gösterir.',
                    ),
                    IpucuMaddesi(
                      emoji: '📊',
                      baslik: 'Otomatik Sıralama',
                      aciklama:
                          'Seni en çok sigaraya yönlendiren tetikleyici en üstte yer alacak şekilde sıralanır.',
                    ),
                    IpucuMaddesi(
                      emoji: '✍️',
                      baslik: 'Özel Neden Ekleme ve Silme',
                      aciklama:
                          'Sağ üstteki "Neden Ekle" butonuyla kendine özel nedenler oluşturabilir, eklediğin özel nedenleri çöp kutusuyla silebilirsin.',
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: sirali.map((entry) {
                  final double oran =
                      toplam > 0 ? (entry.value / toplam).clamp(0.0, 1.0) : 0.0;
                  final int yuzde = (oran * 100).round();
                  final bool silinebilir =
                      !_varsayilanNedenEmojileri.containsKey(entry.key);
                  final String? aciklama =
                      _varsayilanNedenAciklamalari[entry.key];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: karanlik
                            ? AppTheme.koyuKenarlik
                            : AppTheme.acikKenarlik,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _kayitIkonuOlustur(entry.key),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.key,
                                    style: AppTheme.baslikStili(
                                      karanlik,
                                      boyut: 15,
                                    ),
                                  ),
                                  if (aciklama != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      aciklama,
                                      style: AppTheme.aciklamaStili(
                                        karanlik,
                                        boyut: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${entry.value} dal (%$yuzde)',
                              style: AppTheme.aciklamaStili(karanlik, boyut: 12.5),
                            ),
                            if (silinebilir) ...[
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: () => _nedenSilOnayi(
                                  context,
                                  entry.key,
                                  karanlik,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                child: const Padding(
                                  padding: EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 19,
                                    color: AppTheme.vurguKirmizi,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: oran,
                            minHeight: 7,
                            backgroundColor: karanlik
                                ? AppTheme.koyuKenarlik
                                : AppTheme.acikKenarlik,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              karanlik
                                  ? AppTheme.parlakYesil
                                  : AppTheme.ormanYesili,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 2. SAYAÇ SEKMESİ (ANLAMLI İLERLEME HALKASI + AYRI KARTLARDA KAYDET VE NEDEN SEÇ)
// ============================================================================
class SayacSekmesi extends StatefulWidget {
  final List<SigaraKaydi> kayitlar;
  final List<String> nedenListesi;
  final TasarrufAyarlari ayarlar;
  final bool karanlikMod;
  final VoidCallback onTemaDegistir;
  final VoidCallback onTasarrufSekmesineGit;
  final void Function({required DateTime tarih, required String neden, String? not})
      onSigaraEkle;
  final VoidCallback onSonKaydiGeriAl;

  const SayacSekmesi({
    super.key,
    required this.kayitlar,
    required this.nedenListesi,
    required this.ayarlar,
    required this.karanlikMod,
    required this.onTemaDegistir,
    required this.onTasarrufSekmesineGit,
    required this.onSigaraEkle,
    required this.onSonKaydiGeriAl,
  });

  @override
  State<SayacSekmesi> createState() => _SayacSekmesiState();
}

class _SayacSekmesiState extends State<SayacSekmesi> {
  Timer? _zamanlayici;
  bool _nedenAcik = false;
  String _seciliNeden = '';

  @override
  void initState() {
    super.initState();
    _zamanlayici = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _zamanlayici?.cancel();
    super.dispose();
  }

  String _ortalamaBicimle(double ortalama) {
    if (ortalama % 1 == 0) {
      return ortalama.toInt().toString();
    }
    return ortalama.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final bool karanlik = widget.karanlikMod;
    final DateTime simdi = DateTime.now();

    final int bugunIcilen = widget.kayitlar
        .where(
          (k) =>
              k.tarih.year == simdi.year &&
              k.tarih.month == simdi.month &&
              k.tarih.day == simdi.day,
        )
        .length;

    final Duration sigarasizSure = widget.kayitlar.isNotEmpty
        ? simdi.difference(widget.kayitlar.first.tarih).isNegative
            ? Duration.zero
            : simdi.difference(widget.kayitlar.first.tarih)
        : Duration.zero;

    if (_seciliNeden.isNotEmpty &&
        !widget.nedenListesi.contains(_seciliNeden)) {
      _seciliNeden = '';
    }

    final double ortalama = widget.ayarlar.gunlukOrtalamaDal.toDouble();
    final bool ortalamaTanimli = ortalama > 0;
    final double hedefDolum =
        ortalamaTanimli ? (bugunIcilen / ortalama).clamp(0.0, 1.0) : 0.0;

    final SayacHalkaDurumu halkaDurumu = AppTheme.sayacHalkaDurumuGetir(
      bugunIcilen: bugunIcilen,
      ortalama: ortalama,
      karanlik: karanlik,
    );

    final Color arkaIzRengi =
        karanlik ? AppTheme.halkaArkaIzKoyu : AppTheme.halkaArkaIzAcik;
    final Color vurguRenk =
        karanlik ? AppTheme.parlakYesil : AppTheme.ormanYesili;

    final String? seciliEmoji = _seciliNeden.isNotEmpty
        ? _varsayilanNedenEmojileri[_seciliNeden]
        : null;
    final String seciliEtiket = _seciliNeden.isEmpty
        ? 'İsteğe bağlı'
        : (seciliEmoji != null ? '$seciliEmoji $_seciliNeden' : _seciliNeden);
    final String? seciliAciklama = _seciliNeden.isNotEmpty
        ? _varsayilanNedenAciklamalari[_seciliNeden]
        : null;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Günlük Sigara Takibi',
                    style: AppTheme.baslikStili(karanlik, boyut: 21),
                  ),
                ),
                IconButton(
                  onPressed: widget.onTemaDegistir,
                  tooltip: karanlik ? 'Açık Tema' : 'Koyu Tema',
                  icon: Icon(
                    karanlik ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    color: karanlik ? AppTheme.parlakYesil : AppTheme.ormanYesili,
                  ),
                ),
                const SizedBox(width: 4),
                SayfaIpucuButonu(
                  baslik: 'Sayaç • Nasıl Kullanılır?',
                  karanlik: karanlik,
                  ipuclari: const [
                    IpucuMaddesi(
                      emoji: '🟢',
                      baslik: 'Akıllı İlerleme Halkası',
                      aciklama:
                          'Günlük ortalama dal sayına yaklaştıkça halkanın rengi yeşilden kırmızıya döner. Ortalamanı Tasarruf sekmesinden girebilirsin.',
                    ),
                    IpucuMaddesi(
                      emoji: '⏱️',
                      baslik: 'Sigarasız Geçen Süre',
                      aciklama:
                          'Son kaydettiğin sigaradan bu yana ne kadar süredir içmediğini canlı olarak takip eder.',
                    ),
                    IpucuMaddesi(
                      emoji: '➕',
                      baslik: 'Hızlı Kayıt ve Geri Alma',
                      aciklama:
                          'Her içtiğin dalda "+1 Sigara Kaydet" butonuna bas. Yanlışlıkla basarsan alttaki "Son Kaydı Geri Al" ile iptal edebilirsin.',
                    ),
                    IpucuMaddesi(
                      emoji: '🧠',
                      baslik: 'Neden Seçimi (İsteğe Bağlı)',
                      aciklama:
                          'Kaydetmeden önce alttaki "Neden Seç" alanından tetikleyicini seçerek alışkanlıklarını analiz edebilirsin.',
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: hedefDolum),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    builder: (context, animasyonluDolum, _) {
                      return TweenAnimationBuilder<Color?>(
                        tween: ColorTween(end: halkaDurumu.halkaRengi),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                        builder: (context, animasyonluHalkaRengi, _) {
                          final Color aktifHalkaRengi =
                              animasyonluHalkaRengi ?? halkaDurumu.halkaRengi;

                          return TweenAnimationBuilder<Color?>(
                            tween: ColorTween(end: halkaDurumu.metinRengi),
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOut,
                            builder: (context, animasyonluMetinRengi, _) {
                              final Color aktifMetinRengi =
                                  animasyonluMetinRengi ??
                                      halkaDurumu.metinRengi;

                              return Column(
                                children: [
                                  SizedBox(
                                    width: 236,
                                    height: 236,
                                    child: CustomPaint(
                                      foregroundPainter: _SayacHalkaPainter(
                                        dolumOrani: animasyonluDolum,
                                        aktifRenk: aktifHalkaRengi,
                                        arkaIzRengi: arkaIzRengi,
                                        kalinlik: 11,
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: karanlik
                                              ? AppTheme.koyuKart
                                              : Colors.white,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: aktifHalkaRengi.withValues(
                                                alpha: karanlik ? 0.24 : 0.16,
                                              ),
                                              blurRadius: 28,
                                              spreadRadius: 4,
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              width: 44,
                                              height: 44,
                                              decoration: BoxDecoration(
                                                color: aktifHalkaRengi
                                                    .withValues(alpha: 0.14),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                Icons.smoke_free_rounded,
                                                color: aktifMetinRengi,
                                                size: 22,
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              'Bugün içilen sigara:',
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: karanlik
                                                    ? Colors.white70
                                                    : const Color(0xFF2D3734),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '$bugunIcilen',
                                              style: TextStyle(
                                                fontSize: 48,
                                                height: 1.1,
                                                fontWeight: FontWeight.w800,
                                                color: aktifMetinRengi,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: aktifHalkaRengi
                                                    .withValues(alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                ortalamaTanimli
                                                    ? '$bugunIcilen / ${_ortalamaBicimle(ortalama)} dal'
                                                    : 'DAL',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.6,
                                                  color: aktifMetinRengi,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    halkaDurumu.mesaj,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: aktifMetinRengi,
                                    ),
                                  ),
                                  if (!ortalamaTanimli) ...[
                                    const SizedBox(height: 8),
                                    InkWell(
                                      onTap: widget.onTasarrufSekmesineGit,
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 7,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.halkaNotrGriYesil
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: AppTheme.halkaNotrGriYesil
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                'Halkanın çalışması için Tasarruf sekmesinden günlük ortalamanı gir',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: karanlik
                                                      ? Colors.white70
                                                      : const Color(0xFF3E4E49),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              size: 12,
                                              color: karanlik
                                                  ? Colors.white70
                                                  : const Color(0xFF3E4E49),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: karanlik
                            ? AppTheme.koyuKenarlik
                            : AppTheme.acikKenarlik,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 18,
                          color: vurguRenk,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Son sigaradan beri: ${widget.kayitlar.isEmpty ? '00:00:00' : TurkceBicim.sureFormatla(sigarasizSure)}',
                          style: AppTheme.baslikStili(karanlik, boyut: 13.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  // 1. KART: +1 Sigara Kaydet (Sabit konumda)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: karanlik
                            ? AppTheme.koyuKenarlik
                            : AppTheme.acikKenarlik,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            widget.onSigaraEkle(
                              tarih: DateTime.now(),
                              neden: _seciliNeden,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.ormanYesili,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          label: const Text(
                            '+1 Sigara Kaydet',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15.5,
                            ),
                          ),
                        ),
                        if (bugunIcilen > 0) ...[
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: widget.onSonKaydiGeriAl,
                            icon: const Icon(
                              Icons.undo_rounded,
                              size: 17,
                              color: AppTheme.vurguKirmizi,
                            ),
                            label: const Text(
                              'Son Kaydı Geri Al',
                              style: TextStyle(
                                color: AppTheme.vurguKirmizi,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // 2. KART: Neden Seç (Altta ayrı kartta açılır, üstteki butonu kaydırmaz)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: karanlik
                            ? AppTheme.koyuKenarlik
                            : AppTheme.acikKenarlik,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() => _nedenAcik = !_nedenAcik);
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: karanlik
                                  ? AppTheme.koyuArkaPlan
                                  : AppTheme.acikArkaPlan,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _seciliNeden.isNotEmpty
                                    ? AppTheme.ormanYesili
                                    : (karanlik
                                        ? AppTheme.koyuKenarlik
                                        : AppTheme.acikKenarlik),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.psychology_outlined,
                                  size: 20,
                                  color: vurguRenk,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Neden Seç',
                                  style: AppTheme.baslikStili(
                                    karanlik,
                                    boyut: 14.5,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    seciliEtiket,
                                    textAlign: TextAlign.end,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: _seciliNeden.isEmpty
                                        ? AppTheme.aciklamaStili(
                                            karanlik,
                                            boyut: 12.5,
                                          )
                                        : AppTheme.vurguStili(
                                            karanlik,
                                            boyut: 13,
                                          ),
                                  ),
                                ),
                                if (_seciliNeden.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: () {
                                      setState(() => _seciliNeden = '');
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(2),
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 17,
                                        color: karanlik
                                            ? Colors.white60
                                            : Colors.black54,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(width: 4),
                                Icon(
                                  _nedenAcik
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  size: 22,
                                  color: karanlik
                                      ? Colors.white70
                                      : Colors.black54,
                                ),
                              ],
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          child: _nedenAcik
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          ChoiceChip(
                                            label: const Text('Belirtilmedi'),
                                            selected: _seciliNeden.isEmpty,
                                            selectedColor: AppTheme.ormanYesili,
                                            labelStyle: TextStyle(
                                              color: _seciliNeden.isEmpty
                                                  ? Colors.white
                                                  : (karanlik
                                                      ? Colors.white70
                                                      : Colors.black87),
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12.5,
                                            ),
                                            onSelected: (_) {
                                              setState(() {
                                                _seciliNeden = '';
                                              });
                                            },
                                          ),
                                          ...widget.nedenListesi.map((neden) {
                                            final bool secili =
                                                _seciliNeden == neden;
                                            final String? emoji =
                                                _varsayilanNedenEmojileri[
                                                    neden];
                                            final String etiket = emoji != null
                                                ? '$emoji $neden'
                                                : neden;

                                            return ChoiceChip(
                                              label: Text(etiket),
                                              selected: secili,
                                              selectedColor:
                                                  AppTheme.ormanYesili,
                                              labelStyle: TextStyle(
                                                color: secili
                                                    ? Colors.white
                                                    : (karanlik
                                                        ? Colors.white70
                                                        : Colors.black87),
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12.5,
                                              ),
                                              onSelected: (_) {
                                                setState(() {
                                                  _seciliNeden =
                                                      secili ? '' : neden;
                                                });
                                              },
                                            );
                                          }),
                                        ],
                                      ),
                                      if (seciliAciklama != null) ...[
                                        const SizedBox(height: 10),
                                        Text(
                                          seciliAciklama,
                                          style: AppTheme.aciklamaStili(
                                            karanlik,
                                            boyut: 12,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SayacHalkaPainter extends CustomPainter {
  final double dolumOrani;
  final Color aktifRenk;
  final Color arkaIzRengi;
  final double kalinlik;

  const _SayacHalkaPainter({
    required this.dolumOrani,
    required this.aktifRenk,
    required this.arkaIzRengi,
    required this.kalinlik,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset merkez = Offset(size.width / 2, size.height / 2);
    final double yaricap = (size.width - kalinlik) / 2;

    final Paint arkaIzBoya = Paint()
      ..color = arkaIzRengi
      ..style = PaintingStyle.stroke
      ..strokeWidth = kalinlik;

    canvas.drawCircle(merkez, yaricap, arkaIzBoya);

    final double sinirliOran = dolumOrani.clamp(0.0, 1.0);
    if (sinirliOran > 0) {
      final Paint dolumBoya = Paint()
        ..color = aktifRenk
        ..style = PaintingStyle.stroke
        ..strokeWidth = kalinlik
        ..strokeCap = StrokeCap.round;

      final Rect alan = Rect.fromCircle(center: merkez, radius: yaricap);
      canvas.drawArc(
        alan,
        -math.pi / 2,
        2 * math.pi * sinirliOran,
        false,
        dolumBoya,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SayacHalkaPainter oldDelegate) {
    return oldDelegate.dolumOrani != dolumOrani ||
        oldDelegate.aktifRenk != aktifRenk ||
        oldDelegate.arkaIzRengi != arkaIzRengi ||
        oldDelegate.kalinlik != kalinlik;
  }
}

// ============================================================================
// 3. İSTATİSTİKLER SEKMESİ
// ============================================================================
class _ZamanAraligiVerisi {
  final String baslik;
  final String aralik;
  final IconData ikon;
  final int adet;

  const _ZamanAraligiVerisi({
    required this.baslik,
    required this.aralik,
    required this.ikon,
    required this.adet,
  });
}

class _GunlukSigaraVerisi {
  final String etiket;
  final int adet;

  const _GunlukSigaraVerisi({
    required this.etiket,
    required this.adet,
  });
}

class _SonYediGunCizgiGrafikPainter extends CustomPainter {
  final List<_GunlukSigaraVerisi> veriler;
  final Color anaRenk;
  final Color kartArkaPlan;
  final bool karanlik;

  const _SonYediGunCizgiGrafikPainter({
    required this.veriler,
    required this.anaRenk,
    required this.kartArkaPlan,
    required this.karanlik,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (veriler.isEmpty) return;

    const double solBosluk = 26.0;
    const double sagBosluk = 14.0;
    const double ustBosluk = 22.0;
    const double altBosluk = 24.0;

    final double grafikGenislik = size.width - solBosluk - sagBosluk;
    final double grafikYukseklik = size.height - ustBosluk - altBosluk;
    if (grafikGenislik <= 0 || grafikYukseklik <= 0) return;

    final int hamMax = veriler.fold<int>(
      0,
      (enBuyuk, item) => item.adet > enBuyuk ? item.adet : enBuyuk,
    );
    final int ustSinir = hamMax <= 4 ? 4 : ((hamMax + 1) ~/ 2) * 2;

    final Paint izgaraBoya = Paint()
      ..color = karanlik
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.black.withValues(alpha: 0.07)
      ..strokeWidth = 1;

    final TextStyle eksenStili = TextStyle(
      fontSize: 10.5,
      fontWeight: FontWeight.w600,
      color: karanlik ? Colors.white54 : const Color(0xFF64736E),
    );

    final List<int> referansDegerler = [0, ustSinir ~/ 2, ustSinir];
    for (final int deger in referansDegerler) {
      final double oran = deger / ustSinir;
      final double y = ustBosluk + grafikYukseklik * (1 - oran);

      canvas.drawLine(
        Offset(solBosluk, y),
        Offset(size.width - sagBosluk, y),
        izgaraBoya,
      );

      final TextPainter tpY = TextPainter(
        text: TextSpan(text: '$deger', style: eksenStili),
        textDirection: TextDirection.ltr,
      )..layout();

      tpY.paint(
        canvas,
        Offset(solBosluk - 6 - tpY.width, y - tpY.height / 2),
      );
    }

    final double adimX =
        veriler.length > 1 ? grafikGenislik / (veriler.length - 1) : 0;

    final List<Offset> noktalar = [];
    for (int i = 0; i < veriler.length; i++) {
      final double x = solBosluk + adimX * i;
      final double oran = (veriler[i].adet / ustSinir).clamp(0.0, 1.0);
      final double y = ustBosluk + grafikYukseklik * (1 - oran);
      noktalar.add(Offset(x, y));
    }

    final Path alanYolu = Path()
      ..moveTo(noktalar.first.dx, ustBosluk + grafikYukseklik);
    for (final Offset p in noktalar) {
      alanYolu.lineTo(p.dx, p.dy);
    }
    alanYolu
      ..lineTo(noktalar.last.dx, ustBosluk + grafikYukseklik)
      ..close();

    final Paint alanBoya = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          anaRenk.withValues(alpha: karanlik ? 0.28 : 0.20),
          anaRenk.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromLTWH(solBosluk, ustBosluk, grafikGenislik, grafikYukseklik),
      );

    canvas.drawPath(alanYolu, alanBoya);

    final Path cizgiYolu = Path()
      ..moveTo(noktalar.first.dx, noktalar.first.dy);
    for (int i = 1; i < noktalar.length; i++) {
      cizgiYolu.lineTo(noktalar[i].dx, noktalar[i].dy);
    }

    final Paint cizgiBoya = Paint()
      ..color = anaRenk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(cizgiYolu, cizgiBoya);

    final Paint noktaDolguBoya = Paint()
      ..color = kartArkaPlan
      ..style = PaintingStyle.fill;

    for (int i = 0; i < noktalar.length; i++) {
      final Offset nokta = noktalar[i];
      final bool bugunMu = i == noktalar.length - 1;

      final Paint noktaKenarBoya = Paint()
        ..color = anaRenk
        ..style = PaintingStyle.stroke
        ..strokeWidth = bugunMu ? 2.8 : 2.2;

      final double yaricap = bugunMu ? 5.2 : 4.2;
      canvas.drawCircle(nokta, yaricap, noktaDolguBoya);
      canvas.drawCircle(nokta, yaricap, noktaKenarBoya);

      final TextPainter tpDeger = TextPainter(
        text: TextSpan(
          text: '${veriler[i].adet}',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: bugunMu
                ? anaRenk
                : (karanlik ? Colors.white : const Color(0xFF1C2522)),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final double degerY = math.max(0.0, nokta.dy - tpDeger.height - 6);
      tpDeger.paint(
        canvas,
        Offset(nokta.dx - tpDeger.width / 2, degerY),
      );

      final TextPainter tpGun = TextPainter(
        text: TextSpan(
          text: veriler[i].etiket,
          style: TextStyle(
            fontSize: 11,
            fontWeight: bugunMu ? FontWeight.w800 : FontWeight.w600,
            color: bugunMu
                ? anaRenk
                : (karanlik ? Colors.white60 : const Color(0xFF64736E)),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tpGun.paint(
        canvas,
        Offset(
          nokta.dx - tpGun.width / 2,
          ustBosluk + grafikYukseklik + 7,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SonYediGunCizgiGrafikPainter oldDelegate) {
    if (oldDelegate.anaRenk != anaRenk ||
        oldDelegate.kartArkaPlan != kartArkaPlan ||
        oldDelegate.karanlik != karanlik ||
        oldDelegate.veriler.length != veriler.length) {
      return true;
    }
    for (int i = 0; i < veriler.length; i++) {
      if (oldDelegate.veriler[i].adet != veriler[i].adet ||
          oldDelegate.veriler[i].etiket != veriler[i].etiket) {
        return true;
      }
    }
    return false;
  }
}

class IstatistiklerSekmesi extends StatelessWidget {
  final List<SigaraKaydi> kayitlar;
  final TasarrufAyarlari ayarlar;

  const IstatistiklerSekmesi({
    super.key,
    required this.kayitlar,
    required this.ayarlar,
  });

  @override
  Widget build(BuildContext context) {
    final bool karanlik = Theme.of(context).brightness == Brightness.dark;
    final double dalFiyati = ayarlar.guncelPaketFiyati > 0
        ? dalBasiFiyatHesapla(ayarlar.guncelPaketFiyati)
        : 0.0;
    final double toplamHarcama = kayitlar.length * dalFiyati;

    final Set<String> aktifGunler = kayitlar
        .map((k) => '${k.tarih.year}-${k.tarih.month}-${k.tarih.day}')
        .toSet();
    final double gunlukOrtalama =
        aktifGunler.isNotEmpty ? kayitlar.length / aktifGunler.length : 0.0;

    const List<String> kisaGunAdlari = [
      'Pzt',
      'Sal',
      'Çar',
      'Per',
      'Cum',
      'Cmt',
      'Paz',
    ];
    final DateTime simdi = DateTime.now();
    final DateTime bugun = DateTime(simdi.year, simdi.month, simdi.day);
    final List<_GunlukSigaraVerisi> sonYediGunVerileri = List.generate(7, (i) {
      final DateTime gun = bugun.subtract(Duration(days: 6 - i));
      final int adet = kayitlar
          .where(
            (k) =>
                k.tarih.year == gun.year &&
                k.tarih.month == gun.month &&
                k.tarih.day == gun.day,
          )
          .length;
      final String etiket = i == 6 ? 'Bugün' : kisaGunAdlari[gun.weekday - 1];
      return _GunlukSigaraVerisi(etiket: etiket, adet: adet);
    });

    int sabahAdet = 0; // 06:00 - 11:59
    int ogleAdet = 0;  // 12:00 - 17:59
    int aksamAdet = 0; // 18:00 - 23:59
    int geceAdet = 0;  // 00:00 - 05:59

    for (final k in kayitlar) {
      final int saat = k.tarih.hour;
      if (saat >= 6 && saat < 12) {
        sabahAdet++;
      } else if (saat >= 12 && saat < 18) {
        ogleAdet++;
      } else if (saat >= 18 && saat <= 23) {
        aksamAdet++;
      } else {
        geceAdet++;
      }
    }

    final List<_ZamanAraligiVerisi> zamanAraliklari = [
      _ZamanAraligiVerisi(
        baslik: 'Sabah',
        aralik: '06:00 - 11:59',
        ikon: Icons.wb_twilight_rounded,
        adet: sabahAdet,
      ),
      _ZamanAraligiVerisi(
        baslik: 'Öğle',
        aralik: '12:00 - 17:59',
        ikon: Icons.wb_sunny_outlined,
        adet: ogleAdet,
      ),
      _ZamanAraligiVerisi(
        baslik: 'Akşam',
        aralik: '18:00 - 23:59',
        ikon: Icons.nights_stay_outlined,
        adet: aksamAdet,
      ),
      _ZamanAraligiVerisi(
        baslik: 'Gece',
        aralik: '00:00 - 05:59',
        ikon: Icons.bedtime_outlined,
        adet: geceAdet,
      ),
    ];

    final int toplamKayit = kayitlar.length;
    final int enYuksekAdet = zamanAraliklari.fold<int>(
      0,
      (onceki, item) => item.adet > onceki ? item.adet : onceki,
    );

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
            child: Row(
              children: [
                Text(
                  'İstatistikler',
                  style: AppTheme.baslikStili(karanlik, boyut: 24),
                ),
                const Spacer(),
                SayfaIpucuButonu(
                  baslik: 'İstatistikler • Nasıl Kullanılır?',
                  karanlik: karanlik,
                  ipuclari: const [
                    IpucuMaddesi(
                      emoji: '🚬',
                      baslik: 'Toplam Dal ve Tutar',
                      aciklama:
                          'Bugüne kadar kaydettiğin toplam sigara sayısını ve güncel paket fiyatına göre parasal karşılığını gösterir.',
                    ),
                    IpucuMaddesi(
                      emoji: '📈',
                      baslik: 'Kayıtlı Gün Ortalaması',
                      aciklama:
                          'Kayıt eklediğin aktif günler üzerinden günlük ortalama kaç dal içtiğini hesaplar.',
                    ),
                    IpucuMaddesi(
                      emoji: '🕒',
                      baslik: 'Zaman Aralığı Dağılımı',
                      aciklama:
                          'Günün hangi saat diliminde daha sık sigara içtiğini oranlarıyla gösterir ve zirve dilimi "En Yoğun" olarak işaretler.',
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: karanlik
                            ? AppTheme.koyuKenarlik
                            : AppTheme.acikKartKenarlik,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.smoking_rooms_rounded,
                                size: 18,
                                color: AppTheme.ikincilYesil,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${kayitlar.length}',
                                style: AppTheme.baslikStili(karanlik, boyut: 19),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Toplam Dal',
                                style: AppTheme.aciklamaStili(
                                  karanlik,
                                  boyut: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 44,
                          color: karanlik
                              ? AppTheme.koyuKenarlik
                              : AppTheme.acikKartKenarlik,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.payments_outlined,
                                size: 18,
                                color: AppTheme.ikincilYesil,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                TurkceBicim.para(
                                  toplamHarcama,
                                  kurusGoster: false,
                                ),
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: karanlik
                                      ? AppTheme.parlakYesil
                                      : AppTheme.ikincilYesil,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Toplam Tutar',
                                style: AppTheme.aciklamaStili(
                                  karanlik,
                                  boyut: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: karanlik
                            ? AppTheme.koyuKenarlik
                            : AppTheme.acikKartKenarlik,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Kayıtlı Gün Ortalaması',
                          style: AppTheme.baslikStili(karanlik, boyut: 15),
                        ),
                        Text(
                          '${gunlukOrtalama.toStringAsFixed(1)} dal/gün',
                          style: AppTheme.vurguStili(karanlik, boyut: 15),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: karanlik
                            ? AppTheme.koyuKenarlik
                            : AppTheme.acikKartKenarlik,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.show_chart_rounded,
                              size: 19,
                              color: karanlik
                                  ? AppTheme.parlakYesil
                                  : AppTheme.ormanYesili,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Son 7 Günlük Sigara Sayısı',
                              style: AppTheme.baslikStili(karanlik, boyut: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Son 7 gündeki günlük sigara değişimi',
                          style: AppTheme.aciklamaStili(karanlik, boyut: 12),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 175,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _SonYediGunCizgiGrafikPainter(
                              veriler: sonYediGunVerileri,
                              anaRenk: karanlik
                                  ? AppTheme.parlakYesil
                                  : AppTheme.ormanYesili,
                              kartArkaPlan: karanlik
                                  ? AppTheme.koyuKart
                                  : AppTheme.acikKart,
                              karanlik: karanlik,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: karanlik
                            ? AppTheme.koyuKenarlik
                            : AppTheme.acikKartKenarlik,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 19,
                              color: karanlik
                                  ? AppTheme.parlakYesil
                                  : AppTheme.ormanYesili,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Zaman Aralığı Dağılımı',
                              style: AppTheme.baslikStili(karanlik, boyut: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Günün hangi saatlerinde daha sık içtiğinin oranı',
                          style: AppTheme.aciklamaStili(karanlik, boyut: 12),
                        ),
                        const SizedBox(height: 16),
                        ...zamanAraliklari.map((veri) {
                          final double oran = toplamKayit > 0
                              ? (veri.adet / toplamKayit).clamp(0.0, 1.0)
                              : 0.0;
                          final int yuzde = (oran * 100).round();
                          final bool enYogun =
                              enYuksekAdet > 0 && veri.adet == enYuksekAdet;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      veri.ikon,
                                      size: 17,
                                      color: enYogun
                                          ? (karanlik
                                              ? AppTheme.parlakYesil
                                              : AppTheme.ormanYesili)
                                          : (karanlik
                                              ? Colors.white60
                                              : Colors.black54),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      veri.baslik,
                                      style: AppTheme.baslikStili(
                                        karanlik,
                                        boyut: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '(${veri.aralik})',
                                      style: AppTheme.aciklamaStili(
                                        karanlik,
                                        boyut: 11.5,
                                      ),
                                    ),
                                    if (enYogun) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.ormanYesili
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'En Yoğun',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: karanlik
                                                ? AppTheme.parlakYesil
                                                : AppTheme.ormanYesili,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const Spacer(),
                                    Text(
                                      '${veri.adet} dal (%$yuzde)',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: enYogun
                                            ? (karanlik
                                                ? AppTheme.parlakYesil
                                                : AppTheme.ormanYesili)
                                            : (karanlik
                                                ? Colors.white70
                                                : Colors.black87),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 7),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: oran,
                                    minHeight: 8,
                                    backgroundColor: karanlik
                                        ? AppTheme.koyuKenarlik
                                        : AppTheme.acikKartKenarlik,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      enYogun
                                          ? (karanlik
                                              ? AppTheme.parlakYesil
                                              : AppTheme.ormanYesili)
                                          : AppTheme.ikincilYesil,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}