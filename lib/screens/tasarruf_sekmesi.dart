import 'package:flutter/material.dart';
import '../models/tasarruf_modelleri.dart';
import '../theme/app_theme.dart';
import '../widgets/tasarruf_bilesenleri.dart';

class TasarrufSekmesi extends StatefulWidget {
  final TasarrufAyarlari ayarlar;
  final List<SigaraKaydi> kayitlar;
  final List<TasarrufHedefi> hedefler;
  final ValueChanged<TasarrufAyarlari> onAyarlarGuncellendi;
  final ValueChanged<List<TasarrufHedefi>> onHedeflerGuncellendi;

  const TasarrufSekmesi({
    super.key,
    required this.ayarlar,
    required this.kayitlar,
    required this.hedefler,
    required this.onAyarlarGuncellendi,
    required this.onHedeflerGuncellendi,
  });

  @override
  State<TasarrufSekmesi> createState() => _TasarrufSekmesiState();
}

class _TasarrufSekmesiState extends State<TasarrufSekmesi> {
  static const List<String> _hazirEmojiler = [
    '🎯',
    '📱',
    '💻',
    '✈️',
    '🏖️',
    '🚗',
    '👟',
    '🎧',
    '⌚',
    '🎮',
    '🏠',
    '💍',
  ];

  DateTime? _enErkenKayitTarihi() {
    if (widget.kayitlar.isEmpty) return null;
    DateTime enErken = widget.kayitlar.first.tarih;
    for (final k in widget.kayitlar) {
      if (k.tarih.isBefore(enErken)) {
        enErken = k.tarih;
      }
    }
    return enErken;
  }

  void _ayarlariKaydet(int yeniGunlukDal, double yeniPaketFiyati) {
    final TasarrufAyarlari yeniAyarlar = widget.ayarlar.ayarlariGuncelle(
      yeniGunlukDal: yeniGunlukDal,
      yeniPaketFiyati: yeniPaketFiyati,
      enErkenKayitTarihi: _enErkenKayitTarihi(),
    );
    widget.onAyarlarGuncellendi(yeniAyarlar);
  }

