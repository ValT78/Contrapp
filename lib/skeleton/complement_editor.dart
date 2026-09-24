import 'package:contrapp/common_tiles/custom_form_field.dart';
import 'package:contrapp/common_tiles/variable_indicator.dart';
import 'package:contrapp/main.dart';
import 'package:contrapp/object/complement.dart';
import 'package:contrapp/specific_tiles/tva_button.dart';
import 'package:flutter/material.dart';

const MaterialColor _complementColor = Colors.teal;
const MaterialColor _singlePriceColor = Colors.indigo;
const MaterialColor _monthlyPriceColor = Colors.deepPurple;
const MaterialColor _timeColor = Colors.deepOrange;
const MaterialColor _totalColor = Colors.green;
const MaterialColor _settingsColor = Colors.blueGrey;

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
        hoursOfWorkNotifier,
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
              child:
                  useWideLayout //En mode petit ou grand écran, on adapte la disposition pour garder une bonne lisibilité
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
        _buildSettingsPanel(),
        const SizedBox(height: 20),
        _buildComplementBox(complement),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 14,
          runSpacing: 14,
          children: [
            CustomFormField<double>(
              color: Colors.green,
              icon: Icons.schedule,
              width: 150,
              height: 80,
              textSize: 40,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              initValue: tauxHoraire,
              label: 'Taux horaire',
              hintText: '0',
              valueFormatter: (currentValue) {
                return formatDecimalNumber(currentValue);
              },
              onChanged: (value) {
                tauxHoraire = value;
                recomputeContractTotalsFromMachines();
                setState(() {});
              },
            ),
            VariableIndicator<int>(
              color: _totalColor,
              icon: Icons.calculate,
              textSize: 30,
              width: 200,
              height: 110,
              borderRadius: 18,
              padding: const EdgeInsets.all(18),
              label: 'Total HT',
              variableNotifier: totalHTNotifier,
              value: totalHTNotifier.value,
              formatter: (value) => '$value €',
            ),
            VariableIndicator<int>(
              color: _totalColor,
              icon: Icons.price_check,
              textSize: 30,
              width: 200,
              height: 110,
              borderRadius: 18,
              padding: const EdgeInsets.all(18),
              label: 'Total TTC',
              variableNotifier: montantTTCNotifier,
              value: montantTTCNotifier.value,
              formatter: (value) => '$value €',
            ),
            const TvaButton(width: 340, height: 80),
          ],
        ),
      ],
    );
  }

  Widget _buildSettingsPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _settingsColor[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _settingsColor[300]!, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Base du contrat',
            style: TextStyle(
              color: _settingsColor[900],
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              VariableIndicator<int>(
                color: _totalColor,
                icon: Icons.engineering,
                textSize: 30,
                width: 255,
                borderRadius: 18,
                padding: const EdgeInsets.all(18),
                label: 'Prix main d\'oeuvre HT',
                variableNotifier: montantHTNotifier,
                value: montantHTNotifier.value,
                formatter: (value) => '$value €',
              ),
              VariableIndicator<double>(
                color: _timeColor,
                icon: Icons.timelapse,
                textSize: 30,
                width: 255,
                borderRadius: 18,
                padding: const EdgeInsets.all(18),
                label: 'Temps de travail',
                variableNotifier: hoursOfWorkNotifier,
                value: hoursOfWorkNotifier.value,
                formatter: (value) => '${formatEuroAmount(value)} h',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildComplementBox(ContractComplement complement) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _complementColor[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _complementColor[300]!, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Compléments optionnels',
                  style: TextStyle(
                    color: _complementColor[900],
                    fontSize: 26,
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
                  backgroundColor: _complementColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.add, size: 24),
                label: const Text(
                  'Add',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (complement.services.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                'Prestations qui s\'ajoutent au prix main d\'oeuvre.',
                style: TextStyle(
                  color: _complementColor[900],
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ...complement.services.asMap().entries.map((entry) {
            return Column(
              children: [
                const Divider(height: 22),
                _buildServiceRow(entry.value),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildOptionsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Options tarifaires HT',
          textAlign: TextAlign.center,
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

  Widget _buildServiceRow(ComplementService service) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: CustomFormField<String>(
            key: ObjectKey(service),
            color: _complementColor,
            icon: Icons.design_services,
            textSize: 28,
            initValue: service.name,
            label: 'Nom',
            hintText: 'Exemple : Nacelle',
            onChanged: (value) {
              service.name = value;
            },
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 170,
          child: CustomFormField<double>(
            color: _complementColor,
            icon: Icons.euro,
            textSize: 28,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            initValue: service.priceHt,
            label: 'Prix HT',
            hintText: '0',
            valueFormatter: (currentValue) {
              return formatDecimalNumber(currentValue);
            },
            onChanged: (value) {
              service.priceHt = value;
              recomputeContractPriceTotals();
              setState(() {});
            },
          ),
        ),
        const SizedBox(width: 12),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(800),
            border: Border.all(
              color: Colors.red[800]!,
              width: 2,
            ),
            color: Color.fromARGB(255, 255, 36, 0),
          ),
          child: IconButton(
            tooltip: 'Supprimer cette prestation',
            icon: const Icon(Icons.delete),
            color: Colors.red[50],
            onPressed: () {
              setState(() {
                contractComplement.removeService(service);
                recomputeContractPriceTotals();
              });
            },
          ),
        ),
      ],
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
    final theoreticalSingle = calculateOptionTheoreticalSingleHt(optionIndex);
    final theoreticalMonthly = calculateOptionTheoreticalMonthlyHt(optionIndex);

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
          CustomFormField<double>(
            color: _settingsColor,
            icon: Icons.percent,
            textSize: 24,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            initValue: option.coefficient,
            label: optionIndex == 1
                ? 'Coeff x1 -> x12 (%)'
                : 'Coeff Option 1 -> $optionIndex (%)',
            hintText: '100',
            valueFormatter: formatDecimalNumber,
            onChanged: (value) {
              option.coefficient = value;
              recomputeContractPriceTotals();
              onChanged();
            },
          ),
          const SizedBox(height: 14),
          VariableIndicator<double>(
            color: _singlePriceColor,
            icon: Icons.euro,
            textSize: 28,
            width: double.infinity,
            borderRadius: 14,
            padding: const EdgeInsets.all(14),
            label: 'Théorique x1 HT',
            value: theoreticalSingle,
            formatter: (value) => formatEuroAmount(value),
          ),
          const SizedBox(height: 12),
          CustomFormField<String>(
            color: _singlePriceColor,
            icon: Icons.edit_note,
            textSize: 24,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            initValue: option.actualSinglePriceHt == null
                ? ''
                : formatEuroAmount(option.actualSinglePriceHt!),
            label: 'Prix réel x1 HT',
            hintText: formatEuroAmount(theoreticalSingle),
            onChanged: (value) {
              option.actualSinglePriceHt = _parseNullablePrice(value);
            },
          ),
          const SizedBox(height: 14),
          VariableIndicator<double>(
            color: _monthlyPriceColor,
            icon: Icons.euro,
            textSize: 28,
            width: double.infinity,
            borderRadius: 14,
            padding: const EdgeInsets.all(14),
            label: 'Théorique x12 HT / mois',
            value: theoreticalMonthly,
            formatter: (value) => formatEuroAmount(value),
          ),
          const SizedBox(height: 12),
          CustomFormField<String>(
            color: _monthlyPriceColor,
            icon: Icons.calendar_month,
            textSize: 24,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            initValue: option.actualMonthlyPriceHt == null
                ? ''
                : formatEuroAmount(option.actualMonthlyPriceHt!),
            label: 'Prix réel x12 HT / mois',
            hintText: formatEuroAmount(theoreticalMonthly),
            onChanged: (value) {
              option.actualMonthlyPriceHt = _parseNullablePrice(value);
            },
          ),
        ],
      ),
    );
  }
}
