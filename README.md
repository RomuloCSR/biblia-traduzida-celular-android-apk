# Bíblia Traduzida — Celular Android

A Bíblia inteira, traduzida do inglês para o português do Brasil com palavras do dia a dia, no seu celular.

## [📱 Baixar para Android](https://github.com/RomuloCSR/biblia-traduzida-celular-android-apk/releases/latest/download/BibliaTraduzida.apk)

**Grátis • Sem anúncios • Funciona sem internet • Não pede nenhuma permissão**

---

## Instalar em 3 passos

1. No celular, toque em **📱 Baixar para Android** acima. O arquivo `BibliaTraduzida.apk` é baixado.
2. Abra o arquivo baixado (pela notificação ou pela pasta *Downloads*).
3. Toque em **Instalar**.

Precisa de Android 7 ou mais novo.

### Se aparecer um aviso de segurança

O Android avisa sempre que um aplicativo não vem da Play Store. É um aviso padrão, não quer dizer que o aplicativo tenha problema.

* Se pedir permissão para instalar: toque em **Configurações**, ligue **Permitir desta fonte** e volte para **Instalar**.
* Se aparecer o aviso do **Google Play Protect**: toque em **Mais detalhes** e depois em **Instalar sem análise** (ou **Instalar assim mesmo**).

> Já tem o aplicativo? É só baixar e instalar de novo por cima. Não precisa desinstalar.

**Envie para quem precisa:** copie este link e mande pelo WhatsApp:

```
https://github.com/RomuloCSR/biblia-traduzida-celular-android-apk/releases/latest/download/BibliaTraduzida.apk
```

---

## O que o aplicativo faz

* Os 66 livros da Bíblia Traduzida, do inglês (WEB, domínio público) para o português do Brasil, com ajuda de IA.
* Toque no ícone da Bíblia (ou no título) no topo para voltar ao início, a lista dos livros.
* Antigo e Novo Testamento, livros, capítulos e versículos. Botões **Anterior** e **Próximo**, ou deslize o dedo para os lados.
* Letra maior ou menor (**A−** e **A+**).
* **Copiar** e **Enviar** o capítulo ou só os versículos marcados (toque no versículo para marcar). Envie pelo WhatsApp.
* 4 cores (Padrão, Azul, Vinho, Verde) e modo claro ou escuro.
* Lembra o último capítulo lido.
* Grátis, sem anúncios, sem cadastro e sem coleta de dados. Funciona sem internet.

## É seguro?

Sim. O projeto é gratuito, sem fins lucrativos e de código aberto: tudo o que está dentro do aplicativo está nesta página, para qualquer pessoa conferir. O aplicativo não pede nenhuma permissão do celular. Ele só usa a internet se você tocar num link do **Sobre** (site ou GitHub), que abre no navegador.

## Links

* Site do projeto: [biblialivre.app.br/biblia-traduzida](https://www.biblialivre.app.br/biblia-traduzida/)
* Bíblia Traduzida para computador Windows: [biblia-traduzida-windows-app](https://github.com/RomuloCSR/biblia-traduzida-windows-app)
* Bíblia Traduzida para computador Linux: [biblia-traduzida-aplicativo-linux](https://github.com/RomuloCSR/biblia-traduzida-aplicativo-linux)
* Versões anteriores: aba [Releases](https://github.com/RomuloCSR/biblia-traduzida-celular-android-apk/releases)

Achou um erro? Avise somente pelo GitHub, na aba **Issues**.
Doação espontânea para a obra via PIX: `21980934118`

---

## Para o desenvolvedor

Tudo o que o aplicativo precisa está neste repositório. Nada lê pastas de fora.

| Pasta / arquivo | O que é |
|---|---|
| `ui/` | A tela (HTML, CSS e JavaScript). `ui/dados/biblia.js` é gerado, não edite à mão |
| `texto/json/` | Os 66 livros (fonte do `biblia.js`) |
| `android/` | Projeto Android (WebView em Kotlin). `android/montar-apk.sh` monta e confere o APK |
| `ferramentas/gerar_dados.py` / `conferir_dados.py` | Gera e confere o `biblia.js` com os 66 JSON |
| `ferramentas/gerar-icones.ps1` | Ícones do Android a partir de `ui/imagens/icone.png` |
| `ferramentas/testes.ps1` | Capturas da tela, teste do Copiar e do "lembrar", tela dentro do APK, palavras proibidas |

Montar e conferir (PowerShell, na pasta deste repositório; precisa do WSL Ubuntu com o Android SDK em `~/android-sdk`):

```
wsl -e sh -c "python3 -B ferramentas/gerar_dados.py && python3 -B ferramentas/conferir_dados.py"
wsl -e bash android/montar-apk.sh
powershell -ExecutionPolicy Bypass -File ferramentas\testes.ps1
```

O conferidor tem que dizer `RESULTADO: OK, iguais`. O APK sai em `release-1.1\BibliaTraduzida.apk` (fora do git),
assinado com a chave debug do Android SDK, e o `montar-apk.sh` mostra a assinatura, o pacote e o SHA-256.

ID do aplicativo: `br.app.biblialivre.bibliatraduzida` (instala junto com os outros aplicativos da Bíblia). Versão 1.1.

Licença: [CC0 1.0](LICENSE) (domínio público).
