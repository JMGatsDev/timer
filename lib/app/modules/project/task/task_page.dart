import 'package:asuka/asuka.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timer/app/core/ui/button_with_loader.dart';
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
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    if (task != null) {
      _nameEC.text = task.name;
      // minutos -> horas, sem zeros sobrando ("1.5", "2")
      final hours = task.duration / 60;
      _durationEC.text = hours == hours.roundToDouble()
          ? '${hours.toInt()}'
          : hours.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '');
    }
  }

  /// Converte "1,5" ou "1.5" (horas) em minutos; null se inválido.
  int? _parseMinutes(String text) {
    final hours = double.tryParse(text.trim().replaceAll(',', '.'));
    if (hours == null || hours < 0) return null;
    return (hours * 60).round();
  }

  @override
  void dispose() {
    _nameEC.dispose();
    _durationEC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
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
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black),
          title: Text(
            widget.task == null ? 'Criar nova task' : 'Editar task',
            style: const TextStyle(color: Colors.black),
          ),
          backgroundColor: Colors.white,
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
                  ),
                  validator: Validatorless.required('Nome obrigatório'),
                ),
                SizedBox(
                  height: screenSize.height * 0.01,
                ),
                TextFormField(
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  controller: _durationEC,
                  decoration: const InputDecoration(
                    label: Text('Duração em horas (ex.: 1,5)'),
                    helperText: 'Use 0 para marcar o tempo com o cronômetro',
                  ),
                  validator: Validatorless.multiple([
                    Validatorless.required('Duração obrigatória'),
                    (value) => _parseMinutes(value ?? '') == null
                        ? 'Informe as horas, ex.: 2 ou 1,5'
                        : null,
                  ]),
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
                        final minutes = _parseMinutes(_durationEC.text)!;
                        widget.controller.register(_nameEC.text, minutes);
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
