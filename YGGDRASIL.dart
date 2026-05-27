import 'package:flutter/material.dart';

void main() => runApp(const YggdrasilRoot());

String money(double value) => '\$${value.toStringAsFixed(2)}';

String shortDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';
}

class YggdrasilRoot extends StatefulWidget {
  const YggdrasilRoot({super.key});

  @override
  State<YggdrasilRoot> createState() => _YggdrasilRootState();
}

class _YggdrasilRootState extends State<YggdrasilRoot> {
  bool darkMode = false;

  void toggleTheme() {
    setState(() => darkMode = !darkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yggdrasil',
      debugShowCheckedModeBanner: false,
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF00A9C7),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF00D9FF),
        brightness: Brightness.dark,
      ),
      home: LoginPage(
        darkMode: darkMode,
        onToggleTheme: toggleTheme,
      ),
    );
  }
}

/* =========================
   MODELOS
========================= */

class Cuenta {
  Cuenta({required this.nombre, required this.saldo});

  final String nombre;
  double saldo;
}

class MetaAhorro {
  MetaAhorro({
    required this.id,
    required this.nombre,
    required this.metaTotal,
    required this.fechaLimite,
    this.ahorrado = 0,
  });

  final String id;
  final String nombre;
  final double metaTotal;
  final DateTime fechaLimite;
  double ahorrado;

  double get progreso {
    if (metaTotal <= 0) return 0;
    return (ahorrado / metaTotal).clamp(0, 1);
  }
}

class Factura {
  Factura({
    required this.id,
    required this.servicio,
    required this.monto,
    required this.vencimiento,
    this.pagada = false,
  });

  final String id;
  final String servicio;
  final double monto;
  final DateTime vencimiento;
  bool pagada;
}

class Transaccion {
  Transaccion({
    required this.descripcion,
    required this.monto,
    required this.fecha,
    required this.tipo,
  });

  final String descripcion;
  final double monto;
  final DateTime fecha;
  final String tipo;
}

/* =========================
   LOGIN / REGISTRO
========================= */

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.darkMode,
    required this.onToggleTheme,
  });

  final bool darkMode;
  final VoidCallback onToggleTheme;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController(text: '');
  final emailController = TextEditingController(text: '');
  final passwordController = TextEditingController(text: '');

  bool loading = false;
  bool registerMode = false;
  bool hidePassword = true;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);
    await Future.delayed(const Duration(milliseconds: 650));

    if (!mounted) return;
    setState(() => loading = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(
          userName: registerMode ? nameController.text.trim() : 'Julio',
          darkMode: widget.darkMode,
          onToggleTheme: widget.onToggleTheme,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = registerMode ? 'Crear cuenta' : 'Iniciar sesión';

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: widget.darkMode ? 'Modo claro' : 'Modo oscuro',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.darkMode ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.account_balance_wallet,
                        size: 70,
                        color: Color(0xFF00A9C7),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Yggdrasil',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(title),
                      const SizedBox(height: 24),
                      if (registerMode) ...[
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nombre',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) {
                              return 'Ingresa tu nombre';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Correo electrónico',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) return 'Ingresa tu correo';
                          if (!text.contains('@')) return 'Correo inválido';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: passwordController,
                        obscureText: hidePassword,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() => hidePassword = !hidePassword);
                            },
                            icon: Icon(
                              hidePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if ((value ?? '').length < 6) {
                            return 'Mínimo 6 caracteres';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          onPressed: loading ? null : submit,
                          child: loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(registerMode ? 'Registrarme' : 'Entrar'),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() => registerMode = !registerMode);
                        },
                        child: Text(
                          registerMode
                              ? 'Ya tengo cuenta'
                              : 'Crear una cuenta nueva',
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
    );
  }
}

