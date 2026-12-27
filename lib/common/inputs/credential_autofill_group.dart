import 'package:material_ui/material_ui.dart';

/// [AutofillGroup] for a credentials form: the password manager saves only
/// on `CredentialAutofill.commit`, never when the form closes.
class CredentialAutofillGroup extends StatelessWidget {
  final Widget child;

  /// Account name to save when the form has no username field.
  final String? username;

  const CredentialAutofillGroup({
    super.key,
    required this.child,
    this.username,
  });

  @override
  Widget build(BuildContext context) {
    final username = this.username;

    return AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: username == null || username.isEmpty
          ? child
          : Stack(
              fit: StackFit.passthrough,
              children: [
                child,
                _HiddenUsernameField(username: username),
              ],
            ),
    );
  }
}

/// Off-screen username so the saved password is tied to an account.
class _HiddenUsernameField extends StatelessWidget {
  final String username;

  const _HiddenUsernameField({required this.username});

  @override
  Widget build(BuildContext context) {
    return Offstage(
      child: ExcludeFocus(
        child: ExcludeSemantics(
          child: TextFormField(
            key: ValueKey(username),
            initialValue: username,
            autofillHints: const [AutofillHints.username],
          ),
        ),
      ),
    );
  }
}
