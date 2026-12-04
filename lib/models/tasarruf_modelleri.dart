const int kSabitPaketDalSayisi = 20;

double dalBasiFiyatHesapla(double paketFiyati) {
  return paketFiyati / kSabitPaketDalSayisi;
}

class TurkceBicim {
  static const List<String> _aylar = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  static String para(double tutar, {bool kurusGoster = true}) {
    final double temiz = tutar.isNaN || tutar.isInfinite ? 0.0 : tutar;
    final bool negatif = temiz < 0;
    final double mutlak = temiz.abs();

    final String sabit = mutlak.toStringAsFixed(kurusGoster ? 2 : 0);
    final List<String> parcalar = sabit.split('.');
    final String tamKisim = parcalar[0];
    final String? kurusKisim = parcalar.length > 1 ? parcalar[1] : null;

    final StringBuffer binlikli = StringBuffer();
    for (int i = 0; i < tamKisim.length; i++) {
      final int kalan = tamKisim.length - i;
      if (i > 0 && kalan % 3 == 0) {
        binlikli.write('.');
      }
      binlikli.write(tamKisim[i]);
    }

    final String isaret = negatif ? '-' : '';
    if (kurusGoster && kurusKisim != null && kurusKisim != '00') {
      return '$isaret${binlikli.toString()},$kurusKisim ₺';
    }
    return '$isaret${binlikli.toString()} ₺';
  }

  static String sayi(num deger) {
    final int tam = deger.round();
    final String s = tam.abs().toString();
    final StringBuffer buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final int kalan = s.length - i;
      if (i > 0 && kalan % 3 == 0) {
        buf.write('.');
      }
      buf.write(s[i]);
    }
    return tam < 0 ? '-${buf.toString()}' : buf.toString();
  }

  static String kisaTarih(DateTime tarih) {
    return '${tarih.day} ${_aylar[tarih.month - 1]} ${tarih.year}';
  }

  static String ayYil(DateTime tarih) {
    return '${_aylar[tarih.month - 1]} ${tarih.year}';
  }

  static String saat(DateTime tarih) {
    final String sa = tarih.hour.toString().padLeft(2, '0');
    final String dk = tarih.minute.toString().padLeft(2, '0');
    return '$sa:$dk';
  }

  static String sureFormatla(Duration sure) {
    final int gun = sure.inDays;
    final int saat = sure.inHours % 24;
    final int dakika = sure.inMinutes % 60;
    final int saniye = sure.inSeconds % 60;

    if (gun > 0) {
      return '$gun gün ${saat.toString().padLeft(2, '0')} sa ${dakika.toString().padLeft(2, '0')} dk';
    }
    return '${saat.toString().padLeft(2, '0')}:${dakika.toString().padLeft(2, '0')}:${saniye.toString().padLeft(2, '0')}';
  }
}

class SigaraKaydi {
  final String id;
  final DateTime tarih;
  final String neden;
  final String? not;

  const SigaraKaydi({
    required this.id,
    required this.tarih,
    required this.neden,
    this.not,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tarih': tarih.toIso8601String(),
      'neden': neden,
      'not': not,
    };
  }

  factory SigaraKaydi.fromJson(Map<String, dynamic> json) {
    return SigaraKaydi(
      id: json['id'] as String,
      tarih: DateTime.parse(json['tarih'] as String),
      neden: (json['neden'] as String?) ?? 'Alışkanlık',
      not: json['not'] as String?,
    );
  }
}

class FiyatGecmisiKaydi {
  final DateTime baslangicTarihi;
  final double paketFiyati;

  const FiyatGecmisiKaydi({
    required this.baslangicTarihi,
    required this.paketFiyati,
  });

  Map<String, dynamic> toJson() {
    return {
      'baslangicTarihi': baslangicTarihi.toIso8601String(),
      'paketFiyati': paketFiyati,
    };
  }

  factory FiyatGecmisiKaydi.fromJson(Map<String, dynamic> json) {
    return FiyatGecmisiKaydi(
      baslangicTarihi: DateTime.parse(json['baslangicTarihi'] as String),
      paketFiyati: (json['paketFiyati'] as num).toDouble(),
    );
  }
}

class TasarrufAyarlari {
  final bool kurulumTamamlandi;
  final int gunlukOrtalamaDal;
  final double guncelPaketFiyati;
  final DateTime baslangicTarihi;
  final List<FiyatGecmisiKaydi> fiyatGecmisi;

