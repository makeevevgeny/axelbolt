# Axelbolt Agones Managed Kubernetes Terraform

Terraform-шаблон под MWS Managed Kubernetes для пилота Agones.

## Что создается

- VPC network с заданным именем.
- VPC subnet с заданным именем и CIDR.
- Egress NAT с заданным именем.
- Нужное количество reserved external addresses для Egress NAT.
- Нужное количество reserved external addresses для worker nodes по шаблону имен.
- Internal address для primary endpoint Kubernetes API.
- Optional public external address для Kubernetes API.
- Managed Kubernetes cluster с заданным именем.
- Managed Kubernetes node groups из map-переменной `node_groups`.
- Optional firewall rule для Agones UDP hostPort range `7000-8000`.

## 1. Установка Terraform CLI

Нужен Terraform `>= 1.11` (см. `versions.tf`).

`releases.hashicorp.com` **недоступен напрямую с территории РФ** (санкционные ограничения HashiCorp) — обычная команда `curl .../releases.hashicorp.com/...` не отработает. У MWS есть собственное зеркало с тем же набором файлов, `hc-mirror.mws.cloud`, — просто заменяем хост в URL, всё остальное идентично официальной установке:

```bash
mkdir -p ~/bin
curl -fsSLo /tmp/terraform.zip https://hc-mirror.mws.cloud/terraform/1.16.0/terraform_1.16.0_linux_amd64.zip
unzip -o /tmp/terraform.zip -d ~/bin
export PATH="$HOME/bin:$PATH"
terraform version
```

Для macOS/другой архитектуры поменяйте `linux_amd64` на `darwin_amd64` / `darwin_arm64` и т.д. — список доступных версий и платформ: https://hc-mirror.mws.cloud/terraform/.

Альтернатива — обычный пакетный менеджер (`brew`, `snap`, `choco`), если он у вас уже настроен на доступ во внешний интернет (например, через корпоративный proxy) — тогда HashiCorp-блокировка вас не касается вообще, зеркало не нужно.

## 2. Настройка провайдера (network mirror)

Провайдер `mws-cloud/mws` **не публикуется в публичном Terraform Registry** — без дополнительной настройки `terraform init` попытается уйти на `registry.terraform.io`, не найдёт там провайдер и упадёт с ошибкой `does not have a provider named ...`.

Создайте `~/.terraformrc` (Linux/macOS) или `%APPDATA%\terraform.rc` (Windows) со следующим содержимым:

```hcl
provider_installation {
  network_mirror {
    url     = "https://storage.mwsapis.ru/mws-terraform/"
    include = ["registry.terraform.io/mws-cloud/*", "registry.opentofu.org/mws-cloud/*"]
  }

  direct {
    exclude = ["registry.terraform.io/mws-cloud/*", "registry.opentofu.org/mws-cloud/*"]
  }
}
```

Это разовая настройка окружения — нужна на любой машине (локальной или CI), где `provider_installation` ещё не сконфигурирован. Путь к конфигу можно переопределить переменной `TF_CLI_CONFIG_FILE`, если не хотите трогать глобальный `~/.terraformrc`.

## 3. Аутентификация

Провайдеру нужен один из двух способов авторизации (`mws_token` или `service_account_authorized_key_path`) — по умолчанию оба `null`, задавать нужно явно.

### Service account authorized key (рекомендуемый способ, в т.ч. для CI)

1. Создайте/выберите service account с ролью `editor` или выше.
2. Выпустите authorized key, сохраните файл локально.
3. Передайте путь к нему через переменную окружения

```bash
export MWS_SERVICE_ACCOUNT_AUTHORIZED_KEY_PATH="<path-to-authorized-key.json>"
```

### IAM token (быстрый локальный тест, не для постоянного использования)

