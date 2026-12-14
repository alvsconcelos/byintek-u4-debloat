**Português** | [English](README.en.md)

# BYINTEK U4 1080p: como limpar o projetor (debloat), ativar ADB/root e trocar o launcher no Brasil

Guia prático, testado em um **BYINTEK Love U4 1080p** vendido no Brasil, para
**remover os anúncios da Zeasn**, desativar apps inúteis de fábrica (debloat),
deixar o sistema em **português (pt-BR)** e trocar o launcher original por um
limpo e leve, **sem perder autofoco, correção de keystone, HDMI nem AirPlay**.

Palavras-chave: BYINTEK U4, BYINTEK Love U4, projetor BYINTEK, RG_HS352,
Hi3751V350, Android 9, debloat projetor, remover anúncios Zeasn, launcher
CleanYourTV, ADB projetor chinês, root temporário userdebug, projetor barato
Brasil.

## Resumo: como isso funciona

O BYINTEK U4 roda Android 9, o mesmo sistema de celular e TV Box, com 1 GB de
memória. De fábrica ele vem com a tela inicial da Zeasn servindo anúncios, um
monte de aplicativo que ninguém usa e o sistema em inglês. Como é Android, dá
pra conectar nele pelo ADB, a ferramenta oficial de comandos do Android, e o
firmware ainda libera root temporário, então dá pra limpar tudo sem abrir o
aparelho e sem gravar nada permanente.

O processo é: backup completo primeiro, desativar os aplicativos inúteis e o
serviço de anúncios sem desinstalar nada, instalar um launcher limpo e leve no
lugar do original e deixar o sistema em português, com teclado e relógio
certos. Autofoco, correção de keystone, HDMI, USB e AirPlay continuam
funcionando, porque os aplicativos responsáveis por isso não são tocados. Se
algo não agradar, tudo volta ao original em minutos, porque nada foi apagado.

> ## ⚠️ SEM GARANTIA NENHUMA — FAÇA POR SUA CONTA E RISCO
>
> Este guia documenta o que funcionou **em um aparelho específico**, com um
> firmware específico. **Não há garantia de que funcione no seu**, de que não
> quebre nada, nem suporte de nenhum tipo. Projetor barato muda de placa e de
> firmware sem avisar. Se algo der errado, a responsabilidade é sua.
>
> **Faça backup antes de qualquer mudança** (seção 3) e nunca desinstale
> pacotes do sistema: aqui tudo é só **desativado** (`pm disable-user`), o que
> é reversível.
>
> Nas palavras do autor: *"Fiz isso no meu projetor e funcionou pra mim, mas
> cada aparelho é um aparelho. Se você resolver fazer no seu, é por sua conta
> e risco, sem garantia e sem suporte. Pensa bem antes, faz backup, e boa
> sorte."*

> 🤖 **Vai pedir pra uma IA fazer isso por você?** Aponte ela para o
> [AGENTS.md](AGENTS.md): é um roteiro feito para qualquer assistente com
> acesso à sua rede local executar direto no seu projetor, com as regras de
> segurança e a ordem certa das etapas.

## O aparelho testado

| Item | Valor |
| --- | --- |
| Modelo | BYINTEK Love U4 **1080p** (existe versão 720p, não testada) |
| Placa / plataforma | Skyworth **RG_HS352**, HiSilicon **Hi3751V350** |
| Android | 9 (SDK 28), `armeabi-v7a`, 1 GB de RAM |
| Firmware | **1.01.08**, build `userdebug` (`ro.debuggable=1`, SELinux permissive) |
| Launcher original | Zeasn (`com.zeasn.whale.saas`), com serviço de anúncios |

Confira o seu antes de seguir: o firmware precisa ser `userdebug` para o root
temporário funcionar. Em firmware `user` comum, parte do guia não se aplica.

## 1. Ativar o ADB escondido

As Opções do desenvolvedor do Android são bloqueadas neste firmware (a tela
fecha ao abrir). O ADB fica escondido no app de Configurações da BYINTEK:

1. Abra o app **Configurações da BYINTEK** (a tela cheia de categorias:
   Network Settings, Projector Settings, Image and Sound...). **Não** é a aba
   SETTINGS do launcher, com os blocos USB/CORRECTION/OPTIONS/HDMI — lá a
   sequência não faz nada. Entre pelo bloco **SETTINGS** (engrenagem).
