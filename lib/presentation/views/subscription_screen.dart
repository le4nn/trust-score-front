import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../../data/services/api_service.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final _cardController = TextEditingController();
  final _cvcController = TextEditingController();
  final _expMonthController = TextEditingController();
  final _expYearController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<Map<String, dynamic>> _plans = [];
  String? _selectedPlan;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final api = ApiService();
      final plans = await api.listPlans();
      setState(() {
        _plans = plans;
        _selectedPlan = plans.firstWhere((p) => p['id'] != 'free', orElse: () => plans.first)['id'] as String;
      });
    } catch (e) {
      setState(() { _error = 'Не удалось загрузить планы'; });
    } finally {
      setState(() { _loading = false; });
    }
  }

  Future<void> _onAddCard() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final vm = context.read<AuthViewModel>();
    final ok = await vm.addCard(
      cardNumber: _cardController.text.trim(),
      expMonth: int.tryParse(_expMonthController.text) ?? 1,
      expYear: int.tryParse(_expYearController.text) ?? DateTime.now().year,
      cvc: _cvcController.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Карта добавлена' : (vm.errorMessage ?? 'Ошибка'))),
    );
  }

  Future<void> _onSubscribe() async {
    if (_selectedPlan == null) return;
    final vm = context.read<AuthViewModel>();
    final ok = await vm.subscribe(_selectedPlan!);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Подписка активирована')),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Ошибка подписки')),
      );
    }
  }

  Future<void> _onUnsubscribe() async {
    final vm = context.read<AuthViewModel>();
    final ok = await vm.unsubscribePlan();
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Подписка отменена')),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Ошибка отмены')),
      );
    }
  }

  @override
  void dispose() {
    _cardController.dispose();
    _cvcController.dispose();
    _expMonthController.dispose();
    _expYearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Биллинг'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppConstants.primaryGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Способ оплаты', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),
                              Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    TextFormField(
                                      controller: _cardController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(labelText: 'Номер карты'),
                                      validator: (v) => (v == null || v.replaceAll(' ', '').length < 12) ? 'Введите корректный номер' : null,
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TextFormField(
                                            controller: _expMonthController,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(labelText: 'Месяц (MM)'),
                                            validator: (v) {
                                              final m = int.tryParse(v ?? '');
                                              if (m == null || m < 1 || m > 12) return '1-12';
                                              return null;
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: TextFormField(
                                            controller: _expYearController,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(labelText: 'Год (YYYY)'),
                                            validator: (v) => (int.tryParse(v ?? '') == null) ? 'Год' : null,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: TextFormField(
                                            controller: _cvcController,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(labelText: 'CVC'),
                                            validator: (v) => (v == null || v.length < 3) ? 'CVC' : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: FilledButton.icon(
                                        onPressed: _onAddCard,
                                        icon: const Icon(Icons.credit_card),
                                        label: const Text('Добавить карту'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('План подписки', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                value: _selectedPlan,
                                items: _plans
                                    .map((p) => DropdownMenuItem(
                                          value: p['id'] as String,
                                          child: Text('${p['name']} — ${p['price_usd']} USD/${p['interval']}'),
                                        ))
                                    .toList(),
                                onChanged: (v) => setState(() => _selectedPlan = v),
                                decoration: const InputDecoration(labelText: 'Выберите план'),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: _onSubscribe,
                                      child: const Text('Оформить подписку'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _onUnsubscribe,
                                      child: const Text('Отменить подписку'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
