import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'homescreen.dart';
import 'local_accounts.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _accent = Color(0xFF8BDCE8);
  static const _muted = Color(0xFFB8C8D9);

  bool _details = false;
  bool _registering = false;
  bool _busy = false;
  String? _error;
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _credentialForm = GlobalKey<FormState>();
  final _studentFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _middleInitialController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _ageController = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _nameController.dispose();
    _middleInitialController.dispose();
    _lastNameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  String get _studentName => [
    _nameController.text.trim(),
    if (_middleInitialController.text.trim().isNotEmpty)
      '${_middleInitialController.text.trim().toUpperCase()}.',
    _lastNameController.text.trim(),
  ].join(' ');

  void _continueRegistration() {
    if (!_studentFormKey.currentState!.validate()) return;
    setState(() => _details = false);
  }

  void _changeMode(bool register) {
    setState(() {
      _details = _registering = register;
      _username.clear();
      _password.clear();
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (_busy || !_credentialForm.currentState!.validate()) return;
    final username = _username.text;
    final password = _password.text;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      late final StudentAccount account;
      if (_registering) {
        var keep = false;
        if (await LocalAccounts.hasLegacyProgress(_studentName)) {
          if (!mounted) return;
          final choice = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Keep earlier progress?'),
              content: Text(
                'This device has learning progress saved under $_studentName. Link it to this account if it belongs to you.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Start fresh'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Keep my progress'),
                ),
              ],
            ),
          );
          if (choice == null) return;
          keep = choice;
        }
        account = await LocalAccounts.register(
          username: username,
          password: password,
          name: _studentName,
          age: _ageController.text.trim(),
          keepLegacyProgress: keep,
        );
      } else {
        account = await LocalAccounts.login(username, password);
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => HomeScreen.signedIn(account),
        ),
      );
    } on AccountError catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Could not access accounts on this device. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _credentials(BoxConstraints constraints) {
    final wide = constraints.maxWidth > constraints.maxHeight;
    final fields = [
      _studentField(
        label: 'Username',
        hint: 'Username',
        icon: Icons.person_outline,
        controller: _username,
        credential: true,
        textInputAction: TextInputAction.next,
        validator: (value) =>
            _registering && !LocalAccounts.validUsername(value ?? '')
            ? 'Use 3 to 32 letters, numbers, dots, dashes or underscores.'
            : _requiredName(value),
      ),
      _studentField(
        label: 'Password',
        hint: _registering ? 'At least 8 characters' : 'Password',
        icon: Icons.lock_outline,
        controller: _password,
        credential: true,
        secret: true,
        textInputAction: TextInputAction.done,
        validator: (value) =>
            value == null || value.isEmpty ? 'Required' : null,
      ),
    ];
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Container(
          key: const ValueKey('login-card'),
          constraints: const BoxConstraints(maxWidth: 540),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: _studentCardDecoration,
          child: Form(
            key: _credentialForm,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _studentTitle(large: false),
                const SizedBox(height: 8),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: fields.first),
                      const SizedBox(width: 12),
                      Expanded(child: fields.last),
                    ],
                  )
                else ...[
                  fields.first,
                  const SizedBox(height: 8),
                  fields.last,
                ],
                if (_error != null)
                  Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFFFB9B9)),
                  ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: Text(
                    _busy
                        ? 'Please wait...'
                        : _registering
                        ? 'Create account'
                        : 'Log in',
                  ),
                ),
                TextButton(
                  onPressed: _busy ? null : () => _changeMode(!_registering),
                  child: Text(
                    _registering
                        ? 'Back to login'
                        : 'Register a student account',
                    style: const TextStyle(color: _accent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF071426),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/home_screen/Picture10.png', fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x55031630), Color(0x66031630)],
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => !_details
                    ? _credentials(constraints)
                    : constraints.maxWidth > constraints.maxHeight
                    ? _studentLandscapePage(constraints)
                    : _studentPortraitPage(constraints),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _studentLandscapePage(BoxConstraints constraints) {
    const designWidth = 1855.0;
    const designHeight = 848.0;
    final pageHeight = constraints.maxWidth * designHeight / designWidth;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(
          child: SizedBox(
            width: constraints.maxWidth,
            height: pageHeight,
            child: FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                width: designWidth,
                height: designHeight,
                child: Stack(
                  children: [
                    Positioned(
                      left: 310,
                      top: 100,
                      width: 1235,
                      height: 590,
                      child: _studentLandscapeCard(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _studentLandscapeCard() {
    return Container(
      key: const ValueKey('login-card'),
      clipBehavior: Clip.antiAlias,
      decoration: _studentCardDecoration,
      child: Stack(
        children: [
          Positioned(
            right: 36,
            top: -30,
            child: Icon(
              Icons.hexagon_outlined,
              size: 170,
              color: _accent.withValues(alpha: 0.09),
            ),
          ),
          Positioned(
            left: -38,
            bottom: -48,
            child: Icon(
              Icons.hexagon_outlined,
              size: 130,
              color: _accent.withValues(alpha: 0.09),
            ),
          ),
          const Positioned(
            top: 29,
            left: 0,
            right: 0,
            child: Icon(
              Icons.school_rounded,
              size: 100,
              color: Color(0xFF51BDFB),
            ),
          ),
          Positioned(
            top: 132,
            left: 0,
            right: 0,
            child: Center(child: _studentTitle(large: true)),
          ),
          const Positioned(
            top: 207,
            left: 0,
            right: 0,
            child: Text(
              'Enter your details to create a local account.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 30),
            ),
          ),
          Positioned(
            left: 48,
            right: 48,
            top: 277,
            child: Form(
              key: _studentFormKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 330,
                    child: _studentField(
                      label: 'First name',
                      hint: 'First name',
                      icon: Icons.person_outline_rounded,
                      controller: _nameController,
                      large: true,
                      validator: _requiredName,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(width: 22),
                  SizedBox(
                    width: 190,
                    child: _studentField(
                      label: 'Middle initial',
                      hint: 'M.I.',
                      icon: Icons.font_download_outlined,
                      controller: _middleInitialController,
                      large: true,
                      maxLength: 1,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(width: 23),
                  SizedBox(
                    width: 355,
                    child: _studentField(
                      label: 'Last name',
                      hint: 'Last name',
                      icon: Icons.person_outline_rounded,
                      controller: _lastNameController,
                      large: true,
                      validator: _requiredName,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(width: 23),
                  SizedBox(
                    width: 190,
                    child: _studentField(
                      label: 'Age',
                      hint: 'Age',
                      icon: Icons.calendar_today_outlined,
                      controller: _ageController,
                      large: true,
                      age: true,
                      validator: _validAge,
                      textInputAction: TextInputAction.done,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 30,
            top: 22,
            child: TextButton(
              onPressed: () => _changeMode(false),
              child: const Text(
                'Back to login',
                style: TextStyle(color: _accent, fontSize: 28),
              ),
            ),
          ),
          Positioned(
            left: 94,
            right: 94,
            top: 445,
            child: _studentActionButton(large: true),
          ),
        ],
      ),
    );
  }

  Widget _studentPortraitPage(BoxConstraints constraints) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: (constraints.maxHeight - 40).clamp(0.0, double.infinity),
        ),
        child: Center(
          child: Container(
            key: const ValueKey('login-card'),
            constraints: const BoxConstraints(maxWidth: 500),
            padding: const EdgeInsets.all(20),
            decoration: _studentCardDecoration,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.school_rounded,
                  size: 70,
                  color: Color(0xFF51BDFB),
                ),
                const SizedBox(height: 8),
                Center(child: _studentTitle(large: false)),
                const SizedBox(height: 8),
                const Text(
                  'Enter your details to create a local account.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 14),
                ),
                const SizedBox(height: 24),
                Form(
                  key: _studentFormKey,
                  child: Column(
                    children: [
                      _studentField(
                        label: 'First name',
                        hint: 'First name',
                        icon: Icons.person_outline_rounded,
                        controller: _nameController,
                        validator: _requiredName,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _studentField(
                              label: 'Middle initial',
                              hint: 'M.I.',
                              icon: Icons.font_download_outlined,
                              controller: _middleInitialController,
                              maxLength: 1,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _studentField(
                              label: 'Age',
                              hint: 'Age',
                              icon: Icons.calendar_today_outlined,
                              controller: _ageController,
                              age: true,
                              validator: _validAge,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _studentField(
                        label: 'Last name',
                        hint: 'Last name',
                        icon: Icons.person_outline_rounded,
                        controller: _lastNameController,
                        validator: _requiredName,
                        textInputAction: TextInputAction.done,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _studentActionButton(large: false),
                TextButton(
                  onPressed: () => _changeMode(false),
                  child: const Text(
                    'Back to login',
                    style: TextStyle(color: _accent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration get _studentCardDecoration => BoxDecoration(
    color: const Color(0xF0041B37),
    borderRadius: BorderRadius.circular(48),
    border: Border.all(color: const Color(0xFF27DAFF), width: 3),
    boxShadow: const [
      BoxShadow(color: Color(0x99008CFF), blurRadius: 35),
      BoxShadow(
        color: Color(0x88000000),
        blurRadius: 30,
        offset: Offset(0, 15),
      ),
    ],
  );

  Widget _studentTitle({required bool large}) => Text.rich(
    TextSpan(
      children: [
        const TextSpan(
          text: 'Student ',
          style: TextStyle(color: Colors.white),
        ),
        TextSpan(
          text: _registering ? 'Registration' : 'Login',
          style: const TextStyle(color: Color(0xFF58DCFF)),
        ),
      ],
    ),
    style: TextStyle(
      fontSize: large ? 59 : 32,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
    ),
  );

  Widget _studentField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required TextInputAction textInputAction,
    bool large = false,
    bool age = false,
    bool credential = false,
    bool secret = false,
    int? maxLength,
    String? Function(String?)? validator,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (large)
        SizedBox(
          width: double.infinity,
          height: 32,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        )
      else
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      SizedBox(height: large ? 8 : 5),
      TextFormField(
        controller: controller,
        enabled: !_busy,
        obscureText: secret,
        autocorrect: !credential,
        enableSuggestions: !secret,
        keyboardType: age ? TextInputType.number : TextInputType.text,
        inputFormatters: [
          if (age) FilteringTextInputFormatter.digitsOnly,
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],
        textCapitalization: age || credential
            ? TextCapitalization.none
            : TextCapitalization.words,
        textInputAction: textInputAction,
        validator: validator,
        style: TextStyle(color: Colors.white, fontSize: large ? 28 : 16),
        cursorColor: _accent,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: _muted, fontSize: large ? 27 : 15),
          prefixIcon: Icon(
            icon,
            color: const Color(0xFF57DCFF),
            size: large ? 36 : 22,
          ),
          prefixIconConstraints: BoxConstraints(minWidth: large ? 78 : 45),
          filled: true,
          fillColor: const Color(0xFF172C48),
          contentPadding: EdgeInsets.symmetric(
            horizontal: large ? 16 : 10,
            vertical: large ? 28 : 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(large ? 31 : 16),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(large ? 31 : 16),
            borderSide: const BorderSide(color: Color(0xFF4E8FDB), width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(large ? 31 : 16),
            borderSide: const BorderSide(color: Color(0xFF6BEAFF), width: 3),
          ),
          errorStyle: TextStyle(fontSize: large ? 18 : 11),
        ),
      ),
    ],
  );

  Widget _studentActionButton({required bool large}) => Container(
    height: large ? 96 : 56,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF4AD5F4), Color(0xFF69E4F7)],
      ),
      borderRadius: BorderRadius.circular(large ? 50 : 28),
      boxShadow: const [
        BoxShadow(
          color: Color(0xAA00A7FF),
          blurRadius: 24,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _continueRegistration,
        borderRadius: BorderRadius.circular(large ? 50 : 28),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.arrow_forward_rounded,
              color: const Color(0xFF002B5B),
              size: large ? 38 : 24,
            ),
            SizedBox(width: large ? 22 : 10),
            Text(
              'Continue',
              style: TextStyle(
                color: const Color(0xFF002B5B),
                fontSize: large ? 31 : 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  String? _requiredName(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  String? _validAge(String? value) {
    final age = int.tryParse(value?.trim() ?? '');
    return age == null || age < 1 || age > 120 ? 'Enter a valid age' : null;
  }
}
