import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color lightBg = Color(0xFFF4F4F4);
    const Color darkBlue = Color(0xFF203B73);

    return Scaffold(
      backgroundColor: lightBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final topHeight = constraints.maxHeight * 0.38;

            return Stack(
              children: [
                Container(
                  color: darkBlue,
                  height: constraints.maxHeight,
                  width: double.infinity,
                ),
                Container(
                  height: topHeight,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          'assets/icons/vault_logo.svg',
                          width: 100,
                          height: 100,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'VAULT',
                          style: TextStyle(
                            fontFamily: 'HoboBT',
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: darkBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: topHeight,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        const SizedBox(height: 32),
                        Text(
                          'Welcome to Vault\nApp',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.montserratAlternates(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Keep your private chats and\ncredential safe from prying eyes with\njust one tap',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.montserratAlternates(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: 220,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () async {
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                barrierColor: Colors.black26,
                                builder: (_) => const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                ),
                              );
                              await Future.delayed(
                                const Duration(milliseconds: 1000),
                              );
                              if (context.mounted) {
                                Navigator.of(context).pop();
                                Navigator.of(context).push(
                                  _buildFadeRoute(const LoginScreen()),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: lightBg,
                              foregroundColor: darkBlue,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              'Continue',
                              style: GoogleFonts.montserratAlternates(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: darkBlue,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Route _buildFadeRoute(Widget child) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionDuration: const Duration(milliseconds: 400),
      transitionsBuilder: (context, animation, secondaryAnimation, widget) {
        return FadeTransition(opacity: animation, child: widget);
      },
    );
  }
}