/* =========================
   APP PRINCIPAL
========================= */

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.userName,
    required this.darkMode,
    required this.onToggleTheme,
  });

  final String userName;
  final bool darkMode;
  final VoidCallback onToggleTheme;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  final cuentas = [
    Cuenta(nombre: 'Cuenta principal', saldo: 8500),
    Cuenta(nombre: 'Cuenta ahorro', saldo: 15000),
  ];

  final metas = [
    MetaAhorro(
      id: '1',
      nombre: 'Vacaciones',
      metaTotal: 20000,
      ahorrado: 5000,
      fechaLimite: DateTime(2026, 12, 20),
    ),
    MetaAhorro(
      id: '2',
      nombre: 'Laptop nueva',
      metaTotal: 18000,
      ahorrado: 7200,
      fechaLimite: DateTime(2026, 9, 15),
    ),
  ];

  final facturas = [
    Factura(
      id: '1',
      servicio: 'Internet',
      monto: 599,
      vencimiento: DateTime(2026, 10, 25),
    ),
    Factura(
      id: '2',
      servicio: 'Electricidad',
      monto: 820,
      vencimiento: DateTime(2026, 10, 30),
    ),
  ];

  final historial = <Transaccion>[
    Transaccion(
      descripcion: 'Depósito inicial',
      monto: 8500,
      fecha: DateTime(2026, 5, 20),
      tipo: 'Ingreso',
    ),
    Transaccion(
      descripcion: 'Ahorro programado',
      monto: 5000,
      fecha: DateTime(2026, 5, 22),
      tipo: 'Meta',
    ),
  ];

  double get totalSaldo => cuentas.fold(0, (sum, item) => sum + item.saldo);

  double get totalMetas => metas.fold(0, (sum, item) => sum + item.ahorrado);

  double get totalFacturasPendientes {
    return facturas
        .where((item) => !item.pagada)
        .fold(0, (sum, item) => sum + item.monto);
  }

  void addHistory(String descripcion, double monto, String tipo) {
    historial.insert(
      0,
      Transaccion(
        descripcion: descripcion,
        monto: monto,
        fecha: DateTime.now(),
        tipo: tipo,
      ),
    );
  }

  String? transferir(Cuenta origen, Cuenta destino, double monto) {
    if (origen == destino) return 'Elige cuentas diferentes';
    if (monto <= 0) return 'Ingresa un monto válido';
    if (origen.saldo < monto) return 'Saldo insuficiente';

    setState(() {
      origen.saldo -= monto;
      destino.saldo += monto;
      addHistory(
        'Transferencia: ${origen.nombre} → ${destino.nombre}',
        monto,
        'Transferencia',
      );
    });

    return null;
  }

  String? pagarFactura(Factura factura) {
    final cuenta = cuentas.first;

    if (factura.pagada) return 'Esta factura ya está pagada';
    if (cuenta.saldo < factura.monto) return 'Saldo insuficiente';

    setState(() {
      cuenta.saldo -= factura.monto;
      factura.pagada = true;
      addHistory('Pago de ${factura.servicio}', factura.monto, 'Factura');
    });

    return null;
  }

  void abonarMeta(MetaAhorro meta, double monto) {
    if (monto <= 0) return;

    setState(() {
      meta.ahorrado = (meta.ahorrado + monto).clamp(0, meta.metaTotal);
      addHistory('Abono a meta: ${meta.nombre}', monto, 'Meta');
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        userName: widget.userName,
        totalSaldo: totalSaldo,
        totalMetas: totalMetas,
        totalFacturasPendientes: totalFacturasPendientes,
        historial: historial,
      ),
      MetasPage(metas: metas, onAbonar: abonarMeta),
      TransferPage(cuentas: cuentas, onTransferir: transferir),
      FacturasPage(facturas: facturas, onPagar: pagarFactura),
      HistorialPage(historial: historial),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yggdrasil'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: widget.darkMode ? 'Modo claro' : 'Modo oscuro',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.darkMode ? Icons.light_mode : Icons.dark_mode),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => LoginPage(
                    darkMode: widget.darkMode,
                    onToggleTheme: widget.onToggleTheme,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(index: currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (value) {
          setState(() => currentIndex = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings),
            label: 'Metas',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz),
            label: 'Transferir',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Facturas',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Historial',
          ),
        ],
      ),
    );
  }
}

