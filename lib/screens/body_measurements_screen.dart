import 'package:flutter/material.dart';
import 'package:body_glow/widgets/app_colors.dart';
import 'package:body_glow/services/body_measurement_service.dart';
import 'package:body_glow/models/body_measurement.dart';

class BodyMeasurementsScreen extends StatefulWidget {
  const BodyMeasurementsScreen({super.key});

  @override
  State<BodyMeasurementsScreen> createState() =>
      _BodyMeasurementsScreenState();
}

class _BodyMeasurementsScreenState
    extends State<BodyMeasurementsScreen> {
  final BodyMeasurementService service =
      BodyMeasurementService();

  String? selectedCompareId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,

      appBar: AppBar(
        backgroundColor: AppColors.brown,
        title: const Text(
          "Vücut Ölçümleri",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 26, 15, 1),
          ),
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<List<BodyMeasurement>>(
          stream: service.streamUserMeasurements(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final list = snapshot.data!;

            if (list.isEmpty) {
              return const Center(
                child: Text("Henüz ölçüm yok"),
              );
            }

            final latest = list.first;

            // sadece geçmiş ölçümler (son ölçüm hariç)
            final previousList = list.skip(1).toList();

            // default selection
            selectedCompareId ??=
                previousList.isNotEmpty ? previousList.first.id : null;

            BodyMeasurement? compareWith;

            if (selectedCompareId != null) {
              compareWith = previousList.firstWhere(
                (e) => e.id == selectedCompareId,
                orElse: () => previousList.first,
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // HEADER
             Container(
  width: double.infinity,
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(20),
    gradient: const LinearGradient(
      colors: [
        Color(0xFFFFF3E0),
        Color(0xFFFFE0B2),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.08),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      // TITLE ROW
      Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.monitor_weight_outlined,
              color: Colors.brown,
              size: 20,
            ),
          ),

          const SizedBox(width: 10),

          const Text(
            "Vücut Takibi",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.brown,
            ),
          ),
        ],
      ),

      const SizedBox(height: 12),

      Text(
        "Son ölçümünüzü takip edin ve değişiminizi görün",
        style: TextStyle(
          fontSize: 13,
          color: Colors.brown.withOpacity(0.7),
        ),
      ),

      const SizedBox(height: 10),

      // LAST MEASUREMENT
      Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          "Son Ölçüm: ${latest.createdAt.toString().split(' ').first}",
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  ),
),

                const SizedBox(height: 20),

                if (previousList.isNotEmpty)
                  DropdownButton<String>(
                    isExpanded: true,
                    value: selectedCompareId,
                    items: previousList.map((m) {
                      return DropdownMenuItem(
                        value: m.id,
                        child: Text(
                          m.createdAt.toString().split(' ').first,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedCompareId = val;
                      });
                    },
                  ),

                const SizedBox(height: 20),

                if (previousList.isNotEmpty)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: compareWith == null
                          ? null
                          : () {
                              showDialog(
                                context: context,
                                builder: (_) {
                                  return AlertDialog(
                                    title: const Text("Son Ölçüm Karşılaştırma"),
                                    content: Text(
                                      _compare(latest, compareWith!),
                                    ),
                                  );
                                },
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color.fromARGB(255, 255, 81, 0),
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        "Ölçümleri Kıyasla",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                // 📊 SON ÖLÇÜM GÖRÜNÜMÜ
                Expanded(
                  child: ListView(
                    children: [
                      _card("Kilo", "${latest.weight} kg"),
                      _card("Bel", "${latest.waist} cm"),
                      _card("Kalça", "${latest.hip} cm"),
                      _card("Göğüs", "${latest.chest} cm"),
                      _card("Sağ Kol", "${latest.rightArm} cm"),
                      _card("Sol Kol", "${latest.leftArm} cm"),
                      _card("Sağ Bacak", "${latest.rightLeg} cm"),
                      _card("Sol Bacak", "${latest.leftLeg} cm"),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _card(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  String _compare(BodyMeasurement a, BodyMeasurement b) {
    return """
Kilo: ${a.weight} → ${b.weight}
Bel: ${a.waist} → ${b.waist}
Kalça: ${a.hip} → ${b.hip}
Göğüs: ${a.chest} → ${b.chest}
""";
  }
}