# ⏱️ Job Timer

App Flutter (Android) para **controlar as horas gastas em projetos**: cadastre o projeto com uma estimativa de horas, marque o tempo das tasks com cronômetro ou à mão e acompanhe quanto já foi usado, quanto falta e quanto foi faturado.

<p align="center">
  <img src="docs/prints/home.jpg" width="230" alt="Home com os projetos e o cronômetro rodando">
  <img src="docs/prints/detalhe.jpg" width="230" alt="Detalhe do projeto com gráfico e tasks">
  <img src="docs/prints/sessoes.jpg" width="230" alt="Sessões de tempo da task">
</p>
<p align="center">
  <img src="docs/prints/resumo.jpg" width="230" alt="Resumo do mês por projeto e etiqueta">
  <img src="docs/prints/widget.jpg" width="230" alt="Widget na tela inicial com o cronômetro">
  <img src="docs/prints/configuracoes.jpg" width="230" alt="Configurações de lembretes e tema">
</p>

Mais telas e detalhes na [página do projeto no meu portfólio](https://jmgatsdev.github.io/#/projeto/timer).

## ✨ Funcionalidades

**Registro de tempo**
- **Cronômetro por task**, que continua contando com o app fechado
- **Notificação fixa** com o tempo correndo e botão **Pausar**
- **Sessões**: cada início e parada fica registrado com data e hora; dá para **lançar tempo à mão** e excluir sessões
- **Widget na tela inicial** com o cronômetro em andamento
- Atalho **"Continuar de onde parou"** na tela inicial do app

**Projetos**
- Estimativa de horas, **cliente**, **descrição**, **cor** e **prazo de entrega**
- **Valor por hora**, com o total faturado e o valor da estimativa
- Status **em andamento**, **pausado** e **finalizado** (dá para reabrir)
- **Busca** por nome ou cliente e **ordenação** (mais recente, nome, prazo, mais horas)
- Gráfico de pizza com horas usadas × restantes e aviso quando passa da estimativa

**Tasks**
- Marcar como **concluída**, **observação** e **etiquetas** (ex.: reunião, código)

**Relatórios**
- **Resumo semanal e mensal**: horas por dia, por projeto e por etiqueta
- **Exportação em CSV** pelo compartilhamento do Android (abre no Excel e no Google Sheets)

**Lembretes e aparência**
- **Lembrete diário** para registrar as horas e **aviso de prazo** no dia anterior
- Interface em **Material 3**, com **modo escuro** (Sistema, Claro ou Escuro)

**Conta e dados**
- **Login com Google** (Firebase Authentication); cada conta vê só os próprios projetos
- **Funciona offline:** os dados ficam no aparelho, no banco local **Isar**

## 🛠️ Tecnologias
| Área | Pacotes |
|---|---|
| Rotas e injeção de dependência | `flutter_modular` |
| Gerência de estado | `bloc`, `flutter_bloc` (Cubit), `equatable` |
| Banco local | `isar_community`, `isar_community_flutter_libs`, `path_provider` |
| Autenticação | `firebase_auth`, `google_sign_in` |
| Notificações e lembretes | `flutter_local_notifications`, `timezone` |
| Widget da tela inicial | `home_widget` (+ `AppWidgetProvider` em Kotlin) |
| Preferências e compartilhamento | `shared_preferences`, `share_plus` |
| Interface | Material 3, `fl_chart`, `asuka`, `validatorless` |

## 🧱 Arquitetura
Modular, em camadas:

```
lib/app/
├── core/          # banco (Isar), notificações, preferências e UI compartilhada (tema claro/escuro)
├── entities/      # Project, ProjectTask, TaskSession, ProjectStatus (coleções do Isar)
├── view_model/    # modelos usados pelas telas
├── repositories/  # acesso ao Isar
├── services/      # regras de negócio (auth, projetos, cronômetro, lembretes)
└── modules/       # splash, login, home, project (register, detail, task), report, settings
```

Cada módulo tem a própria configuração no **Flutter Modular** e, nas telas principais, um **controller (Cubit) + state** com Bloc.

## ▶️ Como rodar
Pré-requisitos: Flutter (Dart ≥ 3.4.4), Android SDK com a plataforma **Android 37** e uma conta no Firebase. O app roda só no Android.

1. Crie um projeto no Firebase, ative o **login com Google** e conecte o app:
   ```bash
   flutterfire configure
   ```
   Cadastre no Firebase o **SHA-1** do seu keystore de debug (sem ele o login falha com `ApiException: 10`):
   ```bash
   keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android
   ```
2. Gere o código do Isar e rode:
   ```bash
   flutter pub get
   dart run build_runner build -d
   flutter run
   ```

## 📚 O que aprendi
Projeto que começou na Academia do Flutter e foi evoluindo. Pratiquei **Flutter Modular**, **Bloc/Cubit**, persistência local com **Isar** (dados offline e relacionamentos), **notificações agendadas**, **widget nativo de tela inicial**, gráficos com **fl_chart** e **tema claro/escuro**.

---
Desenvolvido por **João Marcos Gatis**. [Portfólio](https://jmgatsdev.github.io) · [LinkedIn](https://www.linkedin.com/in/joaomarcosgatis/)
