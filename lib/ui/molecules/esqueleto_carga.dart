import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';

/// El esqueleto de carga: bloques grises con la forma de las fichas que
/// están por llegar.
///
/// Un círculo girando no dice nada; esto dice «va a aparecer una lista de
/// fichas, con un título y una línea debajo», y además ocupa el mismo
/// sitio, así que la pantalla no salta cuando entran los datos de verdad.
class EsqueletoLista extends StatefulWidget {
  const EsqueletoLista({
    super.key,
    this.filas = 6,
    this.alto = 84,
    this.conAvatar = false,
  });

  /// Cuántas fichas falsas se dibujan.
  final int filas;

  /// Alto de cada ficha, para que calce con la que va a reemplazarla.
  final double alto;

  /// Las categorías llevan un círculo a la izquierda; los productos no.
  final bool conAvatar;

  @override
  State<EsqueletoLista> createState() => _EsqueletoListaState();
}

class _EsqueletoListaState extends State<EsqueletoLista>
    with SingleTickerProviderStateMixin {
  late final AnimationController _control = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  late final Animation<double> _latido = Tween<double>(
    begin: 0.45,
    end: 1,
  ).animate(CurvedAnimation(parent: _control, curve: Curves.easeInOut));

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Quien pidió al sistema menos animación no debería ver nada latir.
    final quieto = MediaQuery.disableAnimationsOf(context);

    final lista = ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: Spacing.md),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.filas,
      separatorBuilder: (_, _) => const SizedBox(height: Spacing.md),
      itemBuilder: (_, _) => _FichaEsqueleto(
        alto: widget.alto,
        conAvatar: widget.conAvatar,
      ),
    );

    return Semantics(
      label: 'Cargando',
      liveRegion: true,
      child: quieto
          ? lista
          : FadeTransition(opacity: _latido, child: lista),
    );
  }
}

class _FichaEsqueleto extends StatelessWidget {
  const _FichaEsqueleto({required this.alto, required this.conAvatar});

  final double alto;
  final bool conAvatar;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        height: alto,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Row(
            children: [
              if (conAvatar) ...[
                const _Bloque(ancho: 40, alto: 40, radio: 20),
                const SizedBox(width: Spacing.lg),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const _Bloque(ancho: 180, alto: 14),
                    const SizedBox(height: Spacing.sm),
                    const _Bloque(ancho: 110, alto: 11),
                  ],
                ),
              ),
              const _Bloque(ancho: 56, alto: 24, radio: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bloque extends StatelessWidget {
  const _Bloque({required this.ancho, required this.alto, this.radio = 6});

  final double ancho;
  final double alto;
  final double radio;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ancho,
      height: alto,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radio),
      ),
    );
  }
}
