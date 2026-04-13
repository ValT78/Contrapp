import 'package:contrapp/main_helpers/contract_storage.dart';
import 'package:contrapp/main_helpers/file_dialog_guard.dart';
import 'package:flutter/material.dart';

Future<bool> showSaveBeforeActionDialog(
  BuildContext context, {
  required String title,
  required String saveLabel,
  required String destructiveLabel,
}) async {
  final widthScreen = MediaQuery.of(context).size.width;

  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return Dialog(
            child: Container(
              width: MediaQuery.of(dialogContext).size.width / 2,
              height: MediaQuery.of(dialogContext).size.height / 2,
              padding: const EdgeInsets.all(16.0),
              child: ValueListenableBuilder<bool>(
                valueListenable: fileDialogOpenNotifier,
                builder: (context, isBusy, child) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 14),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 60 * widthScreen / 1920,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow,
                          minimumSize: Size(1500, 100 * widthScreen / 1920),
                        ),
                        onPressed: isBusy
                            ? null
                            : () {
                                Navigator.of(dialogContext).pop(false);
                              },
                        child: Text(
                          'Annuler',
                          style: TextStyle(
                            fontSize: 60 * widthScreen / 1920,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isBusy ? Colors.green.shade300 : Colors.green,
                          minimumSize: Size(1500, 100 * widthScreen / 1920),
                        ),
                        onPressed: isBusy
                            ? null
                            : () async {
                                final saved = await saveContract();
                                if (!dialogContext.mounted || !saved) {
                                  return;
                                }
                                Navigator.of(dialogContext).pop(true);
                              },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isBusy)
                              const Padding(
                                padding: EdgeInsets.only(right: 16),
                                child: SizedBox(
                                  width: 32,
                                  height: 32,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            Text(
                              isBusy ? 'Ouverture...' : saveLabel,
                              style: TextStyle(
                                fontSize: 50 * widthScreen / 1920,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          minimumSize: Size(1500, 100 * widthScreen / 1920),
                        ),
                        onPressed: isBusy
                            ? null
                            : () {
                                Navigator.of(dialogContext).pop(true);
                              },
                        child: Text(
                          destructiveLabel,
                          style: TextStyle(
                            fontSize: 50 * widthScreen / 1920,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ) ??
      false;
}
