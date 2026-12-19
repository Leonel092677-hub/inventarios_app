import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../../estado/sesion_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _form = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  var _oculta = true;
  late final AnimationController _animacion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  )..forward();

  static final _patronCorreo = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  @override
  void dispose() {
    _correo.dispose();
    _clave.dispose();
    _animacion.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!(_form.currentState?.validate() ?? false)) return;

    final sesion = context.read<SesionProvider>();
    final entro = await sesion.entrar(_correo.text.trim(), _clave.text);

    // El widget pudo desmontarse mientras la API respondía.
    if (!mounted || !entro) return;
    context.go('/productos');
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              esquema.primaryContainer,
              esquema.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Spacing.xl),
              child: FadeTransition(
                opacity: _animacion,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _form,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(Icons.warehouse_outlined,
                            size: 56, color: esquema.primary),
                        const SizedBox(height: Spacing.lg),
                        Text('Inventarios',
                            textAlign: TextAlign.center,
                            style: texto.headlineSmall),
                        const SizedBox(height: Spacing.xs),
                        Text('Inicia sesión para continuar',
                            textAlign: TextAlign.center,
                            style: texto.bodySmall),
                        const SizedBox(height: Spacing.xxl),
                        AppTextField(
                          controlador: _correo,
                          etiqueta: 'Correo',
                          teclado: TextInputType.emailAddress,
                          prefijo: const Icon(Icons.alternate_email),
                          validator: (v) {
                            final t = (v ?? '').trim();
                            if (t.isEmpty) return 'Este campo es obligatorio';
                            if (!_patronCorreo.hasMatch(t)) {
                              return 'Escribe un correo válido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: Spacing.lg),
                        TextFormField(
                          controller: _clave,
                          obscureText: _oculta,
                          autovalidateMode:
                              AutovalidateMode.onUserInteraction,
                          decoration: InputDecoration(
                            labelText: 'Contraseña',
                            prefixIcon: const Icon(Icons.lock_outline),
                            // El diseño pone el ojo para mostrarla.
                            suffixIcon: IconButton(
                              tooltip: _oculta ? 'Mostrar' : 'Ocultar',
                              icon: Icon(
                                _oculta
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _oculta = !_oculta),
                            ),
                          ),
                          validator: (v) => (v ?? '').length < 6
                              ? 'Mínimo 6 caracteres'
                              : null,
                        ),
                        const SizedBox(height: Spacing.xl),
                        // El mensaje es el que escribió la API: si el
                        // servidor dice "Credenciales invalidas", eso se lee.
                        Consumer<SesionProvider>(
                          builder: (_, sesion, _) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (sesion.error != null) ...[
                                Text(
                                  sesion.error!,
                                  textAlign: TextAlign.center,
                                  style: texto.bodySmall?.copyWith(
                                    color: esquema.error,
                                  ),
                                ),
                                const SizedBox(height: Spacing.lg),
                              ],
                              AppButton(
                                texto: 'Iniciar sesión',
                                cargando: sesion.cargando,
                                onPressed: _entrar,
                              ),
                              const SizedBox(height: Spacing.md),
                              TextButton(
                                onPressed: sesion.cargando
                                    ? null
                                    : () {
                                        sesion.limpiarError();
                                        context.push('/login/registro');
                                      },
                                child: const Text('Crear cuenta'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
