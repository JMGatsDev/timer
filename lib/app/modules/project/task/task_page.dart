import 'package:asuka/asuka.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timer/app/core/ui/button_with_loader.dart';
import 'package:timer/app/core/ui/format_duration.dart';
import 'package:timer/app/modules/project/task/controller/task_controller.dart';
import 'package:timer/app/view_model/project_task_model.dart';
import 'package:validatorless/validatorless.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key, required this.controller, this.task});
  final TaskController controller;
  // preenchida quando a tela é aberta para editar
  final ProjectTaskModel? task;

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final _nameEC = TextEditingController();
  final _durationEC = TextEditingController();
  final _noteEC = TextEditingController();
  final _tagsEC = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    if (task != null) {
      _nameEC.text = task.name;
      _noteEC.text = task.note ?? '';
      _tagsEC.text = task.tags.join(', ');
    }
  }

  @override
  void dispose() {
    _nameEC.dispose();
    _durationEC.dispose();
    _noteEC.dispose();
    _tagsEC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final scheme = Theme.of(context).colorScheme;
    return BlocListener<TaskController, TaskStatus>(
      bloc: widget.controller,
      listener: (context, state) {
        if (state == TaskStatus.success) {
          Navigator.pop(context);
          AsukaSnackbar.success(widget.task == null
                  ? 'Task criada com sucesso'
                  : 'Task atualizada')
              .show();
        } else if (state == TaskStatus.failure) {
          AsukaSnackbar.alert('Erro ao salvar task').show();
        }
      },
      child: Scaffold(
        backgroundColor: scheme.surface,
        appBar: AppBar(
          elevation: 0,
          iconTheme: IconThemeData(color: scheme.onSurface),
          title: Text(
            widget.task == null ? 'Criar nova task' : 'Editar task',
            style: TextStyle(color: scheme.onSurface),
          ),
          backgroundColor: scheme.surface,
        ),
        body: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextFormField(
                  controller: _nameEC,
                  decoration: const InputDecoration(
                    label: Text('Nome da task'),
                    prefixIcon: Icon(Icons.task_alt),
                  ),
                  validator: Validatorless.required('Nome obrigatório'),
                ),
                SizedBox(
                  height: screenSize.height * 0.01,
                ),
                if (widget.task == null) ...[
                  TextFormField(
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    controller: _durationEC,
                    decoration: const InputDecoration(
                      label: Text('Duração em horas (ex.: 1,5)'),
                      prefixIcon: Icon(Icons.timer_outlined),
                      helperText: 'Use 0 para marcar o tempo com o cronômetro',
                    ),
                    validator: Validatorless.multiple([
                      Validatorless.required('Duração obrigatória'),
                      (value) => parseHoursToMinutes(value ?? '') == null
                          ? 'Informe as horas, ex.: 2 ou 1,5'
                          : null,
                    ]),
                  ),
                ],
                SizedBox(
                  height: screenSize.height * 0.01,
                ),
                TextFormField(
                  controller: _tagsEC,
                  decoration: const InputDecoration(
                    label: Text('Etiquetas (opcional)'),
                    prefixIcon: Icon(Icons.sell_outlined),
                    helperText: 'Separe por vírgula, ex.: reunião, código',
                  ),
                ),
                SizedBox(
                  height: screenSize.height * 0.01,
                ),
                TextFormField(
                  controller: _noteEC,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    label: Text('Observação (opcional)'),
                    prefixIcon: Icon(Icons.notes),
                  ),
                ),
                SizedBox(
                  height: screenSize.height * 0.01,
                ),
                SizedBox(
                  height: screenSize.height * 0.06,
                  width: screenSize.width,
                  child: ButtonWithLoader<TaskController, TaskStatus>(
                    bloc: widget.controller,
                    selector: (state) => state == TaskStatus.loading,
                    onPressed: () {
                      final formValid =
                          _formKey.currentState?.validate() ?? false;
                      if (formValid) {
                        // na edição só o nome muda; o tempo fica nas sessões
                        final minutes = widget.task == null
                            ? parseHoursToMinutes(_durationEC.text)!
                            : 0;
                        final note = _noteEC.text.trim();
                        // etiquetas sem repetição, em minúsculas
                        final tags = _tagsEC.text
                            .split(',')
                            .map((t) => t.trim().toLowerCase())
                            .where((t) => t.isNotEmpty)
                            .toSet()
                            .toList();
                        widget.controller.register(_nameEC.text, minutes,
                            note: note.isEmpty ? null : note, tags: tags);
                      }
                    },
                    label: 'Salvar',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
