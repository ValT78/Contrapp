import 'package:contrapp/common_tiles/bouncy_action_button.dart';
import 'package:contrapp/custom_navbar.dart';
import 'package:contrapp/skeleton/complement_editor.dart';
import 'package:flutter/material.dart';

class ComplementPage extends StatelessWidget {
  const ComplementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(100),
        child: CustomNavbar(height: 100),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: 12),
                    child: ComplementEditor(),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  TravelButton(
                    color: Colors.deepPurple,
                    icon: Icons.navigate_before,
                    label: 'Précédent',
                    link: '/attach',
                    height: 100,
                    width: 500,
                    roundedBorder: 50,
                    textSize: 30,
                    scaleWidthFactor: 2,
                  ),
                  TravelButton(
                    color: Colors.green,
                    icon: Icons.navigate_next,
                    label: 'Suivant',
                    link: '/recap',
                    height: 100,
                    width: 500,
                    roundedBorder: 50,
                    textSize: 30,
                    scaleWidthFactor: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
