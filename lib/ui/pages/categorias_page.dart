import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../estado/categorias_provider.dart';
import '../../estado/productos_provider.dart';
import '../../estado/sesion_provider.dart';
import '../molecules/app_snack_bar.dart';
import '../molecules/dialogo_confirmar.dart';
import '../molecules/esqueleto_carga.dart';
import '../organisms/estado_view.dart';
import '../templates/lista_template.dart';

/// Tabla maestra del catálogo. Solo el ADMIN ve los botones de crear,
/// editar y eliminar; el BODEGUERO entra y consulta.
class CategoriasPage extends StatelessWidget {
  const CategoriasPage({super.key});

  Future<void> _eliminar(
    BuildContext context,
    String id,
    String nombre,
  ) async {
    final seguro = await confirmar(
      context,
      titulo: '¿Eliminar categoría?',
      detalle: 'Se eliminará «$nombre». Esta acción no se puede deshacer.',
      aceptar: 'Eliminar',
      peligrosa: true,
    );

    if (!seguro || !context.mounted) return;

    final error = await context.read<CategoriasProvider>().eliminar(id);
    if (!context.mounted) return;

    showAppSnackBar(
      context,
      // Si la categoría tiene productos, la API responde 409 y este es
      // su mensaje: «No se puede eliminar: tiene productos».
      error ?? 'Categoría eliminada',
      esError: error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final categorias = context.watch<CategoriasProvider>();
    final productos = context.watch<ProductosProvider>();
    final puedeEditar = context.watch<SesionProvider>().puedeEditarCatalogo;
    final lista = categorias.todas;

    return ListaTemplate(
      titulo: 'Categorías',
      fab: puedeEditar
          ? FloatingActionButton(
              // Las tres pestañas viven a la vez en el IndexedStack: sin
              // una etiqueta propia, sus FAB chocan al abrir una ruta.
              heroTag: 'fab-categorias',
              onPressed: () => context.push('/categorias/nueva'),
              child: const Icon(Icons.add),
            )
          : null,
      hijo: switch (categorias) {
        CategoriasProvider(cargando: true) =>
          const EsqueletoLista(filas: 5, alto: 76, conAvatar: true),
        CategoriasProvider(error: final e?) => EstadoView.error(
            detalle: e,
            reintentar: categorias.recargar,
          ),
        _ when lista.isEmpty => EstadoView.vacio(
            titulo: 'Aún no hay categorías',
            detalle: 'Cuando crees la primera, aparecerá aquí.',
          ),
        _ => ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: Spacing.md),
            itemCount: lista.length,
            separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
            itemBuilder: (_, i) {
              final c = lista[i];
              final cuantos =
                  productos.todos.where((p) => p.categoriaId == c.id).length;

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.category)),
                  title: Text(c.nombre),
                  // El diseño muestra la descripción; si la categoría no
                  // tiene, se dice cuántos productos agrupa.
                  subtitle: Text(
                    c.descripcion?.trim().isNotEmpty == true
                        ? c.descripcion!
                        : (cuantos == 1 ? '1 producto' : '$cuantos productos'),
                  ),
                  trailing: puedeEditar
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Editar',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () =>
                                  context.push('/categorias/${c.id}'),
                            ),
                            IconButton(
                              tooltip: 'Eliminar',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () =>
                                  _eliminar(context, c.id, c.nombre),
                            ),
                          ],
                        )
                      // El BODEGUERO solo consulta: sin botones.
                      : const Icon(Icons.chevron_right),
                ),
              );
            },
          ),
      },
    );
  }
}
