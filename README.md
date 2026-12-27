# SpiderClicker

Um clicker incremental em Flutter, em português brasileiro, com interface clara e escura. A partida funciona no dispositivo, inclusive sem rede. Não requer conta, anúncios ou pagamentos.

## Executar

A versão usada no desenvolvimento é Flutter 3.50.4 estável com Dart 3.14.4. Instale o SDK do Android ou, no macOS, Xcode com a plataforma iOS. Confira o ambiente com `flutter doctor -v`.

```sh
git clone https://github.com/ViahIsGit/Cliker.git
cd Cliker
flutter pub get
flutter devices
flutter run
```

Para a prévia no navegador, use `flutter run -d chrome`. Para gerar a versão web com os recursos do Flutter hospedados localmente, execute `flutter build web --release --no-web-resources-cdn` e sirva `build/web` por HTTP. Os dados ficam vinculados ao navegador e à origem.

## Primeiro minuto

1. Toque em **Jogar**. Cada dedo é contado separadamente. O primeiro ciclo termina com oito toques. A cada 32 surge uma mariposa prateada por cinco segundos.
2. Com 10 de Seda, compre Patas Fortalecidas. Com 20, procure Pequena Aranha em **Melhorias › Automação** para produzir durante a ausência.
3. Toque com intervalos curtos para aumentar o combo. A partir de 1,5 segundo de pausa ele perde pontos gradualmente. Aos 64 toques, ative o Frenesi para triplicar os ganhos por 15 segundos.
4. Pegue o cristal no cenário. Em **Coleção**, gaste cristais com acessórios e fragmentos com evoluções. As mariposas também podem dar itens secretos.
5. Em **Missões**, resgate os prêmios, veja as medalhas ou jogue uma rodada de Captura rápida, Tecer a teia, Fuga da chuva ou Memória aracnídea.
6. Com um milhão de Seda em saldo, abra **Perfil › Renascimento**. Confira as perdas e os itens preservados antes de confirmar. Toque nos nós da teia para aplicar a essência.

## Estrutura

- `lib/game.dart` concentra a economia em BigInt, prazos dos eventos, compras, missões, prêmios, estatísticas, persistência e migração. Os bônus fracionários acumulam até gerar uma unidade. O custo unitário sobe 15% arredondado para cima. Há limites por melhoria.
- `lib/catalog.dart` reúne 50 melhorias, 80 metas, 30 acessórios, 10 estágios e 10 ambientes.
- `lib/main.dart`, `pages.dart` e `settings.dart` implementam o ciclo de vida, navegação e telas. `visual.dart` define os temas, tipografia, botões, animações da aranha e a teia interativa. `mini.dart` contém os minijogos. `locale.dart` traz a tradução alternativa para inglês.
- `assets/` contém as ilustrações, os efeitos WAV, a fonte e as licenças. Os SVGs já estão prontos. Para regenerá-los, rode `python tool/identity.py`, `python tool/illustrate.py` e `python tool/icons.py` na raiz. Dependências de geração em Python incluem fonttools, svgpathtools, cairosvg e Pillow.
- `backend/server/index.js` é o Worker publicado no [Sites privado](https://spiderclicker-teia.squaregate5.chatgpt.site). `GET /v1/daily` calcula o alvo, o prêmio e o vencimento do desafio em UTC. O jogo usa a mesma fórmula local. A verificação pelo botão Sincronizar depende de acesso ao Site privado e pode retornar ao modo local mesmo com rede. Nenhum salvamento ou nome é enviado.

## Salvamento

A cada três segundos e ao sair de primeiro plano, o jogo grava JSON em SharedPreferences. Outra chave conserva a última versão válida. Um marcador de tempo evita creditar duas vezes o mesmo intervalo. O limite inicial é oito horas. A economia depende do relógio do dispositivo.

Em **Configurações › Exportar progresso**, copie o JSON e guarde-o num local privado. Para restaurar, copie esse texto, toque em Importar e confirme a substituição. A área de transferência pode ser lida por outros aplicativos. Não há recuperação remota após apagar os dados ou desinstalar o app.

## Testes e distribuição

```sh
flutter analyze
flutter test
flutter test test/motion.dart
flutter build apk --release
# Em um Mac
flutter build ios --release --no-codesign
```

O ensaio opcional de movimento gera 300 quadros em `build/frames` usando o relógio de teste. Para montar o vídeo sem áudio, execute `ffmpeg -framerate 30 -i build/frames/%d.png -pix_fmt yuv420p SpiderClicker.mp4`. Esse ensaio não mede FPS em aparelho. A suíte usa cenários simulados de 320×568, 393×852 e 412×915. Valide ainda em iPhone e Android reais, especialmente o áudio, vibração, consumo de energia, teclado, leitor de tela e retorno do segundo plano.

O [GitHub Actions](https://github.com/ViahIsGit/Cliker/actions/workflows/build.yml) executa builds para mudanças no aplicativo na branch main e aceita execução manual. Os artefatos ficam na execução correspondente. O APK de avaliação usa a chave de depuração gerada no ambiente de build. Uma nova execução pode exigir desinstalação antes de instalar, portanto exporte o progresso. O pacote iOS é um Runner.app sem assinatura para validação de compilação.

Para publicar, configure identificadores próprios, certificados e provisionamento Apple no Xcode, e assinatura com chave de distribuição no Gradle. Gere o AAB com `flutter build appbundle` e o IPA com `flutter build ipa`. Nunca versione chaves nem senhas.

## Créditos

A aranha vem do [Google Noto Emoji U+1F577](https://raw.githubusercontent.com/googlefonts/noto-emoji/main/2D/svg/emoji_u1f577.svg), Google LLC. O arquivo original foi preservado em `assets/spider/emoji_u1f577.svg`. As derivações monocromáticas separam corpo, olhos e oito pernas e acrescentam brilho nos olhos e desenhos de evolução. O repositório Noto identifica recursos de imagem sob Apache 2.0. Os textos Apache e da licença fornecida pelo repositório estão em `assets/spider/`.

Nunito Sans, The Nunito Sans Project Authors, sob SIL Open Font License 1.1, em `assets/font/OFL.txt`. O logotipo usa contornos ajustados da fonte. Consulte as demais licenças em **Configurações › Créditos e licenças**.
