# Mag STB image builder with Docker

Сборщик прошивок на stb mag250/mag254 через Docker. Официальная документация и скрипты от Infomir требуют Ubuntu 16, которая используется в образе docker.

## Конфигурация и файлы
В каталоге `provider` есть примеры конфигурационных файлов и переменных окружения `*.example`.  Для сборки необходимо:
- `provider/.env_250` или `provider/.env_254` - переменные окружения для docker, с версией и описанием прошивки, данными ключа, режима сборки.
- `provider/env.txt` - переменные окружения для приставки: ([Документация](https://wiki.infomir.eu/eng/set-top-box/for-developers/stb-linux-webkit/customization/most-used-variables)).
- `provider/portals.json` - список порталов, если надо больше двух, что бы не настраивать в `env.txt`.
- `stb_custom.bin` - операторский публичный ключ, который будет помещен на stb.
- `secret.key` - операторский приватный ключ, который будет импортироваться в docker.

Не обязательно:
 - `provider/portal` - настройки внутреннего портала.
 - `shadow` - файл с установленным паролем для ssh на stb.




## Подготовка и сборка
Сборка образа (запустить 1 раз):
```bash
./0_docker_image.sh
```
Скачать артефакты для сборки(или взять их с каталога `deps_original`):
```bash
./1_prepare_deps.sh
```
Сборка образа. `./START_250_254.sh {модель или модели приставок}`. Примеры:
```bash
./START_250_254.sh 250
./START_250_254.sh 254
./START_250_254.sh 250 254
```

Финальный файл образа будет в каталоге `mag_project`. При включенной переменной `DEBUG_MODE` рядом будет каталог с rootfs собранного образа. Очистить после сборки от всех каталогов можно скриптом `./CLEAR_DEBUG.sh`.
Подпись публичным ключом (`OP_KEY=STB_PUBLIC`) для промежуточного образа, после которого подписывать операторским ключом. ([Документация](https://wiki.infomir.eu/eng/set-top-box/for-developers/stb-linux-webkit/customization/image-making-on-example-of-mag254/customimage-preparing-making-for-mag254)).
