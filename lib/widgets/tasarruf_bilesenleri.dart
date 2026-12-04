import 'package:flutter/material.dart';
import '../models/tasarruf_modelleri.dart';
import '../theme/app_theme.dart';

class TasarrufOzetKarti extends StatelessWidget {
  final TasarrufAyarlari ayarlar;
  final TasarrufOzeti ozet;
  final bool karanlik;
  final VoidCallback onAyarlariAc;

  const TasarrufOzetKarti({
    super.key,
    required this.ayarlar,
    required this.ozet,
    required this.karanlik,
    required this.onAyarlariAc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.ormanYesili,
            AppTheme.ikincilYesil,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppTheme.ormanYesili.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Birikim Özeti',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              InkWell(
                onTap: onAyarlariAc,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.tune_rounded, color: Colors.white, size: 14),
                      SizedBox(width: 5),
                      Text(
                        'Düzenle',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Toplam Birikim',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        TurkceBicim.para(ozet.toplamTasarruf, kurusGoster: false),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 48,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: Colors.white.withValues(alpha: 0.2),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bugünün Birikimi',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        TurkceBicim.para(ozet.bugunkuTasarruf, kurusGoster: false),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BaslangicKurulumKarti extends StatefulWidget {
  final bool karanlik;
  final void Function(int gunlukDal, double paketFiyati) onKaydet;

  const BaslangicKurulumKarti({
    super.key,
    required this.karanlik,
    required this.onKaydet,
  });

  @override
  State<BaslangicKurulumKarti> createState() => _BaslangicKurulumKartiState();
}

class _BaslangicKurulumKartiState extends State<BaslangicKurulumKarti> {
  final TextEditingController _gunlukDalCtrl = TextEditingController();
  final TextEditingController _paketFiyatiCtrl = TextEditingController();
  String? _hataMesaji;

  @override
  void dispose() {
    _gunlukDalCtrl.dispose();
    _paketFiyatiCtrl.dispose();
    super.dispose();
  }

  void _gonder() {
    final int? dal = int.tryParse(_gunlukDalCtrl.text.trim());
    final double? fiyat = double.tryParse(
      _paketFiyatiCtrl.text.trim().replaceAll(',', '.'),
    );

    if (dal == null || dal <= 0 || fiyat == null || fiyat <= 0) {
      setState(() {
        _hataMesaji = 'Lütfen geçerli bir dal sayısı ve paket fiyatı gir.';
      });
      return;
    }

    setState(() => _hataMesaji = null);
    widget.onKaydet(dal, fiyat);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: widget.karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.karanlik ? AppTheme.koyuKenarlik : AppTheme.acikKenarlik,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.ormanYesili.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.savings_outlined,
                  color: widget.karanlik
                      ? AppTheme.parlakYesil
                      : AppTheme.ormanYesili,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tasarruf Hesabını Başlat',
                      style: AppTheme.baslikStili(widget.karanlik, boyut: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Birikimini anlık hesaplamak için bilgilerini gir.',
                      style: AppTheme.aciklamaStili(widget.karanlik, boyut: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _gunlukDalCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Günde ortalama kaç dal içiyorsun?',
              hintText: 'Örn: 20',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _paketFiyatiCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Paket fiyatı (₺)',
              hintText: 'Örn: 120',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          if (_hataMesaji != null) ...[
            const SizedBox(height: 8),
            Text(
              _hataMesaji!,
              style: const TextStyle(
                color: AppTheme.vurguKirmizi,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _gonder,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.ormanYesili,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Hesaplamayı Başlat',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
            ),
          ),
        ],
      ),
    );
  }
}

class HedefKarti extends StatelessWidget {
  final HedefIlerlemeDurumu durum;
  final bool karanlik;
  final VoidCallback onDuzenle;
  final VoidCallback onSil;
  final VoidCallback onKutlaVeArsivle;

  const HedefKarti({
    super.key,
    required this.durum,
    required this.karanlik,
    required this.onDuzenle,
    required this.onSil,
    required this.onKutlaVeArsivle,
  });

  @override
  Widget build(BuildContext context) {
    final TasarrufHedefi hedef = durum.hedef;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: karanlik ? AppTheme.koyuKart : AppTheme.acikKart,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: durum.tamamlandi
              ? (karanlik ? AppTheme.parlakYesil : AppTheme.ikincilYesil)
              : (karanlik ? AppTheme.koyuKenarlik : AppTheme.acikKenarlik),
          width: durum.tamamlandi ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HedefGorselKutusu(
                emoji: hedef.emoji,
                fotoUrl: hedef.fotoUrl,
                karanlik: karanlik,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hedef.ad,
                      style: AppTheme.baslikStili(karanlik, boyut: 16),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: durum.tamamlandi
                            ? AppTheme.ikincilYesil.withValues(alpha: 0.16)
                            : Colors.amber.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        durum.tamamlandi ? 'Tamamlandı' : 'Devam ediyor',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: durum.tamamlandi
                              ? (karanlik
                                  ? AppTheme.parlakYesil
                                  : AppTheme.ikincilYesil)
                              : (karanlik
                                  ? Colors.amberAccent
                                  : Colors.amber.shade900),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: karanlik ? Colors.white60 : Colors.black54,
                ),
                onSelected: (secim) {
                  if (secim == 'duzenle') onDuzenle();
                  if (secim == 'sil') onSil();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'duzenle',
                    child: Text('Düzenle'),
                  ),
                  PopupMenuItem(
                    value: 'sil',
                    child: Text('Sil'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Biriken: ${TurkceBicim.para(durum.birikenTutar, kurusGoster: false)}',
                style: AppTheme.aciklamaStili(karanlik, boyut: 13),
              ),
              Text(
                'Hedef: ${TurkceBicim.para(hedef.hedefTutari, kurusGoster: false)}',
                style: AppTheme.baslikStili(karanlik, boyut: 13.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: durum.oran,
              minHeight: 8,
              backgroundColor:
                  karanlik ? AppTheme.koyuKenarlik : AppTheme.acikKenarlik,
              valueColor: AlwaysStoppedAnimation<Color>(
                karanlik ? AppTheme.parlakYesil : AppTheme.ormanYesili,
              ),
            ),
          ),
          if (!durum.tamamlandi && durum.tahminiKalanGun != null) ...[
            const SizedBox(height: 10),
            Text(
              'Bu hızla devam edersen yaklaşık ${durum.tahminiKalanGun} günde ulaşırsın',
              style: AppTheme.aciklamaStili(karanlik, boyut: 12),
            ),
          ],
          if (durum.tamamlandi) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onKutlaVeArsivle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.ormanYesili,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.celebration_rounded, size: 18),
                label: const Text(
                  'Hedef Tamamlandı • Kutla ve Arşivle',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class HedefGorselKutusu extends StatelessWidget {
  final String? emoji;
  final String? fotoUrl;
  final bool karanlik;

  const HedefGorselKutusu({
    super.key,
    this.emoji,
    this.fotoUrl,
    required this.karanlik,
  });

  @override
  Widget build(BuildContext context) {
    final bool fotoVar = fotoUrl != null && fotoUrl!.trim().isNotEmpty;
    final bool emojiVar = emoji != null && emoji!.trim().isNotEmpty;

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: AppTheme.ormanYesili.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: fotoVar
          ? Image.network(
              fotoUrl!.trim(),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _varsayilanIkon(emojiVar),
            )
          : _varsayilanIkon(emojiVar),
    );
  }

  Widget _varsayilanIkon(bool emojiVar) {
    if (emojiVar) {
      return Center(
        child: Text(
          emoji!.trim(),
          style: const TextStyle(fontSize: 24),
        ),
      );
    }
    return Icon(
      Icons.flag_rounded,
      color: karanlik ? AppTheme.parlakYesil : AppTheme.ormanYesili,
      size: 22,
    );
  }
}