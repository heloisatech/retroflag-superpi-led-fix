# 🎮 Correção do LED do RetroFlag SUPERPi

**Faça o LED frontal voltar a funcionar após a inicialização do Batocera.**

![Batocera](https://img.shields.io/badge/Batocera-v44-2563eb?style=for-the-badge)
![Raspberry Pi](https://img.shields.io/badge/Raspberry_Pi-3-c51a4a?style=for-the-badge&logo=raspberrypi&logoColor=white)
![Shell](https://img.shields.io/badge/Shell-Bash-16a34a?style=for-the-badge&logo=gnubash&logoColor=white)
![Situação](https://img.shields.io/badge/LED-Corre%C3%A7%C3%A3o_confirmada-059669?style=for-the-badge)

---

> [!NOTE]
> O desenvolvedor foi notificado, e o problema será corrigido no **Batocera v45**.

> [!NOTE]
> Desenvolvido para a RetroFlag SUPERPi Case com Batocera v44 em uma Raspberry Pi 3. 

---

## 📖 Índice

- 🔴 [O problema](#o-problema)
- 🟢 [Como funciona](#como-funciona)
- 🧰 [Requisitos](#requisitos)
- 🚀 [Instalação](#instalação)
- ♻️ [Desativar a correção](#desativar-a-correção)
- 👩‍💻 [Desenvolvedora](#desenvolvedora)

---

## O problema

Na configuração testada, o LED frontal do SUPERPi apagava após o Batocera concluir o carregamento, mesmo com o serviço nativo da RetroFlag ativo.

A inspeção do GPIO 14 revelou o seguinte estado:

```text
14: ip -- | lo // GPIO14 = input
```

O pino de controle do LED estava configurado como entrada em nível lógico baixo, em vez de uma saída em nível lógico alto.

## Como funciona

A correção verifica o GPIO 14 e, se estiver livre e configurado como entrada, executa:

```bash
pinctrl set 14 op dh
```

| Argumento | Significado |
| :--- | :--- |
| `14` | GPIO 14 — controle do LED frontal |
| `op` | Configura o pino como saída |
| `dh` | Define a saída em nível alto (nível lógico 1) |

**Resultado esperado:**

```text
14: op dh | hi // GPIO14 = output
```

O instalador cria o serviço `SUPERPI_LED` do Batocera, que verifica o pino imediatamente e a cada 15 segundos durante os primeiros 60 segundos da inicialização.

---

### Recursos

- ✅ Restaura o funcionamento do LED frontal após a inicialização.
- ✅ Verifica novamente o GPIO 14 durante o primeiro minuto da inicialização.
- ✅ Mantém o GPIO 14 inalterado caso outro driver esteja utilizando-o.
- ✅ Mantém a configuração nativa do botão de energia `RETROFLAG`.
- ✅ Cria uma cópia de segurança do serviço `SUPERPI_LED`, caso já exista.
- ✅ Registra as verificações de inicialização em um log de diagnóstico.
- ✅ Interrompe as verificações pendentes durante o desligamento, sem alterar os GPIOs dos botões Power e Reset.

---

## Requisitos

| Componente | Configuração testada |
| :--- | :--- |
| Hardware | Raspberry Pi 3 |
| Gabinete | RetroFlag SUPERPi Case |
| Sistema operacional | Batocera v44 |
| Modo do botão de energia | `RETROFLAG` |
| Ferramentas | `bash`, `pinctrl`, `gpioinfo`, `batocera-settings-get` e `batocera-services` |

> [!IMPORTANT]
> O suporte nativo ao desligamento seguro (Safe Shutdown) da RetroFlag já deve estar configurado. Este instalador corrige o LED e não substitui o controlador nativo do botão de energia. Outras versões do Batocera e modelos de gabinete não foram verificados.

---

## Instalação

### Passo 1 — Baixe o script

Baixe o arquivo [`fix_superpi_led_boot.sh`](./fix_superpi_led_boot.sh) deste repositório e copie-o para a pasta `SHARE/system` do seu dispositivo Batocera.

### Passo 2 — Instale via SSH

Conecte-se ao Batocera via SSH como usuário root e execute:

```bash
cd /userdata/system
bash fix_superpi_led_boot.sh
```

Uma instalação bem-sucedida exibe:

```text
LED startup fix installed. Reboot and allow up to 60 seconds.
Check the log with: cat /tmp/superpi-led.log
```

### Passo 3 — Reinicie

Após a instalação bem-sucedida, execute:

```bash
reboot
```

> [!TIP]
> Aguarde até 60 segundos após a inicialização para que o serviço conclua suas verificações.

---

> [!WARNING]
> Se o GPIO 14 for indicado como ocupado, não force sua alteração. Verifique primeiro se existem serviços GPIO em conflito. Nunca altere o pino de habilitação de energia da RetroFlag como parte desta correção do LED.

---

## Desativar a correção

Para interromper a correção e impedir sua execução nas próximas inicializações:

```bash
batocera-services stop SUPERPI_LED
batocera-services disable SUPERPI_LED
reboot
```

Isso desativa apenas o serviço de correção do LED. O modo nativo do botão de energia `RETROFLAG` permanece ativo.

---

## Desenvolvedora

**Heloisa Lima**

Desenvolvedora da correção do LED do SUPERPi durante a inicialização do Batocera v44.

---

*Correção independente da comunidade — não é uma versão oficial da RetroFlag ou do Batocera.*
