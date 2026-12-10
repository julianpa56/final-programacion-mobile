import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/cotizaciones_notifier.dart';
import '../../application/operaciones_notifier.dart';
import '../../core/dinero.dart';
import '../../core/formato.dart';
import '../../domain/cartera/cartera_calculator.dart';
import '../../domain/enums.dart';

class NuevaOperacionScreen extends ConsumerStatefulWidget {
  const NuevaOperacionScreen({super.key});

  @override
  ConsumerState<NuevaOperacionScreen> createState() =>
      _NuevaOperacionScreenState();
}

class _NuevaOperacionScreenState extends ConsumerState<NuevaOperacionScreen> {
  final _formKey = GlobalKey<FormState>();
  TipoOperacion _tipo = TipoOperacion.compra;
  CasaDolar _casa = CasaDolar.blue;

  final _cantidadController = TextEditingController();
  final _precioController = TextEditingController();

  DateTime _fecha = DateTime.now();
  bool _guardando = false;

  @override
  void dispose() {
    _cantidadController.dispose();
    _precioController.dispose();
    super.dispose();
  }

  void _autocompletarPrecioActual() {
    final cotizaciones = ref.read(cotizacionesNotifierProvider).value ?? [];
    final cot = cotizaciones.firstWhere(
      (c) => c.casa == _casa,
      orElse: () => cotizaciones.first,
    );

    // Al comprar dólares, te cobran el precio de "venta".
    // Al vender dólares, te pagan el precio de "compra".
    final precioSugerido = _tipo == TipoOperacion.compra ? cot.venta : cot.compra;

    if (precioSugerido != null) {
      setState(() {
        _precioController.text = precioSugerido.aMonto.toStringAsFixed(2);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay cotización disponible para esta casa.'),
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final cantidadMonto = double.tryParse(_cantidadController.text.replaceAll(',', '.')) ?? 0;
    final precioMonto = double.tryParse(_precioController.text.replaceAll(',', '.')) ?? 0;

    final cantidad = Dinero.desdeMonto(cantidadMonto);
    final precio = Dinero.desdeMonto(precioMonto);

    setState(() => _guardando = true);

    try {
      await ref.read(operacionesNotifierProvider.notifier).crearOperacion(
            tipo: _tipo,
            casa: _casa,
            cantidad: cantidad,
            precio: precio,
            fecha: _fecha,
          );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_tipo.etiqueta} de ${Formato.dolares(cantidad)} ${_casa.etiqueta} guardada.',
            ),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final operaciones = ref.watch(operacionesNotifierProvider).value ?? [];
    const calc = CarteraCalculator();
    final stockDisponible = calc.calcularStockDisponible(
      operaciones: operaciones,
      casa: _casa,
      hastaFecha: _fecha,
    );

    final cantidadMonto = double.tryParse(_cantidadController.text.replaceAll(',', '.')) ?? 0;
    final precioMonto = double.tryParse(_precioController.text.replaceAll(',', '.')) ?? 0;
    final totalEstimado = (cantidadMonto > 0 && precioMonto > 0)
        ? Dinero(costoEnCentavos(Dinero.desdeMonto(cantidadMonto).centavos, Dinero.desdeMonto(precioMonto).centavos))
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva operación'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Selector Compra / Venta
              SegmentedButton<TipoOperacion>(
                segments: const [
                  ButtonSegment(
                    value: TipoOperacion.compra,
                    label: Text('Compra'),
                    icon: Icon(Icons.add_shopping_cart),
                  ),
                  ButtonSegment(
                    value: TipoOperacion.venta,
                    label: Text('Venta'),
                    icon: Icon(Icons.sell_outlined),
                  ),
                ],
                selected: {_tipo},
                onSelectionChanged: (set) {
                  setState(() {
                    _tipo = set.first;
                  });
                },
              ),
              const SizedBox(height: 20),

              // Selector Casa
              DropdownButtonFormField<CasaDolar>(
                initialValue: _casa,
                decoration: const InputDecoration(
                  labelText: 'Tipo de dólar',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.monetization_on_outlined),
                ),
                items: CasaDolar.values.map((c) {
                  return DropdownMenuItem(value: c, child: Text(c.etiqueta));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _casa = val);
                },
              ),
              const SizedBox(height: 12),

              // Indicador de Stock Disponible si es Venta
              if (_tipo == TipoOperacion.venta)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 20, color: Theme.of(context).colorScheme.onSecondaryContainer),
                      const SizedBox(width: 10),
                      Text(
                        'Stock disponible: ${Formato.dolares(stockDisponible)} ${_casa.etiqueta}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // Cantidad (USD)
              TextFormField(
                controller: _cantidadController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Cantidad (USD)',
                  prefixText: 'USD ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                onChanged: (_) => setState(() {}),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Ingresá una cantidad.';
                  final n = double.tryParse(val.replaceAll(',', '.'));
                  if (n == null || n <= 0) return 'La cantidad debe ser mayor a 0.';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Precio (ARS) + Botón Usar cotización actual
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _precioController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Precio por USD',
                        prefixText: r'$ ',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.price_check),
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Ingresá el precio.';
                        final n = double.tryParse(val.replaceAll(',', '.'));
                        if (n == null || n <= 0) return 'El precio debe ser mayor a 0.';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    ),
                    icon: const Icon(Icons.bolt),
                    label: const Text('Precio actual'),
                    onPressed: _autocompletarPrecioActual,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Fecha
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Fecha de la operación'),
                subtitle: Text(Formato.fechaHora(_fecha)),
                trailing: TextButton(
                  child: const Text('Cambiar'),
                  onPressed: () async {
                    final seleccionada = await showDatePicker(
                      context: context,
                      initialDate: _fecha,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 1)),
                    );
                    if (seleccionada != null) {
                      setState(() {
                        _fecha = DateTime(
                          seleccionada.year,
                          seleccionada.month,
                          seleccionada.day,
                          _fecha.hour,
                          _fecha.minute,
                        );
                      });
                    }
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Total Estimado
              if (totalEstimado != null)
                Card(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Monto total en pesos:', style: Theme.of(context).textTheme.titleSmall),
                        Text(
                          Formato.pesos(totalEstimado),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // Botón Guardar
              FilledButton(
                onPressed: _guardando ? null : _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _guardando
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_tipo == TipoOperacion.compra ? 'Registrar Compra' : 'Registrar Venta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