  Future<void> _ayarlarPenceresiniAc(BuildContext context, bool karanlik) async {
    final TextEditingController dalCtrl = TextEditingController(
      text: widget.ayarlar.gunlukOrtalamaDal > 0
          ? widget.ayarlar.gunlukOrtalamaDal.toString()
          : '',
    );
    final TextEditingController fiyatCtrl = TextEditingController(
      text: widget.ayarlar.guncelPaketFiyati > 0
          ? widget.ayarlar.guncelPaketFiyati.toStringAsFixed(0)
          : '',
    );
    String? hata;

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
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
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
                    'Tasarruf Ayarları',
                    style: AppTheme.baslikStili(karanlik, boyut: 18),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: dalCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Günde ortalama kaç dal içiyorsun?',
                      hintText: 'Örn: 20',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: fiyatCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Paket fiyatı (₺)',
                      hintText: 'Örn: 120',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  if (hata != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      hata!,
                      style: const TextStyle(
                        color: AppTheme.vurguKirmizi,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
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
                      final int? yeniDal = int.tryParse(dalCtrl.text.trim());
                      final double? yeniFiyat = double.tryParse(
                        fiyatCtrl.text.trim().replaceAll(',', '.'),
                      );

                      if (yeniDal == null ||
                          yeniDal <= 0 ||
                          yeniFiyat == null ||
                          yeniFiyat <= 0) {
                        setModalState(() {
                          hata = 'Lütfen geçerli değerler gir.';
                        });
                        return;
                      }

                      _ayarlariKaydet(yeniDal, yeniFiyat);
                      Navigator.pop(ctx);
                    },
                    child: const Text(
                      'Kaydet',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _hedefFormuAc(
    BuildContext context,
    bool karanlik, {
    TasarrufHedefi? duzenlenecek,
  }) async {
    final TextEditingController adCtrl = TextEditingController(
      text: duzenlenecek?.ad ?? '',
    );
    final TextEditingController tutarCtrl = TextEditingController(
      text: duzenlenecek != null
          ? duzenlenecek.hedefTutari.toStringAsFixed(0)
          : '',
    );
    String seciliEmoji = duzenlenecek?.emoji ?? '🎯';
    String? hata;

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
                      duzenlenecek == null
                          ? 'Yeni hedef oluştur'
                          : 'Hedefi düzenle',
                      style: AppTheme.baslikStili(karanlik, boyut: 18),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: adCtrl,
                      decoration: InputDecoration(
                        labelText: 'Hedef adı',
                        hintText: 'Örn: Tatil, Kulaklık, Telefon',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: tutarCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Hedef tutarı (₺)',
                        hintText: 'Örn: 5000',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'İsteğe bağlı emoji',
                      style: AppTheme.aciklamaStili(karanlik, boyut: 12.5),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _hazirEmojiler.map((emoji) {
                        final bool secili = seciliEmoji == emoji;
                        return GestureDetector(
                          onTap: () => setModalState(() => seciliEmoji = emoji),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: secili
                                  ? AppTheme.ormanYesili.withValues(alpha: 0.18)
                                  : (karanlik
                                      ? AppTheme.koyuArkaPlan
                                      : AppTheme.acikArkaPlan),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: secili
                                    ? (karanlik
                                        ? AppTheme.parlakYesil
                                        : AppTheme.ormanYesili)
                                    : (karanlik
                                        ? AppTheme.koyuKenarlik
                                        : AppTheme.acikKenarlik),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                emoji,
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (hata != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        hata!,
                        style: const TextStyle(
                          color: AppTheme.vurguKirmizi,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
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
                        final String ad = adCtrl.text.trim();
                        final double? tutar = double.tryParse(
                          tutarCtrl.text.trim().replaceAll(',', '.'),
                        );

                        if (ad.isEmpty || tutar == null || tutar <= 0) {
                          setModalState(() {
                            hata = 'Lütfen hedef adı ve geçerli bir tutar gir.';
                          });
                          return;
                        }

                        final List<TasarrufHedefi> guncelListe = [
                          ...widget.hedefler,
                        ];

                        if (duzenlenecek == null) {
                          guncelListe.add(
                            TasarrufHedefi(
                              id: DateTime.now()
                                  .microsecondsSinceEpoch
                                  .toString(),
                              ad: ad,
                              hedefTutari: tutar,
                              emoji: seciliEmoji,
                              olusturulmaTarihi: DateTime.now(),
                            ),
                          );
                        } else {
                          final int idx = guncelListe
                              .indexWhere((h) => h.id == duzenlenecek.id);
                          if (idx != -1) {
                            guncelListe[idx] = duzenlenecek.copyWith(
                              ad: ad,
                              hedefTutari: tutar,
                              emoji: seciliEmoji,
                            );
                          }
                        }

                        widget.onHedeflerGuncellendi(guncelListe);
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        duzenlenecek == null ? 'Hedef Ekle' : 'Değişiklikleri Kaydet',
                        style: const TextStyle(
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

  void _hedefSil(TasarrufHedefi hedef) {
    final List<TasarrufHedefi> guncel =
        widget.hedefler.where((h) => h.id != hedef.id).toList();
    widget.onHedeflerGuncellendi(guncel);
  }

  Future<void> _kutlaVeArsivle(
    BuildContext context,
    TasarrufHedefi hedef,
    bool karanlik,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Column(
            children: [
              const Text('🎉', style: TextStyle(fontSize: 44)),
              const SizedBox(height: 8),
              Text(
                'Tebrikler!',
                style: AppTheme.baslikStili(karanlik, boyut: 20),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          content: Text(
            '"${hedef.ad}" hedefin için gereken ${TurkceBicim.para(hedef.hedefTutari, kurusGoster: false)} birikime ulaştın! Bu hedefi arşive göndermek ister misin?',
            style: AppTheme.aciklamaStili(karanlik, boyut: 14),
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Sonra'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.ormanYesili,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                final List<TasarrufHedefi> guncel = widget.hedefler.map((h) {
                  if (h.id == hedef.id) {
                    return h.copyWith(arsivlendi: true);
                  }
                  return h;
                }).toList();
                widget.onHedeflerGuncellendi(guncel);
                Navigator.pop(ctx);
              },
              child: const Text('Arşive Gönder'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _arsivPenceresiniAc(
    BuildContext context,
    List<TasarrufHedefi> arsivlenmis,
    bool karanlik,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
                'Tamamlanan Hedefler Arşivi',
                style: AppTheme.baslikStili(karanlik, boyut: 18),
              ),
              const SizedBox(height: 12),
              if (arsivlenmis.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Henüz arşivlenmiş bir hedefin yok.',
                      style: AppTheme.aciklamaStili(karanlik, boyut: 13.5),
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 340),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const ClampingScrollPhysics(),
                    itemCount: arsivlenmis.length,
                    itemBuilder: (_, index) {
                      final h = arsivlenmis[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: HedefGorselKutusu(
                          emoji: h.emoji,
                          fotoUrl: h.fotoUrl,
                          karanlik: karanlik,
                        ),
                        title: Text(
                          h.ad,
                          style: AppTheme.baslikStili(karanlik, boyut: 15),
                        ),
                        subtitle: Text(
                          'Hedef: ${TurkceBicim.para(h.hedefTutari, kurusGoster: false)}',
                          style: AppTheme.aciklamaStili(karanlik, boyut: 12.5),
                        ),
                        trailing: const Icon(
                          Icons.check_circle_rounded,
                          color: AppTheme.ikincilYesil,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool karanlik = Theme.of(context).brightness == Brightness.dark;
    final TasarrufOzeti ozet = TasarrufHesaplayici.hesapla(
      ayarlar: widget.ayarlar,
      kayitlar: widget.kayitlar,
      hedefler: widget.hedefler,
    );

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // SABİT ÜST BAŞLIK (Kaydırınca esnemez)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
            child: Row(
              children: [
                Text(
                  'Tasarruf',
                  style: AppTheme.baslikStili(karanlik, boyut: 24),
                ),
                const Spacer(),
                if (ozet.arsivlenmisHedefler.isNotEmpty) ...[
                  InkWell(
                    onTap: () => _arsivPenceresiniAc(
                      context,
                      ozet.arsivlenmisHedefler,
                      karanlik,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
                        borderRadius: BorderRadius.circular(20),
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
                            Icons.inventory_2_outlined,
                            size: 15,
                            color: karanlik
                                ? AppTheme.parlakYesil
                                : AppTheme.ormanYesili,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Arşiv (${ozet.arsivlenmisHedefler.length})',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: karanlik
                                  ? AppTheme.parlakYesil
                                  : AppTheme.ormanYesili,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                // Güncel paket fiyatı etiketi (Dokununca 2 alanlı ayara gider)
                InkWell(
                  onTap: () => _ayarlarPenceresiniAc(context, karanlik),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.ormanYesili.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.ormanYesili.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.ayarlar.guncelPaketFiyati > 0
                              ? TurkceBicim.para(
                                  widget.ayarlar.guncelPaketFiyati,
                                  kurusGoster: false,
                                )
                              : 'Fiyat Gir',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: karanlik
                                ? AppTheme.parlakYesil
                                : AppTheme.ormanYesili,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: karanlik
                              ? AppTheme.parlakYesil
                              : AppTheme.ormanYesili,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SayfaIpucuButonu(
                  baslik: 'Tasarruf • Nasıl Kullanılır?',
                  karanlik: karanlik,
                  ipuclari: const [
                    IpucuMaddesi(
                      emoji: '💰',
                      baslik: 'Toplam ve Bugünün Birikimi',
                      aciklama:
                          'Eski günlük ortalamandan daha az içtiğin her dal, o günkü paket fiyatına göre kazanç olarak birikimine eklenir.',
                    ),
                    IpucuMaddesi(
                      emoji: '🏷️',
                      baslik: 'Fiyat ve Ortalama Güncelleme',
                      aciklama:
                          'Sağ üstteki paket fiyatına veya "Düzenle" butonuna basarak güncel fiyatı girebilirsin; önceki günlerin kazancı korunur.',
                    ),
                    IpucuMaddesi(
                      emoji: '🎯',
                      baslik: 'Hedeflerim',
                      aciklama:
                          '"Yeni Hedef" ile birikiminle almak istediğin hedefleri ekle; biriken tutar hedeflerini oluşturulma sırasına göre doldurur.',
                    ),
                    IpucuMaddesi(
                      emoji: '📦',
                      baslik: 'Tamamlanan Hedefler Arşivi',
                      aciklama:
                          'Hedef tutarına ulaştığında hedefini kutlayıp arşive gönderebilir ve sağ üstteki "Arşiv" butonundan görüntüleyebilirsin.',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // TEK KAYDIRILABİLİR İÇERİK ALANI (Nested scroll yok, alt boşluklu)
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TasarrufOzetKarti(
                    ayarlar: widget.ayarlar,
                    ozet: ozet,
                    karanlik: karanlik,
                    onAyarlariAc: () => _ayarlarPenceresiniAc(context, karanlik),
                  ),
                  const SizedBox(height: 16),
                  if (!widget.ayarlar.kurulumTamamlandi) ...[
                    BaslangicKurulumKarti(
                      karanlik: karanlik,
                      onKaydet: _ayarlariKaydet,
                    ),
                    const SizedBox(height: 18),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Hedeflerim',
                        style: AppTheme.baslikStili(karanlik, boyut: 18),
                      ),
                      TextButton.icon(
                        onPressed: () => _hedefFormuAc(context, karanlik),
                        icon: Icon(
                          Icons.add_circle_outline_rounded,
                          size: 19,
                          color: karanlik
                              ? AppTheme.parlakYesil
                              : AppTheme.ormanYesili,
                        ),
                        label: Text(
                          'Yeni Hedef',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: karanlik
                                ? AppTheme.parlakYesil
                                : AppTheme.ormanYesili,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (ozet.aktifHedefDurumlari.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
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
                          Icon(
                            Icons.flag_outlined,
                            size: 34,
                            color: karanlik ? Colors.white54 : Colors.black45,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Henüz bir hedefin yok',
                            style: AppTheme.baslikStili(karanlik, boyut: 15),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Biriken paranla almak istediğin bir hedef ekle, ilerlemeni otomatik takip edelim.',
                            textAlign: TextAlign.center,
                            style: AppTheme.aciklamaStili(karanlik, boyut: 12.5),
                          ),
                        ],
                      ),
                    )
                  else
                    ...ozet.aktifHedefDurumlari.map(
                      (durum) => HedefKarti(
                        durum: durum,
                        karanlik: karanlik,
                        onDuzenle: () => _hedefFormuAc(
                          context,
                          karanlik,
                          duzenlenecek: durum.hedef,
                        ),
                        onSil: () => _hedefSil(durum.hedef),
                        onKutlaVeArsivle: () =>
                            _kutlaVeArsivle(context, durum.hedef, karanlik),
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