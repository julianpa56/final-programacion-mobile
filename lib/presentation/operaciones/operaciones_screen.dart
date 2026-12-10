import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/operaciones_notifier.dart';
import '../../core/formato.dart';
import '../../domain/entidades.dart';
import '../../domain/enums.dart';
import '../widgets/estado_vacio.dart';
import 'nueva_operacion_screen.dart';

class OperacionesScreen extends ConsumerStatefulWidget {
  const OperacionesScreen({super.key});

  @override
  ConsumerState<OperacionesScreen> createState() => _OperacionesScreenState();
}

class _OperacionesScreenState extends ConsumerState<OperacionesScreen> {
  TipoOperacion? _filtroTipo;
  CasaDolar? _filtroCasa;

  Future<void> _confirmarYEliminar(BuildContext context, Operacion op) async {
    final notifier = ref.read(operacionesNotifierProvider.notifier);

    // Verificamos si eliminar esta operación genera inconsistencias
    final inconsistencias =
        await notifier.verificarInconsistenciasAlBorrar(op.id!);

    if (!context.mounted) return;

    if (inconsistencias.isNotEmpty) {
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 48),
          title: const Text('Advertencia de inconsistencia'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Eliminar esta compra dejará ventas posteriores sin stock suficiente:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...inconsistencias.map((inc) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• ${inc.toString()}', style: const TextStyle(fontSize: 13)),
                  )),
              const SizedBox(height: 12),
              const Text('¿Deseás eliminar la operación de todas formas?'),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.pop(ctx, false),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Eliminar de todos modos'),
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );

      if (confirmar == true) {
        await notifier.eliminarOperacion(op.id!);
      }
    } else {
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Eliminar operación'),
          content: Text(
            '¿Estás seguro de que querés eliminar esta ${op.tipo.etiqueta.toLowerCase()} de '
            '${Formato.dolares(op.cantidad)} ${op.casa.etiqueta}?',
          ),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.pop(ctx, false),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Eliminar'),
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );

      if (confirmar == true) {
        await notifier.eliminarOperacion(op.id!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final operacionesAsync = ref.watch(operacionesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis operaciones'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nueva operación'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const NuevaOperacionScreen(),
            ),
          );
        },
      ),
      body: Column(
        children: [
          // Filtros
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Todas'),
                  selected: _filtroTipo == null && _filtroCasa == null,
                  onSelected: (val) {
                    if (val) {
                      setState(() {
                        _filtroTipo = null;
                        _filtroCasa = null;
                      });
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Solo Compras'),
                  selected: _filtroTipo == TipoOperacion.compra,
                  onSelected: (val) {
                    setState(() {
                      _filtroTipo = val ? TipoOperacion.compra : null;
                    });
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Solo Ventas'),
                  selected: _filtroTipo == TipoOperacion.venta,
                  onSelected: (val) {
                    setState(() {
                      _filtroTipo = val ? TipoOperacion.venta : null;
                    });
                  },
                ),
                const SizedBox(width: 8),
                DropdownButton<CasaDolar?>(
                  value: _filtroCasa,
                  hint: const Text('Filtrar por casa'),
                  underline: const SizedBox.shrink(),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todas las casas')),
                    ...CasaDolar.values.map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.etiqueta)),
                    ),
                  ],
                  onChanged: (val) => setState(() => _filtroCasa = val),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: operacionesAsync.when(
              data: (operaciones) {
                var filtradas = operaciones;
                if (_filtroTipo != null) {
                  filtradas = filtradas.where((o) => o.tipo == _filtroTipo).toList();
                }
                if (_filtroCasa != null) {
                  filtradas = filtradas.where((o) => o.casa == _filtroCasa).toList();
                }

                if (filtradas.isEmpty) {
                  return EstadoVacio(
                    icono: Icons.receipt_long_outlined,
                    titulo: 'No hay operaciones registradas',
                    descripcion: 'Tocá en "Nueva operación" para registrar tu primera compra o venta de dólares.',
                    accion: FilledButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Registrar operación'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const NuevaOperacionScreen(),
                          ),
                        );
                      },
                    ),
                  );
                }

                // Las mostramos ordenadas de la más reciente a la más antigua para fácil lectura
                final ordenVisual = List<Operacion>.from(filtradas)
                  ..sort((a, b) => b.fecha.compareTo(a.fecha));

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: ordenVisual.length,
                  itemBuilder: (context, index) {
                    final op = ordenVisual[index];
                    final esCompra = op.tipo == TipoOperacion.compra;
                    final colorTipo = esCompra ? Colors.green : Colors.orange.shade800;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 0.8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colorTipo.withValues(alpha: 0.15),
                          child: Icon(
                            esCompra ? Icons.south_west : Icons.north_east,
                            color: colorTipo,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          '${op.tipo.etiqueta} ${op.casa.etiqueta}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              '${Formato.dolares(op.cantidad)} @ ${Formato.pesos(op.precio)}',
                              style: const TextStyle(fontSize: 13),
                            ),
                            Text(
                              Formato.fechaHora(op.fecha),
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              Formato.pesos(op.costoTotal),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: esCompra ? null : colorTipo,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              color: Theme.of(context).colorScheme.error,
                              onPressed: () => _confirmarYEliminar(context, op),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }
}