/* =========================
   DASHBOARD
========================= */

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.userName,
    required this.totalSaldo,
    required this.totalMetas,
    required this.totalFacturasPendientes,
    required this.historial,
  });

  final String userName;
  final double totalSaldo;
  final double totalMetas;
  final double totalFacturasPendientes;
  final List<Transaccion> historial;

  @override
  Widget build(BuildContext context) {
    final chartValues = [
      totalSaldo,
      totalMetas,
      totalFacturasPendientes,
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Hola, $userName',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          'Resumen de tus finanzas',
          style: TextStyle(color: Theme.of(context).colorScheme.secondary),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SummaryCard(
              title: 'Saldo total',
              value: money(totalSaldo),
              icon: Icons.account_balance_wallet,
            ),
            SummaryCard(
              title: 'Ahorrado',
              value: money(totalMetas),
              icon: Icons.savings,
            ),
            SummaryCard(
              title: 'Por pagar',
              value: money(totalFacturasPendientes),
              icon: Icons.receipt_long,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 220,
              child: FinanceBarChart(values: chartValues),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Últimos movimientos',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (historial.isEmpty)
          const Card(
            elevation: 0,
            child: ListTile(title: Text('Todavía no hay movimientos')),
          )
        else
          ...historial.take(3).map(
                (item) => Card(
                  elevation: 0,
                  child: ListTile(
                    leading: const Icon(Icons.payments_outlined),
                    title: Text(item.descripcion),
                    subtitle: Text('${item.tipo} · ${shortDate(item.fecha)}'),
                    trailing: Text(
                      money(item.monto),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
      ],
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(title),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FinanceBarChart extends StatelessWidget {
  const FinanceBarChart({super.key, required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: FinanceBarChartPainter(
        values: values,
        colors: [
          Theme.of(context).colorScheme.primary,
          Colors.green,
          Colors.orange,
        ],
        textColor: Theme.of(context).colorScheme.onSurface,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class FinanceBarChartPainter extends CustomPainter {
  FinanceBarChartPainter({
    required this.values,
    required this.colors,
    required this.textColor,
  });

  final List<double> values;
  final List<Color> colors;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    final labels = ['Saldo', 'Ahorro', 'Facturas'];
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final barWidth = size.width / 8;
    final gap = size.width / 6;
    final baseY = size.height - 36;

    final axisPaint = Paint()
      ..color = textColor.withValues(alpha: 0.25)
      ..strokeWidth = 1;

    canvas.drawLine(Offset(12, baseY), Offset(size.width - 12, baseY), axisPaint);

    for (int i = 0; i < values.length; i++) {
      final normalized = maxValue == 0 ? 0 : values[i] / maxValue;
      final barHeight = normalized * (size.height - 72);
      final left = gap * (i + 1) - barWidth / 2;
      final top = baseY - barHeight;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        const Radius.circular(8),
      );

      final paint = Paint()..color = colors[i];
      canvas.drawRRect(rect, paint);

      final labelPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(color: textColor, fontSize: 12),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      labelPainter.paint(
        canvas,
        Offset(left + barWidth / 2 - labelPainter.width / 2, baseY + 8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant FinanceBarChartPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}

/* =========================
   METAS
========================= */

class MetasPage extends StatelessWidget {
  const MetasPage({
    super.key,
    required this.metas,
    required this.onAbonar,
  });

  final List<MetaAhorro> metas;
  final void Function(MetaAhorro meta, double monto) onAbonar;

  Future<double?> askAmount(BuildContext context) async {
    final controller = TextEditingController();

    final result = await showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Abonar a meta'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Monto',
              prefixText: '\$ ',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, double.tryParse(controller.text));
              },
              child: const Text('Abonar'),
            ),
          ],
        );
      },
    );

    controller.dispose();
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: metas.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final meta = metas[index];

        return Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meta.nombre,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('${money(meta.ahorrado)} de ${money(meta.metaTotal)}'),
                const SizedBox(height: 12),
                LinearProgressIndicator(value: meta.progreso),
                const SizedBox(height: 8),
                Text('Fecha límite: ${shortDate(meta.fechaLimite)}'),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () async {
                      final amount = await askAmount(context);
                      if (amount == null) return;
                      onAbonar(meta, amount);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Abonar'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/* =========================
   TRANSFERENCIAS
========================= */

class TransferPage extends StatefulWidget {
  const TransferPage({
    super.key,
    required this.cuentas,
    required this.onTransferir,
  });

  final List<Cuenta> cuentas;
  final String? Function(Cuenta origen, Cuenta destino, double monto)
      onTransferir;

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  final amountController = TextEditingController();

  late Cuenta origen = widget.cuentas.first;
  late Cuenta destino = widget.cuentas.last;

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  void submit() {
    final amount = double.tryParse(amountController.text) ?? 0;
    final error = widget.onTransferir(origen, destino, amount);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Transferencia realizada')),
    );

    if (error == null) amountController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final cuenta in widget.cuentas)
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.account_balance),
              title: Text(cuenta.nombre),
              subtitle: const Text('Saldo disponible'),
              trailing: Text(
                money(cuenta.saldo),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        const SizedBox(height: 16),
        DropdownButtonFormField<Cuenta>(
          initialValue: origen,
          decoration: const InputDecoration(
            labelText: 'Cuenta origen',
            border: OutlineInputBorder(),
          ),
          items: widget.cuentas.map((cuenta) {
            return DropdownMenuItem(value: cuenta, child: Text(cuenta.nombre));
          }).toList(),
          onChanged: (value) {
            if (value != null) setState(() => origen = value);
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<Cuenta>(
          initialValue: destino,
          decoration: const InputDecoration(
            labelText: 'Cuenta destino',
            border: OutlineInputBorder(),
          ),
          items: widget.cuentas.map((cuenta) {
            return DropdownMenuItem(value: cuenta, child: Text(cuenta.nombre));
          }).toList(),
          onChanged: (value) {
            if (value != null) setState(() => destino = value);
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Monto',
            prefixText: '\$ ',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: submit,
          icon: const Icon(Icons.swap_horiz),
          label: const Text('Transferir'),
        ),
      ],
    );
  }
}

/* =========================
   FACTURAS
========================= */

class FacturasPage extends StatelessWidget {
  const FacturasPage({
    super.key,
    required this.facturas,
    required this.onPagar,
  });

  final List<Factura> facturas;
  final String? Function(Factura factura) onPagar;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: facturas.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final factura = facturas[index];

        return Card(
          elevation: 0,
          child: ListTile(
            leading: Icon(
              factura.pagada ? Icons.check_circle : Icons.receipt_long,
              color: factura.pagada ? Colors.green : null,
            ),
            title: Text(factura.servicio),
            subtitle: Text('Vence: ${shortDate(factura.vencimiento)}'),
            trailing: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  money(factura.monto),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: factura.pagada
                      ? null
                      : () {
                          final error = onPagar(factura);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(error ?? 'Factura pagada'),
                            ),
                          );
                        },
                  child: Text(factura.pagada ? 'Pagada' : 'Pagar'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/* =========================
   HISTORIAL
========================= */

class HistorialPage extends StatelessWidget {
  const HistorialPage({super.key, required this.historial});

  final List<Transaccion> historial;

  @override
  Widget build(BuildContext context) {
    if (historial.isEmpty) {
      return const Center(child: Text('Todavía no hay movimientos'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: historial.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = historial[index];

        return Card(
          elevation: 0,
          child: ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: Text(item.descripcion),
            subtitle: Text('${item.tipo} · ${shortDate(item.fecha)}'),
            trailing: Text(
              money(item.monto),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }
}