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

## Быстрый старт

Скопировать пример переменных:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Заполнить `project`, зоны, размеры node group и имена ресурсов.

Для локального интерактивного запуска можно авторизоваться через federated MWS CLI profile:

```bash
mws init --profile <profile-name>
mws profile activate <profile-name>
mws profile param set project <project> --profile <profile-name>
mws profile param set zone ru-central1-a --profile <profile-name>
```

Terraform provider не использует CLI profile напрямую. Для запуска `terraform plan/apply` нужно выпустить IAM token из активного профиля и передать его в provider:

```bash
export MWS_TOKEN="$(mws iam create-token --profile <profile-name> --format text)"
```

Для CI/автоматизации рекомендуется service account authorized key:

```bash
export MWS_SERVICE_ACCOUNT_AUTHORIZED_KEY_PATH="<path-to-authorized-key.json>"
export MWS_PROJECT="<project>"
export MWS_ZONE="ru-central1-a"
```

Terraform должен быть версии `1.11+`. Обновить локальный бинарник без изменения системной установки можно так:

```bash
mkdir -p ~/bin
curl -fsSLo /tmp/terraform_1.11.4_linux_amd64.zip https://releases.hashicorp.com/terraform/1.11.4/terraform_1.11.4_linux_amd64.zip
unzip -o /tmp/terraform_1.11.4_linux_amd64.zip -d ~/bin
export PATH="$HOME/bin:$PATH"
terraform version
```

Инициализация и применение:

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

- MWS Terraform provider: https://mws.ru/docs/cloud-platform/terraform/provider.html
- Terraform quickstart: https://mws.ru/docs/cloud-platform/terraform/general/terraform-quickstart.html
- Network/subnet: https://mws.ru/docs/cloud-platform/terraform/general/resources-network-and-subnet.html
- External addresses: https://mws.ru/docs/cloud-platform/terraform/general/resources-ip.html
- Egress NAT: https://mws.ru/docs/cloud-platform/terraform/provider/resources/vpc_egress_nat.html
- Managed Kubernetes cluster: https://mws.ru/docs/cloud-platform/mk8s/general/cluster-create.html
- Managed Kubernetes node group: https://mws.ru/docs/cloud-platform/terraform/provider/resources/mk8s_node_group.html
- Firewall rule: https://mws.ru/docs/cloud-platform/terraform/provider/resources/vpc_firewall_rule.html