2. Com o controle remoto, aperte: **Menu, Menu** (bem devagar, uma de cada
   vez — rápido não pega), depois **Cima, Cima, Baixo, Baixo, Esquerda,
   Esquerda, Direita, Direita**.
   - No controle, o Menu é a tecla **≡**, à direita do Home. Toque curto
     parece não fazer nada; segurar abre um menu rápido (não é isso).
3. Aparece o aviso *"Developer BackDoor key match! Toggle ON"* e um item
   **Developer** no fim da lista de configurações.
4. Abra **Developer** e ligue o **ADB**. Ele escuta na rede Wi-Fi, porta
   **5555**, e continua ligado depois de reiniciar. Desliga no mesmo lugar.

> ⚠️ Existem **outras sequências de teclas** nesse app que abrem menus de
> calibração/fábrica (keystone, foco, painel). **Não teste.** Só a sequência
> acima foi usada.

Conecte do computador, na mesma rede:

```bash
adb connect $PROJECTOR_IP:5555
adb shell getprop ro.build.display.id
```

### Root temporário

Como o firmware é `userdebug`, o ADB já entra como root, sem flash e sem
desbloquear nada:

```bash
adb shell id   # uid=0(root)
```

O root dura até reiniciar. Nada é gravado na partição de boot.

> 🔒 **Segurança:** com o ADB ligado, qualquer aparelho na sua rede Wi-Fi pode
> tentar conectar no projetor. Se não for usar acesso remoto depois, desligue
> o ADB no mesmo menu Developer ao terminar.

## 2. O que NÃO mexer

Estes pacotes são o projetor de verdade. Não desative, não desinstale:

- `com.sdt.app.skysettings` — Configurações da BYINTEK (correção de keystone,
  autocorreção de foco, seletor de entradas HDMI, o próprio menu Developer).
- `com.sdt.projectionservice` — serviço de projeção (keystone/foco).
- `com.hisilicon.*` e `com.skyworthdigital.*` em geral — plataforma e mídia.
  (Exceções testadas na lista da seção 4: Miracast, galeria e, opcionalmente,
  o Media Center.)
- `com.android.toofifi` (tranScreen) — **AirPlay**/Chromecast/DLNA. É o que
  permite espelhar iPhone; mantenha.
- Apps de teste/calibração de fábrica — são a rede de segurança do painel.

Os blocos **CORRECTION, OPTIONS, HDMI e OTA** da tela original não são apps:
são telas dentro do `skysettings`. Correction fica em Projector Settings >
Display Correction; HDMI é a `QuickSourceActivity`; OTA não tem app próprio
(atualização de firmware é por pendrive, seção 3).

## 3. Backup antes de tudo

### Backup leve (segundos)

```bash
./scripts/backup-light.sh $PROJECTOR_IP ./backup
```

Salva `getprop`, lista de pacotes, pacotes desativados, settings e o launcher
padrão. É o suficiente para desfazer o debloat.

### Backup pesado das partições (recomendado)

Com root, dá para copiar as partições importantes (`boot`, `recovery`,
`dtbo`, `panelparam`, `tconparam`, `demura`, `deviceinfo`, `private`,
`securestore`, `trustedcore`, `misc`, `versioninfo`, `atv`, `vendor`,
`system`). No aparelho testado foram ~2,6 GB no total; a `system` sozinha tem
2.176.843.776 bytes e **trava se copiada num stream só** — copie em pedaços
de 256 MiB. Cache e userdata ficam de fora de propósito.

```bash
./scripts/backup-partitions.sh $PROJECTOR_IP /caminho/com/espaco
```

### Rede de segurança oficial

A BYINTEK publica o firmware de recuperação do U4 1080p na página do produto:
`usb_update_RG_PAI_RG_HS352_D1E8_SW_B10.bin` (~1,7 GB). Copie **sem renomear**
para a raiz de um pendrive FAT32, segure o botão de ligar enquanto conecta a
energia até aparecer a barra de progresso e **não interrompa**. Baixe sempre
da página oficial do seu modelo exato — firmware de outra versão pode matar o
aparelho.