  const TasarrufAyarlari({
    required this.kurulumTamamlandi,
    required this.gunlukOrtalamaDal,
    required this.guncelPaketFiyati,
    required this.baslangicTarihi,
    required this.fiyatGecmisi,
  });

  factory TasarrufAyarlari.varsayilan() {
    final DateTime bugun = _sadeceGun(DateTime.now());
    return TasarrufAyarlari(
      kurulumTamamlandi: false,
      gunlukOrtalamaDal: 0,
      guncelPaketFiyati: 0,
      baslangicTarihi: bugun,
      fiyatGecmisi: const [],
    );
  }

  static DateTime _sadeceGun(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  double get guncelDalFiyati => dalBasiFiyatHesapla(guncelPaketFiyati);

  double tarihIcinPaketFiyati(DateTime gun) {
    if (fiyatGecmisi.isEmpty) return guncelPaketFiyati;
    final DateTime hedefGun = _sadeceGun(gun);
    final List<FiyatGecmisiKaydi> sirali = [...fiyatGecmisi]
      ..sort((a, b) => a.baslangicTarihi.compareTo(b.baslangicTarihi));

    double seciliFiyat = sirali.first.paketFiyati;
    for (final kayit in sirali) {
      final DateTime kayitGunu = _sadeceGun(kayit.baslangicTarihi);
      if (!kayitGunu.isAfter(hedefGun)) {
        seciliFiyat = kayit.paketFiyati;
      } else {
        break;
      }
    }
    return seciliFiyat;
  }

  TasarrufAyarlari ayarlariGuncelle({
    required int yeniGunlukDal,
    required double yeniPaketFiyati,
    DateTime? enErkenKayitTarihi,
  }) {
    final DateTime bugun = _sadeceGun(DateTime.now());
    final DateTime baslangic = kurulumTamamlandi
        ? _sadeceGun(baslangicTarihi)
        : (enErkenKayitTarihi != null && _sadeceGun(enErkenKayitTarihi).isBefore(bugun)
            ? _sadeceGun(enErkenKayitTarihi)
            : bugun);

    final List<FiyatGecmisiKaydi> guncelGecmis = [...fiyatGecmisi];
    if (guncelGecmis.isEmpty) {
      guncelGecmis.add(
        FiyatGecmisiKaydi(
          baslangicTarihi: baslangic,
          paketFiyati: yeniPaketFiyati,
        ),
      );
    } else {
      final int bugunIndeks = guncelGecmis.indexWhere(
        (k) => _sadeceGun(k.baslangicTarihi) == bugun,
      );
      if (bugunIndeks != -1) {
        guncelGecmis[bugunIndeks] = FiyatGecmisiKaydi(
          baslangicTarihi: bugun,
          paketFiyati: yeniPaketFiyati,
        );
      } else if (guncelPaketFiyati != yeniPaketFiyati) {
        guncelGecmis.add(
          FiyatGecmisiKaydi(
            baslangicTarihi: bugun,
            paketFiyati: yeniPaketFiyati,
          ),
        );
      }
    }

    return TasarrufAyarlari(
      kurulumTamamlandi: true,
      gunlukOrtalamaDal: yeniGunlukDal,
      guncelPaketFiyati: yeniPaketFiyati,
      baslangicTarihi: baslangic,
      fiyatGecmisi: guncelGecmis,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kurulumTamamlandi': kurulumTamamlandi,
      'gunlukOrtalamaDal': gunlukOrtalamaDal,
      'guncelPaketFiyati': guncelPaketFiyati,
      'baslangicTarihi': baslangicTarihi.toIso8601String(),
      'fiyatGecmisi': fiyatGecmisi.map((e) => e.toJson()).toList(),
    };
  }

  factory TasarrufAyarlari.fromJson(Map<String, dynamic> json) {
    final List<dynamic> hamGecmis = (json['fiyatGecmisi'] as List<dynamic>?) ?? [];
    return TasarrufAyarlari(
      kurulumTamamlandi: (json['kurulumTamamlandi'] as bool?) ?? false,
      gunlukOrtalamaDal: (json['gunlukOrtalamaDal'] as num?)?.toInt() ?? 0,
      guncelPaketFiyati: (json['guncelPaketFiyati'] as num?)?.toDouble() ?? 0.0,
      baslangicTarihi: json['baslangicTarihi'] != null
          ? DateTime.parse(json['baslangicTarihi'] as String)
          : _sadeceGun(DateTime.now()),
      fiyatGecmisi: hamGecmis
          .map((e) => FiyatGecmisiKaydi.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class TasarrufHedefi {
  final String id;
  final String ad;
  final double hedefTutari;
  final String? emoji;
  final String? fotoUrl;
  final DateTime olusturulmaTarihi;
  final bool arsivlendi;

  const TasarrufHedefi({
    required this.id,
    required this.ad,
    required this.hedefTutari,
    this.emoji,
    this.fotoUrl,
    required this.olusturulmaTarihi,
    this.arsivlendi = false,
  });

  TasarrufHedefi copyWith({
    String? ad,
    double? hedefTutari,
    String? emoji,
    String? fotoUrl,
    bool? arsivlendi,
  }) {
    return TasarrufHedefi(
      id: id,
      ad: ad ?? this.ad,
      hedefTutari: hedefTutari ?? this.hedefTutari,
      emoji: emoji ?? this.emoji,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      olusturulmaTarihi: olusturulmaTarihi,
      arsivlendi: arsivlendi ?? this.arsivlendi,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ad': ad,
      'hedefTutari': hedefTutari,
      'emoji': emoji,
      'fotoUrl': fotoUrl,
      'olusturulmaTarihi': olusturulmaTarihi.toIso8601String(),
      'arsivlendi': arsivlendi,
    };
  }

  factory TasarrufHedefi.fromJson(Map<String, dynamic> json) {
    return TasarrufHedefi(
      id: json['id'] as String,
      ad: json['ad'] as String,
      hedefTutari: (json['hedefTutari'] as num).toDouble(),
      emoji: json['emoji'] as String?,
      fotoUrl: json['fotoUrl'] as String?,
      olusturulmaTarihi: DateTime.parse(json['olusturulmaTarihi'] as String),
      arsivlendi: (json['arsivlendi'] as bool?) ?? false,
    );
  }
}

class HedefIlerlemeDurumu {
  final TasarrufHedefi hedef;
  final double birikenTutar;
  final bool tamamlandi;
  final int? tahminiKalanGun;

  const HedefIlerlemeDurumu({
    required this.hedef,
    required this.birikenTutar,
    required this.tamamlandi,
    required this.tahminiKalanGun,
  });

  double get oran => hedef.hedefTutari <= 0
      ? 0.0
      : (birikenTutar / hedef.hedefTutari).clamp(0.0, 1.0);
}

class TasarrufOzeti {
  final double toplamTasarruf;
  final double bugunkuTasarruf;
  final double gunlukOrtalamaTasarruf;
  final int icilmeyenToplamDal;
  final int gecenGunSayisi;
  final double arsivlenenToplamTutar;
  final double aktifHedeflereKalanBirikim;
  final List<HedefIlerlemeDurumu> aktifHedefDurumlari;
  final List<TasarrufHedefi> arsivlenmisHedefler;

  const TasarrufOzeti({
    required this.toplamTasarruf,
    required this.bugunkuTasarruf,
    required this.gunlukOrtalamaTasarruf,
    required this.icilmeyenToplamDal,
    required this.gecenGunSayisi,
    required this.arsivlenenToplamTutar,
    required this.aktifHedeflereKalanBirikim,
    required this.aktifHedefDurumlari,
    required this.arsivlenmisHedefler,
  });
}

class TasarrufHesaplayici {
  static DateTime _sadeceGun(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static TasarrufOzeti hesapla({
    required TasarrufAyarlari ayarlar,
    required List<SigaraKaydi> kayitlar,
    required List<TasarrufHedefi> hedefler,
  }) {
    final List<TasarrufHedefi> arsivlenmis = hedefler
        .where((h) => h.arsivlendi)
        .toList()
      ..sort((a, b) => b.olusturulmaTarihi.compareTo(a.olusturulmaTarihi));

    final List<TasarrufHedefi> aktifHedefler = hedefler
        .where((h) => !h.arsivlendi)
        .toList()
      ..sort((a, b) => a.olusturulmaTarihi.compareTo(b.olusturulmaTarihi));

    if (!ayarlar.kurulumTamamlandi ||
        ayarlar.gunlukOrtalamaDal <= 0 ||
        ayarlar.guncelPaketFiyati <= 0) {
      return TasarrufOzeti(
        toplamTasarruf: 0,
        bugunkuTasarruf: 0,
        gunlukOrtalamaTasarruf: 0,
        icilmeyenToplamDal: 0,
        gecenGunSayisi: 0,
        arsivlenenToplamTutar: 0,
        aktifHedeflereKalanBirikim: 0,
        aktifHedefDurumlari: aktifHedefler
            .map(
              (h) => HedefIlerlemeDurumu(
                hedef: h,
                birikenTutar: 0,
                tamamlandi: false,
                tahminiKalanGun: null,
              ),
            )
            .toList(),
        arsivlenmisHedefler: arsivlenmis,
      );
    }

    final Map<String, int> gunlukIcilenSayisi = {};
    for (final k in kayitlar) {
      final String anahtar = '${k.tarih.year}-${k.tarih.month}-${k.tarih.day}';
      gunlukIcilenSayisi[anahtar] = (gunlukIcilenSayisi[anahtar] ?? 0) + 1;
    }

    final DateTime baslangic = _sadeceGun(ayarlar.baslangicTarihi);
    final DateTime bugun = _sadeceGun(DateTime.now());

    double toplamTasarruf = 0.0;
    double bugunkuTasarruf = 0.0;
    int icilmeyenToplamDal = 0;
    int gecenGunSayisi = 0;

    DateTime imlec = baslangic;
    while (!imlec.isAfter(bugun)) {
      gecenGunSayisi++;
      final String anahtar = '${imlec.year}-${imlec.month}-${imlec.day}';
      final int icilen = gunlukIcilenSayisi[anahtar] ?? 0;
      final int icilmeyen = (ayarlar.gunlukOrtalamaDal - icilen).clamp(0, 9999);
      final double oGununPaketFiyati = ayarlar.tarihIcinPaketFiyati(imlec);
      final double oGununDalFiyati = dalBasiFiyatHesapla(oGununPaketFiyati);
      final double gunlukKazanc = icilmeyen * oGununDalFiyati;

      toplamTasarruf += gunlukKazanc;
      icilmeyenToplamDal += icilmeyen;

      if (imlec == bugun) {
        bugunkuTasarruf = gunlukKazanc;
      }

      imlec = imlec.add(const Duration(days: 1));
    }

    final double gunlukOrtalamaTasarruf =
        gecenGunSayisi > 0 ? toplamTasarruf / gecenGunSayisi : 0.0;

    final double arsivlenenToplamTutar = arsivlenmis.fold<double>(
      0.0,
      (toplam, h) => toplam + h.hedefTutari,
    );

    final double aktifHedeflereKalanBirikim =
        (toplamTasarruf - arsivlenenToplamTutar).clamp(0.0, double.infinity);

    // Hedefleri oluşturulma sırasına göre sırayla doldur
    double kalanDagitim = aktifHedeflereKalanBirikim;
    double kumulatifHedef = 0.0;
    final List<HedefIlerlemeDurumu> durumlar = [];

    for (final hedef in aktifHedefler) {
      kumulatifHedef += hedef.hedefTutari;
      final double ayrilan = kalanDagitim.clamp(0.0, hedef.hedefTutari);
      kalanDagitim = (kalanDagitim - ayrilan).clamp(0.0, double.infinity);

      final bool tamamlandi =
          hedef.hedefTutari > 0 && ayrilan >= hedef.hedefTutari;

      int? tahminiGun;
      if (!tamamlandi && gunlukOrtalamaTasarruf > 0) {
        final double eksikTutar =
            (kumulatifHedef - aktifHedeflereKalanBirikim).clamp(0.0, double.infinity);
        tahminiGun = (eksikTutar / gunlukOrtalamaTasarruf).ceil();
        if (tahminiGun < 1) tahminiGun = 1;
      }

      durumlar.add(
        HedefIlerlemeDurumu(
          hedef: hedef,
          birikenTutar: ayrilan,
          tamamlandi: tamamlandi,
          tahminiKalanGun: tahminiGun,
        ),
      );
    }

    return TasarrufOzeti(
      toplamTasarruf: toplamTasarruf,
      bugunkuTasarruf: bugunkuTasarruf,
      gunlukOrtalamaTasarruf: gunlukOrtalamaTasarruf,
      icilmeyenToplamDal: icilmeyenToplamDal,
      gecenGunSayisi: gecenGunSayisi,
      arsivlenenToplamTutar: arsivlenenToplamTutar,
      aktifHedeflereKalanBirikim: aktifHedeflereKalanBirikim,
      aktifHedefDurumlari: durumlar,
      arsivlenmisHedefler: arsivlenmis,
    );
  }
}