# ⏱️ Job Timer

App Flutter para **controlar as horas gastas em projetos**: você cadastra o projeto com uma estimativa de horas, registra as tasks feitas e acompanha num gráfico quanto do tempo já foi usado.

<!-- Prints: adicionar imagens em docs/prints/ e descomentar
<p align="center">
  <img src="docs/prints/login.png" width="230">
  <img src="docs/prints/projetos.png" width="230">
  <img src="docs/prints/detalhe.png" width="230">
</p>
-->

## ✨ Funcionalidades
- **Login com Google** (Firebase Authentication)
- **Cadastro de projetos** com estimativa de horas
- **Tasks por projeto**, com nome e duração
- **Gráfico de pizza** comparando horas usadas e horas estimadas
- **Finalizar projetos** e filtrar a lista por status (em andamento / finalizado)
- **Funciona offline:** os dados ficam salvos no aparelho com o banco local **Isar**

## 🛠️ Tecnologias
| Área | Pacotes |
|---|---|
| Rotas e injeção de dependência | `flutter_modular` |
| Gerência de estado | `bloc`, `flutter_bloc` (Cubit), `equatable` |
| Banco local | `isar`, `isar_flutter_libs`, `path_provider` |
| Autenticação | `firebase_auth`, `google_sign_in` |
| Interface | `fl_chart`, `asuka`, `validatorless` |

## 🧱 Arquitetura
Modular, em camadas:

```
lib/app/
├── core/          # banco de dados (Isar), falhas e UI compartilhada
├── entities/      # Project, ProjectTask, ProjectStatus (coleções do Isar)
├── view_model/    # modelos usados pelas telas
├── repositories/  # acesso ao Isar
├── services/      # regras de negócio (auth, projetos)
└── modules/       # splash, login, home, project (register, detail, task)
```

Cada módulo tem a própria configuração no **Flutter Modular** e um **controller (Cubit) + state** com Bloc.

## ▶️ Como rodar
Pré-requisitos: Flutter (Dart ≥ 3.4) e uma conta no Firebase.

1. Crie um projeto no Firebase, ative o **login com Google** e conecte o app:
   ```bash
   flutterfire configure
   ```
2. Gere o código do Isar e rode:
   ```bash
   flutter pub get
   dart run build_runner build -d
   flutter run
   ```

## 📚 O que aprendi
Projeto da Academia do Flutter. Pratiquei **Flutter Modular**, **Bloc/Cubit**, persistência local com **Isar** (com dados offline) e gráficos com **fl_chart**.

---
Desenvolvido por **João Marcos Gatis**. [Portfólio](https://jmgatsdev.github.io) · [LinkedIn](https://www.linkedin.com/in/joaomarcosgatis/)