## 4. Debloat: 21 pacotes desativados

Método: **só `pm disable-user --user 0`, nunca desinstalar**. Desativado, o
pacote some e não roda, mas continua no aparelho e volta com `pm enable`.
Detalhe importante: o script de boot do fabricante
(`/system/bin/sk_install_yingke_apps.sh`) **reinstala** YouTube, Netflix,
Chrome e RuStore se o pacote estiver *faltando* — desativar em vez de
desinstalar evita que eles voltem sozinhos.

```bash
./scripts/debloat.sh $PROJECTOR_IP
```

Pacotes desativados no aparelho testado:

| Pacote | O que é |
| --- | --- |
| `com.zeasn.deviceportal.asdprovider.skyworth_hisi352` | **Serviço de anúncios/portal Zeasn** (o principal alvo) |
| `zeasn.open.technical.tv.store` | Loja da Zeasn |
| `cn.wps.moffice_i18n_TV` | WPS Office TV |
| `ru.vk.store.tv` | Loja VK (russa) |
| `com.google.android.partnersetup` | Setup de parceiros Google |
| `com.google.android.carriersetup` | Setup de operadora (não há chip) |
| `com.android.simappdialog` | Diálogo de SIM |
| `com.google.android.syncadapters.contacts` | Sync de contatos |
| `com.google.android.apps.pixelmigrate` | Migração Pixel |
| `com.android.wallpaperbackup` | Backup de papel de parede |
| `com.android.sharedstoragebackup` | Backup de storage |
| `com.toofifi.lineserver` | Servidor auxiliar do tranScreen |
| `com.mphotool.usbcastserver` | Cast USB |
| `com.google.android.feedback` | Feedback Google |
| `com.android.bips` | Serviço de impressão |
| `com.hisilicon.miracast` | Miracast (se você usa Android, talvez queira manter; iPhone usa AirPlay) |
| `com.apkmirror.helper.prod` | APKMirror Helper (com ADB, instala-se APK pelo computador) |
| `com.alphainventor.filemanager` | Gerenciador de arquivos de fábrica |
| `com.hisilicon.higallery` | Galeria HiSilicon |
| `com.skyworthdigital.skymediacenter` | Media Center — **reative se quiser o bloco USB** (foi reativado no aparelho testado) |
| `com.sdt.setupwizard` | Assistente de configuração inicial |

### Esconder o serviço de anúncios (root)

O serviço da Zeasn é persistente: sobe no boot mesmo desativado e tem
permissão de instalar apps em silêncio. Com root, esconda também:

```bash
adb shell pm hide com.zeasn.deviceportal.asdprovider.skyworth_hisi352
# desfazer (root): adb shell pm unhide com.zeasn.deviceportal.asdprovider.skyworth_hisi352
```

### Português, teclado e relógio

```bash
# Sistema em pt-BR (pode precisar reiniciar para valer por completo)
adb shell setprop persist.sys.locale pt-BR
adb shell settings put system system_locales pt-BR

# Fuso horário (o aparelho testado estava em GMT)
adb shell setprop persist.sys.timezone America/Sao_Paulo

# Teclado: LeanKeyboard (leve, código aberto, feito para controle remoto)
# como padrão, tirando o teclado chinês Sogou de fábrica dos habilitados
adb shell ime enable org.liskovsoft.androidtv.rukeyboard/com.liskovsoft.leankeyboard.ime.LeanbackImeService
adb shell ime set org.liskovsoft.androidtv.rukeyboard/com.liskovsoft.leankeyboard.ime.LeanbackImeService
adb shell ime disable com.sohu.inputmethod.sogouoem/.SogouIME
```

O LeanKeyboard está na Play Store (`org.liskovsoft.androidtv.rukeyboard`).

## 5. Launcher limpo (sem anúncio, sem cara de Apple TV)

O launcher da Zeasn é a cara dos anúncios. Troque **antes** de desativá-lo:
instale o novo, defina como HOME, confirme que abre, e só então desative o
antigo — senão o projetor pode ficar em tela preta.

### Opção usada: CleanYourTV

