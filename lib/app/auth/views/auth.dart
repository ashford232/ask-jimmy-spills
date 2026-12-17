import 'package:ask_jimmy/app/auth/logic/auth_providers.dart';
import 'package:ask_jimmy/app/auth/logic/auth_service.dart';
import 'package:ask_jimmy/shared/ui/ui.dart';
import 'package:ask_jimmy/theme/app_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

class Auth extends ConsumerStatefulWidget {
  const Auth({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AuthState();
}

class _AuthState extends ConsumerState<Auth> {
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authServiceProvider);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12),
            child: Column(
              children: [
                _header(),
                const SizedBox(height: 25),

                _heroImg(theme),
                const SizedBox(height: 25),
                _actionBtn(auth),
                const SizedBox(height: 15),
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.bodySmall,
                    children: [
                      const TextSpan(text: 'By continuing, you agree to our '),
                      TextSpan(
                        text: 'Terms of Service',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
                const SizedBox(height: 15),

                Text(
                  'Made with',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w300),
                ),
                Text(
                  'Room06',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
                ),

                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Column _header() {
    return Column(
      children: [
        Text(
          'Daybook',
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            fontFamily: AppFonts.baumans,
          ),
        ),
        Text(
          'For all that remains unwritten',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
        ),
      ],
    );
  }

  Padding _actionBtn(AuthService auth) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: UI.button.button(
        variant: .outline,
        radius: 10,
        size: .large,
        prefix: Image.asset("assets/images/google.png", width: 20, height: 20),
        state: isLoading ? .loading : .normal,
        onPressed: () async {
          setState(() {
            isLoading = true;
          });
          try {
            await auth.signinWithGoogle();
          } on GoogleSignInException catch (err) {
            UI.overlay.show(
              title: err.description ?? "Something went wrong",
              type: .error,
            );
          } on FirebaseAuthException catch (err) {
            UI.overlay.show(title: err.message ?? err.code, type: .error);
          } catch (err) {
            UI.overlay.show(title: err.toString(), type: .error);
          } finally {
            if (context.mounted) {
              setState(() {
                isLoading = false;
              });
            }
          }
        },
        text: "Continue with Google",
        //   child: Text("Continue with Google"),
      ),
    );
  }

  Expanded _heroImg(ThemeData theme) {
    return Expanded(
      child: Material(
        clipBehavior: Clip.antiAlias,
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.circular(100),
          side: BorderSide(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
          ),
        ),
        child: SizedBox.expand(
          child: Image.asset(
            "assets/images/delphine.png",
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        ),
      ),
    );
  }
}
