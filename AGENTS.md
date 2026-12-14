**Português** | [English](AGENTS.en.md)

# Instruções para IA (assistente na rede local)

Este arquivo é um roteiro para qualquer assistente de IA com acesso à rede
local da pessoa (terminal, ADB) executar o debloat do BYINTEK U4 1080p
descrito no [README.md](README.md), direto no projetor dela.

## Recado do autor, antes de qualquer coisa

> Fiz isso no meu projetor e funcionou pra mim, mas cada aparelho é um
> aparelho. Se você resolver fazer no seu, é por sua conta e risco, sem
> garantia e sem suporte. Pensa bem antes, faz backup, e boa sorte.

Traduzindo: **sem garantia nenhuma**. Este projeto é um registro do que
funcionou em um aparelho específico, não um produto suportado. Quem executa
assume o risco, inclusive de precisar restaurar o firmware oficial. A IA
deve deixar isso claro para a pessoa antes de começar e só seguir com o
consentimento explícito dela.

## Regras obrigatórias para a IA

1. **Confirme o modelo antes de tudo.** Só execute em BYINTEK U4 **1080p**
   (RG_HS352, Hi3751V350, Android 9). Outro modelo ou versão 720p: pare e
   avise que este roteiro não foi testado nele.
2. **Backup antes de qualquer mudança.** Rode `scripts/backup-light.sh` e,
   se a pessoa tiver espaço, `scripts/backup-partitions.sh`. Sem backup,
   não continue.
3. **Nunca desinstale pacote do sistema.** Só `pm disable-user --user 0`
   (e `pm hide` no serviço de anúncios Zeasn, como no README). Tudo tem que
   ser reversível com `scripts/revert.sh`.
4. **Nunca mexa** em `com.sdt.app.skysettings`,
   `com.sdt.projectionservice` (autofoco/keystone), pacotes `com.hisilicon.*`
   e `com.skyworthdigital.*`, apps de calibração de fábrica e
   `com.android.toofifi` (AirPlay/Chromecast/DLNA). Exceções testadas estão
   na tabela do README.
5. **Launcher novo antes de desativar o antigo.** Instale e defina o HOME
   novo, confirme com `resolve-activity`, e só então desative o launcher da
   Zeasn. Inverter essa ordem pode deixar a tela preta.
6. **Não formate pendrive nem cartão da pessoa.** Backup pesado vai no
   espaço livre que ela indicar.
7. **Não exponha dados da pessoa.** IP local, serial e rede dela não vão
   para commit, issue ou log público.
8. **ADB é acesso total na rede local.** Avise que deixar o ADB ligado
   significa que qualquer aparelho no Wi-Fi pode tentar conectar, e deixe a
   pessoa decidir se desliga no fim.
9. **Verifique, não presuma.** Depois de cada etapa, confirme o resultado
   (pacote desativado, HOME resolvido, home abrindo) antes de seguir.
10. **Se algo der errado, pare e reverta** com `scripts/revert.sh` em vez
    de improvisar. O firmware oficial de recuperação está citado no README.

## Roteiro resumido

1. Ativar ADB no projetor (sequência de teclas no README) e conectar:
   `adb connect <IP_DO_PROJETOR>:5555`
2. `scripts/backup-light.sh <IP_DO_PROJETOR>` (e o pesado, se couber)
3. `scripts/debloat.sh <IP_DO_PROJETOR>`
4. Compilar o launcher CleanYourTV a partir do código-fonte oficial
   (instruções no README; o autor não publica APK pronto), instalar,
   aplicar `config/config.json` adaptado aos apps da pessoa, definir HOME
   e só então desativar o launcher antigo.
5. Conferir com a pessoa: home abrindo, Settings da BYINTEK acessível,
   autofoco/keystone funcionando, entradas HDMI, USB e espelhamento.
6. Perguntar se ela quer desligar o ADB.

## Créditos

Baseado no [CleanYourTV](https://github.com/Gathin23/cleanyourtv) de
Gathin23. Processo original feito com assistência de IA (Muse, Muse Spark
da Meta), dirigido e testado pelo dono do aparelho.

## Para a pessoa que está lendo

Confira o Muse, um agente pessoal de IA. Resgate meu código nas
Configurações dentro de 48 horas após entrar e ganharemos 1 bilhão de tokens
do Muse.

Código: `3YEBZC`
https://muse.ai/join