**Токен живёт всего 5 минут** — по [доке mws.ru](https://mws.ru/docs/cloud-platform/terraform/general/authentication.html): «Срок действия токена составляет 5 минут», «Используйте аутентификацию с помощью токена только в целях тестирования». Годится, чтобы один раз прогнать `plan`, но не для длинного `apply` или для хранения в CI-секретах.

```bash
export MWS_TOKEN="<iam-token>"
```

Если у вас настроен federated MWS CLI profile, токен можно выпустить из него — этот сценарий не описан в официальной доке по аутентификации Terraform-провайдера (страница покрывает только authorized key / token / tfvars), поэтому проверьте актуальность команд отдельно:

```bash
mws init --profile <profile-name>
mws profile activate <profile-name>
mws profile param set project <project> --profile <profile-name>
mws profile param set zone ru-central1-a --profile <profile-name>

export MWS_TOKEN="$(mws iam create-token --profile <profile-name> --format text)"
```

Активный `mws` CLI profile не подхватывается Terraform-провайдером сам по себе — провайдер читает только `MWS_TOKEN`/`MWS_PROJECT`/`MWS_ZONE` (или значения из `terraform.tfvars`/provider-блока). Поэтому даже с активным профилем токен нужно вручную извлечь командой `mws iam create-token` и передать в `MWS_TOKEN`, как показано выше.

## 4. Что поменять перед первым запуском

Скопировать пример переменных:

```bash
cp terraform.tfvars.example terraform.tfvars
```

`terraform.tfvars` не коммитится (см. `.gitignore`). В `variables.tf` без дефолтов и обязательны к заполнению:

| переменная | что это |
|---|---|
| `project` | имя MWS-проекта |
| `network_name` | имя VPC-сети |
| `subnet_name` | имя подсети |
| `egress_nat_name` | имя Egress NAT |
| `egress_nat_external_address_name_prefix` | префикс имён IP под Egress NAT |
| `node_external_address_name_prefix` | префикс имён IP под worker-ноды |
| `cluster_name` | имя MK8s-кластера |
| `cluster_primary_endpoint_address_name` | имя internal-адреса под API-эндпоинт |
| `node_service_account_name` | имя service account для нод |
| `node_groups` | map с node group'ами (кол-во групп и нод в каждой) |

Всё это уже заполнено в `terraform.tfvars.example` под текущий пилот — при необходимости поменяйте значения под свой запуск.

Дополнительно стоит явно проверить перед первым `apply` (есть дефолты, но их стоит осознанно пересмотреть под задачу):

- `zone` / `cluster_zone` — зоны развёртывания.
- `default_node_vm_type_ref` (сейчас `compute/vmTypes/gen-2-8`, 2 vCPU/8ГБ) и размеры групп в `node_groups` — под конкретный план по ресурсам (vCPU/RAM), а не под значение-заглушку из документации.
- `kubernetes_version`, `release_channel` — актуальная поддерживаемая версия.

## 5. Инициализация и применение

```bash
terraform init
terraform plan
terraform apply
```

## Важное ограничение для Agones

Agones использует схему:

```text
player -> Node ExternalIP:UDP hostPort -> GameServer Pod
```

Этот Terraform резервирует внешние адреса для worker nodes, но в текущей публичной документации MWS Terraform provider не видно штатного поля в `mws_mk8s_node_group`, которое привязывает reserved external addresses к VM внутри managed node group и гарантирует публикацию этих IP в `Node.status.addresses[type=ExternalIP]`.

До появления такой возможности в Managed Kubernetes остается ручной/платформенный workaround:

1. После создания node group получить фактические VM worker nodes.
2. Назначить worker VM внешний IP через One-to-One NAT.
3. Добиться, чтобы cloud-controller-manager публиковал этот IP в `Node.status.addresses[type=ExternalIP]`.
4. Временно контролировать drift через Kyverno/Audit или отдельный мониторинг.

## Agones firewall

По умолчанию создается ingress firewall rule:

```hcl
agones_proto_ports = ["UDP:7000-8000"]
```

Если MWS firewall не принимает диапазон в таком формате, замените значение на список отдельных портов или на формат, поддерживаемый текущей версией VPC API.

## Источники

- Что такое Terraform в MWS: https://mws.ru/docs/cloud-platform/terraform/general/whatis-terraform.html
- Установка Terraform CLI и настройка провайдера: https://mws.ru/docs/cloud-platform/terraform/general/terraform-install.html
- Аутентификация провайдера: https://mws.ru/docs/cloud-platform/terraform/general/authentication.html
- MWS-зеркало бинарников Terraform (замена releases.hashicorp.com для РФ): https://hc-mirror.mws.cloud/terraform/
- MWS Terraform provider: https://mws.ru/docs/cloud-platform/terraform/provider.html
- Terraform quickstart: https://mws.ru/docs/cloud-platform/terraform/general/terraform-quickstart.html
- Network/subnet: https://mws.ru/docs/cloud-platform/terraform/general/resources-network-and-subnet.html
- External addresses: https://mws.ru/docs/cloud-platform/terraform/general/resources-ip.html
- Egress NAT: https://mws.ru/docs/cloud-platform/terraform/provider/resources/vpc_egress_nat.html
- Managed Kubernetes cluster: https://mws.ru/docs/cloud-platform/mk8s/general/cluster-create.html
- Managed Kubernetes node group: https://mws.ru/docs/cloud-platform/terraform/provider/resources/mk8s_node_group.html
- Firewall rule: https://mws.ru/docs/cloud-platform/terraform/provider/resources/vpc_firewall_rule.html
