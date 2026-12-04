# Estuda+ — projeto acadêmico Android
O Estuda+ é um aplicativo Flutter para apoiar a rotina de estudos. Ele permite cadastrar e acompanhar tarefas, com opções para criar, editar, concluir e excluir atividades. Também oferece uma busca de livros na Open Library, com resultados guardados em cache para consulta quando a rede falha. Além disso, tem uma área de câmera para fotografar a capa de um livro e visualizar a imagem temporariamente; o app não envia a foto para servidores.

Preparação (Windows / PowerShell)
1. Instale Flutter estável, Android Studio com Android SDK e um emulador, um JDK compatível com a configuração Gradle do projeto, Node.js e Firebase CLI. No PowerShell, confira as ferramentas e aceite as licenças do Android SDK:

   ```powershell
   flutter doctor -v
   flutter doctor --android-licenses
   flutter devices
   npm install -g firebase-tools
   ```

   Abra o emulador Android e, na raiz do projeto, instale as dependências Flutter:

   ```powershell
   flutter pub get
   ```

   A infraestrutura Android já está configurada no projeto; siga as etapas abaixo sem gerar novamente os arquivos Android.

2. O projeto está configurado para o Firebase `estuda-mobile`, com o pacote Android `br.com.estuda.estuda_mobile`. A configuração do Google Services já está aplicada em `android/settings.gradle.kts` e `android/app/build.gradle.kts`; o arquivo `android/app/google-services.json` fica dentro de `android/app/`. Se esse arquivo não estiver no checkout, baixe-o em **Configurações do projeto > Seus apps > app Android** no Console do Firebase e coloque-o nesse caminho. No Console do Firebase, habilite o provedor de autenticação E-mail/senha e crie o banco Cloud Firestore. Não acrescente novamente os plugins Gradle. Se for usar outro projeto Firebase, registre nele o mesmo ID de pacote e substitua as configurações Firebase do app pelas desse projeto. Não use arquivos de conta de serviço no aplicativo. Para publicar as regras no projeto configurado, entre na Firebase CLI e faça o deploy:

   ```powershell
   firebase login
   firebase deploy --only firestore:rules --project estuda-mobile
   ```

3. Formate e verifique o código Dart e execute os testes locais:

   ```powershell
   dart format lib test integration_test
   flutter analyze
   flutter test
   ```

   Para testar as regras do Firestore, instale as dependências Node.js e execute a suíte no emulador de regras. Esse teste usa o projeto fictício `demo-estuda` e não acessa dados reais:

   ```powershell
   npm --prefix rules_test install
   firebase emulators:exec --project demo-estuda --only firestore "npm --prefix rules_test test"
   ```

4. Para o teste de integração, deixe o Firebase Emulator aberto em um terminal, na raiz do projeto:

   ```powershell
   firebase emulators:start --project estuda-mobile --only auth,firestore
   ```

   Aguarde a mensagem de que os emuladores estão prontos. Em outro terminal, confira o ID do emulador Android com `flutter devices` e rode o teste, substituindo `emulator-5554` pelo ID exibido, se for diferente:

   ```powershell
   flutter test integration_test/app_test.dart -d emulator-5554 --dart-define=USE_EMULATORS=true
   ```

   O app usa o endereço `10.0.2.2` para acessar Auth e Firestore no Android Emulator. Para executar o app manualmente contra esses mesmos emuladores, mantenha o primeiro terminal aberto e rode:

   ```powershell
   flutter run -d emulator-5554 --dart-define=USE_EMULATORS=true
   ```

   Para usar o app sem emuladores, configure e publique o backend Firebase de desenvolvimento e execute sem `--dart-define=USE_EMULATORS=true`. Nunca teste com dados reais.
5. Para evidência offline, consulte Flutter na aba Livros; desligue a rede do emulador (modo avião e Wi-Fi desligado); repita a mesma busca; pesquise um termo nunca consultado; religue e toque Tentar novamente. Para vazio, use termo aleatório sem resultados. Para loading, use rede lenta no emulador. Capture as telas reais. Cache de livros é público, por consulta, válido por sete dias; não armazene termos pessoais. Firestore usa cache nativo e bloqueia novas escritas quando a origem é cache ou há escritas pendentes; se a rede cair durante uma escrita, a operação pode sincronizar posteriormente.
6. Fotografe uma capa sem dados pessoais, descarte a prévia; revogue a permissão de câmera em Configurações Android e negue na próxima tentativa; use a busca manual. O app tenta remover a foto temporária; interrupção abrupta pode deixar arquivo no cache do app. Não há upload ou OCR.

## Release e evidências
- Gere uma chave de upload: `keytool -genkeypair -v -keystore "$HOME/estuda-upload.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias upload`. Nunca publique a chave ou senhas. Configure `android/key.properties` (storePassword, keyPassword, keyAlias=upload, storeFile com caminho absoluto usando barras /). Siga https://docs.flutter.dev/deployment/android#sign-the-app para carregar propriedades no Gradle Kotlin DSL e trocar signingConfig debug por release. Não mantenha assinatura debug para entrega.
- Execute `flutter build apk --release` e `flutter build appbundle --release`. Caminhos: `build/app/outputs/flutter-apk/app-release.apk` e `build/app/outputs/bundle/release/app-release.aab`. Registre tamanho e SHA-256 de ambos com `Get-Item CAMINHO` e `Get-FileHash CAMINHO -Algorithm SHA256`. Verifique assinatura com `apksigner verify --verbose --print-certs CAMINHO_APK` (Android SDK build-tools). Para AAB: `jarsigner -verify CAMINHO_AAB`.
- `adb install -r build/app/outputs/flutter-apk/app-release.apk`; execute cadastro/login, CRUD, livros e logout na versão instalada. Capture terminal e telas sem segredos.
- Antes do build definitivo, versione os arquivos Android gerados, pubspec.lock, código, regras e instruções no Git. Não versione key.properties, jks, credenciais, local.properties ou build. Se google-services.json não for publicado, explique como obtê-lo; a configuração Firebase cliente não equivale a uma chave privada. Faça `git add .`, `git commit -m "Entrega Estuda+"`, `git tag v1.0.0`, `git remote add origin URL_DO_REPO`, `git push -u origin HEAD`, `git push origin v1.0.0`. Registre `git rev-parse HEAD` e `git ls-remote origin refs/tags/v1.0.0`. Confira o repo em janela anônima e mantenha o commit limpo durante a geração dos artefatos. Publique APK/AAB e hashes na release da mesma tag, se desejado.

