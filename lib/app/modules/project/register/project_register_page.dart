import 'package:asuka/asuka.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timer/app/core/ui/button_with_loader.dart';
import 'package:timer/app/core/ui/project_colors.dart';
import 'package:timer/app/modules/project/register/controller/project_register_controller.dart';
import 'package:timer/app/view_model/project_model.dart';
import 'package:validatorless/validatorless.dart';

class ProjectRegisterPage extends StatefulWidget {
  const ProjectRegisterPage(
      {super.key, required this.controller, this.project});

  final ProjectRegisterController controller;
  // preenchido quando a tela é aberta para editar
  final ProjectModel? project;

  @override
  State<ProjectRegisterPage> createState() => _ProjectRegisterPageState();
}

class _ProjectRegisterPageState extends State<ProjectRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameEC = TextEditingController();
  final _estimateEC = TextEditingController();
  final _rateEC = TextEditingController();
  final _clientEC = TextEditingController();
  final _descriptionEC = TextEditingController();
  int? _color;
  DateTime? _deadline;

  @override
  void initState() {
    super.initState();
    final project = widget.project;
    if (project != null) {
      _nameEC.text = project.name;
      _estimateEC.text = '${project.estimate}';
      final rate = project.hourlyRate;
      if (rate != null) {
        _rateEC.text = rate.toStringAsFixed(2).replaceAll('.', ',');
      }
      _clientEC.text = project.client ?? '';
      _descriptionEC.text = project.description ?? '';
      _color = project.color;
      _deadline = project.deadline;
    }
  }

  @override
  void dispose() {
    _nameEC.dispose();
    _estimateEC.dispose();
    _rateEC.dispose();
    _clientEC.dispose();
    _descriptionEC.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (day != null) setState(() => _deadline = day);
  }

  String? _textOrNull(TextEditingController ec) {
    final text = ec.text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final rateText = _rateEC.text.trim();
    await widget.controller.save(
      editing: widget.project,
      name: _nameEC.text.trim(),
      estimate: int.parse(_estimateEC.text),
      hourlyRate:
          rateText.isEmpty ? null : double.parse(rateText.replaceAll(',', '.')),
      client: _textOrNull(_clientEC),
      description: _textOrNull(_descriptionEC),
      color: _color,
      deadline: _deadline,
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 12);
    final scheme = Theme.of(context).colorScheme;
    return BlocListener<ProjectRegisterController, ProjectRegisterStatus>(
      bloc: widget.controller,
      listener: (context, state) {
        switch (state) {
          case ProjectRegisterStatus.sucesso:
            AsukaSnackbar.success(widget.project == null
                    ? 'Projeto criado com sucesso'
                    : 'Projeto atualizado')
                .show();
            Navigator.pop(context);
            break;
          case ProjectRegisterStatus.failure:
            AsukaSnackbar.alert('Erro ao salvar projeto').show();
            break;
          default:
            break;
        }
      },
      child: Scaffold(
        backgroundColor: scheme.surface,
        appBar: AppBar(
          title: Text(
            widget.project == null ? 'Criar Novo Projeto' : 'Editar Projeto',
            style: TextStyle(color: scheme.onSurface),
          ),
          backgroundColor: scheme.surface,
          iconTheme: IconThemeData(color: scheme.onSurface),
          elevation: 0,
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(8.0),
            children: [
              TextFormField(
                controller: _nameEC,
                decoration: const InputDecoration(
                  label: Text('Nome do projeto'),
                  prefixIcon: Icon(Icons.work_outline),
                ),
                validator: Validatorless.required('Nome obrigatório'),
              ),
              gap,
              TextFormField(
                controller: _clientEC,
                decoration: const InputDecoration(
                  label: Text('Cliente (opcional)'),
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              gap,
              TextFormField(
                controller: _estimateEC,
                decoration: const InputDecoration(
                  label: Text('Estimativa de horas'),
                  prefixIcon: Icon(Icons.hourglass_bottom),
                ),
                keyboardType: TextInputType.number,
                validator: Validatorless.multiple(
                  [
                    Validatorless.required('Estimativa obrigatória'),
                    Validatorless.number('Use só números inteiros'),
                    (value) => (int.tryParse(value ?? '') ?? 0) <= 0
                        ? 'A estimativa precisa ser maior que zero'
                        : null,
                  ],
                ),
              ),
              gap,
              TextFormField(
                controller: _rateEC,
                decoration: const InputDecoration(
                  label: Text('Valor por hora em R\$ (opcional)'),
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  final text = (value ?? '').trim();
                  if (text.isEmpty) return null;
                  final rate = double.tryParse(text.replaceAll(',', '.'));
                  return rate == null || rate < 0
                      ? 'Informe um valor, ex.: 80 ou 72,50'
                      : null;
                },
              ),
              gap,
              TextFormField(
                controller: _descriptionEC,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  label: Text('Descrição (opcional)'),
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              gap,
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: Text(_deadline == null
                    ? 'Sem prazo de entrega'
                    : 'Prazo: ${formatDate(_deadline!)}'),
                onTap: _pickDeadline,
                trailing: _deadline == null
                    ? TextButton(
                        onPressed: _pickDeadline,
                        child: const Text('Definir'),
                      )
                    : IconButton(
                        tooltip: 'Remover prazo',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _deadline = null),
                      ),
              ),
              const Text('Cor'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final c in projectColors)
                    InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _color =
                          _color == c.toARGB32() ? null : c.toARGB32()),
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: c,
                        child: _color == c.toARGB32()
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: ButtonWithLoader<ProjectRegisterController,
                    ProjectRegisterStatus>(
                  bloc: widget.controller,
                  selector: (state) => state == ProjectRegisterStatus.loading,
                  label: 'Salvar',
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
