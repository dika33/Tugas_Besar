import 'package:flutter/material.dart';
import '../model/pengiriman.dart';

class KartuPengiriman extends StatelessWidget {
  final Pengiriman pengiriman;
  final VoidCallback onTap;

  const KartuPengiriman({
    super.key,
    required this.pengiriman,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaKartu = gelap ? const Color(0xFF1F2937) : Colors.white;
    final warnaBorder = gelap
        ? const Color(0xFF374151)
        : const Color(0xFFE5E7EB);
    final warnaBadge = gelap
        ? const Color(0xFF374151)
        : const Color(0xFFF3F4F6);
    final warnaTeksUtama = gelap ? Colors.white : Colors.black;
    final warnaTeksSekunder = gelap
        ? const Color(0xFFD1D5DB)
        : const Color(0xFF4B5563);
    final warnaTeksBadge = gelap
        ? const Color(0xFFE5E7EB)
        : const Color(0xFF374151);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: warnaKartu,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: warnaBorder),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            pengiriman.resi,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: warnaTeksUtama,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: warnaBadge,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              pengiriman.status,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: warnaTeksBadge,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${pengiriman.asal.kota} - ${pengiriman.kotaTujuan}',
                        style: TextStyle(
                          fontSize: 13,
                          color: warnaTeksSekunder,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: warnaBadge,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: warnaTeksBadge,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