[CleanYourTV](https://github.com/Gathin23/cleanyourtv) é um launcher leve e
de código aberto, com um exemplo de configuração feito para este modelo
(`examples/byintek-u4`). Não há APK pronto oficial: compile você mesmo
(JDK 17 + Android SDK):

```bash
git clone https://github.com/Gathin23/cleanyourtv
cd cleanyourtv/launcher
./gradlew assembleRelease
adb connect $PROJECTOR_IP:5555
adb install -r app/build/outputs/apk/release/app-release.apk
adb shell cmd package set-home-activity com.gathin.tvhome/.MainActivity
```

Configuração adaptada do exemplo (arquivo em
[`config/config.json`](config/config.json)), enviada para
`/sdcard/Android/data/com.gathin.tvhome/files/config.json`:

- Dock de exemplo: YouTube, Netflix, Globoplay, Chrome. Troque pelos apps que você usa.
- Linha abaixo: Play Store, Settings da BYINTEK, Media Center (USB),
  tranScreen (AirPlay).
- Barra superior **Entradas** abre a `QuickSourceActivity` (seletor
  HDMI/Media da BYINTEK) via `source_panel_service`.
- `locale: pt-BR`, 5 colunas, `hidden_apps` para esconder tiles indesejados
  da biblioteca automática (ex.: outro launcher, o app do teclado).

Ajuste os pacotes do dock para os apps que você realmente usa — pacote que
não existe simplesmente não vira tile.

### Alternativa pronta: FLauncher

Se não quiser compilar, o [FLauncher](https://gitlab.com/flauncher/flauncher)
(fork `osrosal/flauncher`, variante `armeabi-v7a`) tem APK pronto, é leve e
sem anúncios. O visual é grade de ícones estilo Apple TV — questão de gosto.
Atalhos dele são por app, então Correction/HDMI/Options/OTA não viram tiles
separados; ficam dentro do Settings.

### Desativar o launcher Zeasn (só depois do HOME novo confirmado)

```bash
adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
adb shell pm disable-user --user 0 com.zeasn.whale.saas
```

## 6. Reverter tudo

```bash
./scripts/revert.sh $PROJECTOR_IP
```

Isso reativa os 21 pacotes, mostra o serviço Zeasn de novo (`pm unhide`,
root) e volta o HOME para o launcher original. Manualmente, o essencial:

```bash
adb shell pm enable com.zeasn.whale.saas
adb shell cmd package set-home-activity com.zeasn.whale.saas/com.zeasn.whale.open.launcher.technical.ui.WelComeActivity
```

## Resultado no aparelho testado

- Sem anúncios Zeasn, sem loja russa, sem WPS, sem teclado chinês.
- Sistema em pt-BR, relógio certo, launcher leve em português com atalhos de
  Settings, USB, AirPlay e Entradas/HDMI.
- Autofoco e correção de keystone continuam no Settings da BYINTEK;
  AirPlay (tranScreen) mantido para espelhar iPhone; Miracast removido.
- Nenhum pacote desinstalado: tudo reversível em minutos.
- Verificação de "espião": sem VPN/Tailscale de saída, sem minerador, sem
  device admin; conexões de saída só dos apps em uso e serviços Google. O
  item mais suspeito de fábrica era justamente o serviço Zeasn, agora
  desativado e escondido.

## Créditos

- Baseado no trabalho de [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv)
  (launcher e exemplo `byintek-u4`); nenhum código dele é redistribuído aqui,
  só instruções e link.
- Processo executado com assistência de IA (Muse, Muse Spark, da Meta),
  dirigido e testado pelo dono do aparelho.

## Licença

MIT para o conteúdo deste repositório (textos, scripts e config de exemplo).
Veja [LICENSE](LICENSE). **Sem garantia**, como diz a licença e o aviso no
topo: use por sua conta e risco.

## Quer uma IA pra fazer isso por você?

Confira o Muse, um agente pessoal de IA. Resgate meu código nas
Configurações dentro de 48 horas após entrar e ganharemos 1 bilhão de tokens
do Muse.

Código: `3YEBZC`
https://muse.ai/join

Depois é só apontar o seu Muse para o [AGENTS.md](AGENTS.md) deste
repositório e deixar ele trabalhar na sua rede local.
