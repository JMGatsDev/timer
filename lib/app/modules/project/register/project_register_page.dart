import 'package:asuka/asuka.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timer/app/core/ui/button_with_loader.dart';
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
    }
  }

  @override
  void dispose() {
    _nameEC.dispose();
    _estimateEC.dispose();
    _rateEC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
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
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            widget.project == null ? 'Criar Novo Projeto' : 'Editar Projeto',
            style: const TextStyle(color: Colors.black),
          ),
          backgroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.black),
          elevation: 0,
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
                    label: Text('Nome do projeto'),
                  ),
                  validator: Validatorless.required('Nome obrigatório'),
                ),
                SizedBox(
                  height: screenSize.height * 0.01,
                ),
                TextFormField(
                  controller: _estimateEC,
                  decoration: const InputDecoration(
                    label: Text('Estimativa de horas'),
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
                SizedBox(
                  height: screenSize.height * 0.01,
                ),
                TextFormField(
                  controller: _rateEC,
                  decoration: const InputDecoration(
                    label: Text('Valor por hora em R\$ (opcional)'),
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
                SizedBox(
                  height: screenSize.height * 0.01,
                ),
                SizedBox(
                  width: screenSize.width,
                  height: screenSize.height * 0.06,
                  child: ButtonWithLoader<ProjectRegisterController,
                      ProjectRegisterStatus>(
                    bloc: widget.controller,
                    selector: (state) => state == ProjectRegisterStatus.loading,
                    label: ('Salvar'),
                    onPressed: () async {
                      final formValid =
                          _formKey.currentState?.validate() ?? false;
                      if (formValid) {
                        final name = _nameEC.text;
                        final estimate = int.parse(_estimateEC.text);

                        final rateText = _rateEC.text.trim();
                        final hourlyRate = rateText.isEmpty
                            ? null
                            : double.parse(rateText.replaceAll(',', '.'));
                        await widget.controller.register(name, estimate,
                            projectId: widget.project?.id,
                            hourlyRate: hourlyRate);
                      }
                    },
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
