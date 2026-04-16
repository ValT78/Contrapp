import 'package:contrapp/main.dart';
import 'package:contrapp/object/complement.dart';
import 'package:contrapp/specific_tiles/tva_button.dart';
import 'package:flutter/material.dart';

double? _parseNullablePrice(String value) {
  final normalized = value.replaceAll(',', '.').trim();
  if (normalized.isEmpty) {
    return null;
  }

  return double.tryParse(normalized);
}

class ComplementEditor extends StatefulWidget {
  const ComplementEditor({super.key});

  @override
  State<ComplementEditor> createState() => _ComplementEditorState();
}

class _ComplementEditorState extends State<ComplementEditor> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        montantHTNotifier,
        totalHTNotifier,
        montantTTCNotifier,
      ]),
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final useWideLayout = constraints.maxWidth >= 1500;

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(10, 32, 10, 12),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(18),
              ),
              child: useWideLayout
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _buildLeftPanel(),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 7,
                          child: _buildOptionsPanel(),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _buildLeftPanel(),
                        const SizedBox(height: 20),
                        _buildOptionsPanel(),
                      ],
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildLeftPanel() {
    final complement = contractComplement;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildIndicatorCard(
          title: 'Prix main d\'oeuvre HT',
          value: '${formatEuroAmount(montantHT)} €',
          color: Colors.indigo,
          icon: Icons.engineering,
        ),
        if (variablesContrat['hasAstreinte'] == true)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _buildIndicatorCard(
              title: 'Astreinte HT',
              value: montantAstreinte == 0
                  ? 'Offerte'
                  : '${formatEuroAmount(montantAstreinte)} €',
              color: Colors.deepOrange,
              icon: Icons.access_time_filled,
            ),
          ),
        const SizedBox(height: 18),
        const TvaButton(),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                'Prestations complémentaires',
                style: TextStyle(
                  color: Colors.blue[900],
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  complement.addService();
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.add, size: 28),
              label: const Text(
                'Add',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (complement.services.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue[100],
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Ajoutez ici les prestations qui doivent s\'ajouter au prix de base.',
              style: TextStyle(
                color: Colors.blue[900],
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ...complement.services.map((service) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildServiceCard(service),
          );
        }),
        const SizedBox(height: 10),
        _buildIndicatorCard(
          title: 'Total de base HT',
          value: '${formatEuroAmount(complementBaseTotalHt)} €',
          color: Colors.green,
          icon: Icons.calculate,
        ),
      ],
    );
  }

  Widget _buildOptionsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Options tarifaires TTC',
          style: TextStyle(
            color: Colors.blue[900],
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: List<Widget>.generate(3, (index) {
            return SizedBox(
              width: 320,
              child: _ComplementOptionCard(
                optionIndex: index + 1,
                onChanged: () => setState(() {}),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildServiceCard(ComplementService service) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200, width: 2),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: _buildTextField(
              key: ObjectKey(service),
              value: service.name,
              label: 'Nom',
              hintText: 'Exemple : Nacelle',
              icon: Icons.design_services,
              color: Colors.indigo,
              onChanged: (value) {
                service.name = value;
              },
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 180,
            child: _buildTextField(
              key: ValueKey('service-price-${service.hashCode}'),
              value:
                  service.priceHt == 0 ? '' : formatEuroAmount(service.priceHt),
              label: 'Prix HT',
              hintText: '0',
              icon: Icons.euro,
              color: Colors.green,
              keyboardType: TextInputType.number,
              onChanged: (value) {
                service.priceHt = _parseNullablePrice(value) ?? 0.0;
                recomputeContractPriceTotals();
                setState(() {});
              },
            ),
          ),
          const SizedBox(width: 12),
          Container(
            margin: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(800),
              border: Border.all(
                color: Colors.red[900]!,
                width: 2,
              ),
              color: const Color.fromARGB(255, 255, 36, 0),
            ),
            child: IconButton(
              tooltip: 'Supprimer cette prestation',
              icon: const Icon(Icons.delete),
              color: Colors.white,
              onPressed: () {
                setState(() {
                  contractComplement.removeService(service);
                  recomputeContractPriceTotals();
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicatorCard({
    required String title,
    required String value,
    required MaterialColor color,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color[100],
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color[700]!, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, size: 34, color: color[900]),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color[900],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: color[900],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComplementOptionCard extends StatelessWidget {
  const _ComplementOptionCard({
    required this.optionIndex,
    required this.onChanged,
  });

  final int optionIndex;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final option = getContractComplementOption(optionIndex);
    final theoreticalSingle = calculateOptionTheoreticalSingleTtc(optionIndex);
    final theoreticalMonthly =
        calculateOptionTheoreticalMonthlyTtc(optionIndex);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blueGrey[50],
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.blueGrey.shade300, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              option.title,
              style: TextStyle(
                color: Colors.blueGrey[900],
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            key: ValueKey('coefficient-$optionIndex-${option.coefficient}'),
            value: formatEuroAmount(option.coefficient),
            label: optionIndex == 1 ? 'Coeff x1 -> x12 (%)' : 'Coefficient (%)',
            hintText: '100',
            icon: Icons.percent,
            color: Colors.teal,
            keyboardType: TextInputType.number,
            onChanged: (value) {
              option.coefficient = _parseNullablePrice(value) ?? 100.0;
              recomputeContractPriceTotals();
              onChanged();
            },
          ),
          const SizedBox(height: 14),
          _PriceInfoBox(
            title: 'Théorique x1 TTC',
            value: '${formatEuroAmount(theoreticalSingle)} €',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            key: ValueKey(
              'actual-single-$optionIndex-${option.actualSinglePriceTtc}',
            ),
            value: option.actualSinglePriceTtc == null
                ? ''
                : formatEuroAmount(option.actualSinglePriceTtc!),
            label: 'Prix réel x1 TTC',
            hintText: formatEuroAmount(theoreticalSingle),
            icon: Icons.edit_note,
            color: Colors.green,
            keyboardType: TextInputType.number,
            onChanged: (value) {
              option.actualSinglePriceTtc = _parseNullablePrice(value);
            },
          ),
          const SizedBox(height: 14),
          _PriceInfoBox(
            title: 'Théorique x12 TTC / mois',
            value: '${formatEuroAmount(theoreticalMonthly)} €',
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            key: ValueKey(
              'actual-monthly-$optionIndex-${option.actualMonthlyPriceTtc}',
            ),
            value: option.actualMonthlyPriceTtc == null
                ? ''
                : formatEuroAmount(option.actualMonthlyPriceTtc!),
            label: 'Prix réel x12 TTC / mois',
            hintText: formatEuroAmount(theoreticalMonthly),
            icon: Icons.calendar_month,
            color: Colors.deepOrange,
            keyboardType: TextInputType.number,
            onChanged: (value) {
              option.actualMonthlyPriceTtc = _parseNullablePrice(value);
            },
          ),
        ],
      ),
    );
  }
}

class _PriceInfoBox extends StatelessWidget {
  const _PriceInfoBox({
    required this.title,
    required this.value,
    required this.color,
  });

  final String title;
  final String value;
  final MaterialColor color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color[100],
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color[900],
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color[900],
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildTextField({
  required Key key,
  required String value,
  required String label,
  required String hintText,
  required IconData icon,
  required MaterialColor color,
  required ValueChanged<String> onChanged,
  TextInputType? keyboardType,
}) {
  return Container(
    decoration: BoxDecoration(
      color: color[100]!.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(10),
    ),
    child: TextFormField(
      key: key,
      initialValue: value,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: color[900],
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: color[900]),
        labelStyle: TextStyle(
          color: color[700],
          fontWeight: FontWeight.bold,
        ),
        hintStyle: TextStyle(
          color: color[700]!.withValues(alpha: 0.7),
          fontWeight: FontWeight.bold,
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: color[900]!,
            width: 3,
          ),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: color[700]!,
            width: 2,
          ),
        ),
      ),
    ),
  );
}
