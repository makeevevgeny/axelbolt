<<<<<<< HEAD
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
=======
# axelbolt



## Getting started

To make it easy for you to get started with GitLab, here's a list of recommended next steps.

Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!

## Add your files

- [ ] [Create](https://docs.gitlab.com/ee/user/project/repository/web_editor.html#create-a-file) or [upload](https://docs.gitlab.com/ee/user/project/repository/web_editor.html#upload-a-file) files
- [ ] [Add files using the command line](https://docs.gitlab.com/ee/gitlab-basics/add-file.html#add-a-file-using-the-command-line) or push an existing Git repository with the following command:

```
cd existing_repo
git remote add origin https://gitlab.services.mts.ru/mws-l2-private-k8s/clients/axelbolt.git
git branch -M master
git push -uf origin master
```

## Integrate with your tools

- [ ] [Set up project integrations](https://gitlab.services.mts.ru/mws-l2-private-k8s/clients/axelbolt/-/settings/integrations)

## Collaborate with your team

- [ ] [Invite team members and collaborators](https://docs.gitlab.com/ee/user/project/members/)
- [ ] [Create a new merge request](https://docs.gitlab.com/ee/user/project/merge_requests/creating_merge_requests.html)
- [ ] [Automatically close issues from merge requests](https://docs.gitlab.com/ee/user/project/issues/managing_issues.html#closing-issues-automatically)
- [ ] [Enable merge request approvals](https://docs.gitlab.com/ee/user/project/merge_requests/approvals/)
- [ ] [Automatically merge when pipeline succeeds](https://docs.gitlab.com/ee/user/project/merge_requests/merge_when_pipeline_succeeds.html)

## Test and Deploy

Use the built-in continuous integration in GitLab.

- [ ] [Get started with GitLab CI/CD](https://docs.gitlab.com/ee/ci/quick_start/index.html)
- [ ] [Analyze your code for known vulnerabilities with Static Application Security Testing(SAST)](https://docs.gitlab.com/ee/user/application_security/sast/)
- [ ] [Deploy to Kubernetes, Amazon EC2, or Amazon ECS using Auto Deploy](https://docs.gitlab.com/ee/topics/autodevops/requirements.html)
- [ ] [Use pull-based deployments for improved Kubernetes management](https://docs.gitlab.com/ee/user/clusters/agent/)
- [ ] [Set up protected environments](https://docs.gitlab.com/ee/ci/environments/protected_environments.html)

***

# Editing this README

When you're ready to make this README your own, just edit this file and use the handy template below (or feel free to structure it however you want - this is just a starting point!). Thank you to [makeareadme.com](https://www.makeareadme.com/) for this template.

## Suggestions for a good README
Every project is different, so consider which of these sections apply to yours. The sections used in the template are suggestions for most open source projects. Also keep in mind that while a README can be too long and detailed, too long is better than too short. If you think your README is too long, consider utilizing another form of documentation rather than cutting out information.

## Name
Choose a self-explaining name for your project.

## Description
Let people know what your project can do specifically. Provide context and add a link to any reference visitors might be unfamiliar with. A list of Features or a Background subsection can also be added here. If there are alternatives to your project, this is a good place to list differentiating factors.

## Badges
On some READMEs, you may see small images that convey metadata, such as whether or not all the tests are passing for the project. You can use Shields to add some to your README. Many services also have instructions for adding a badge.

## Visuals
Depending on what you are making, it can be a good idea to include screenshots or even a video (you'll frequently see GIFs rather than actual videos). Tools like ttygif can help, but check out Asciinema for a more sophisticated method.

## Installation
Within a particular ecosystem, there may be a common way of installing things, such as using Yarn, NuGet, or Homebrew. However, consider the possibility that whoever is reading your README is a novice and would like more guidance. Listing specific steps helps remove ambiguity and gets people to using your project as quickly as possible. If it only runs in a specific context like a particular programming language version or operating system or has dependencies that have to be installed manually, also add a Requirements subsection.

## Usage
Use examples liberally, and show the expected output if you can. It's helpful to have inline the smallest example of usage that you can demonstrate, while providing links to more sophisticated examples if they are too long to reasonably include in the README.

## Support
Tell people where they can go to for help. It can be any combination of an issue tracker, a chat room, an email address, etc.

## Roadmap
If you have ideas for releases in the future, it is a good idea to list them in the README.

## Contributing
State if you are open to contributions and what your requirements are for accepting them.

For people who want to make changes to your project, it's helpful to have some documentation on how to get started. Perhaps there is a script that they should run or some environment variables that they need to set. Make these steps explicit. These instructions could also be useful to your future self.

You can also document commands to lint the code or run tests. These steps help to ensure high code quality and reduce the likelihood that the changes inadvertently break something. Having instructions for running tests is especially helpful if it requires external setup, such as starting a Selenium server for testing in a browser.

## Authors and acknowledgment
Show your appreciation to those who have contributed to the project.

## License
For open source projects, say how it is licensed.

## Project status
If you have run out of energy or time for your project, put a note at the top of the README saying that development has slowed down or stopped completely. Someone may choose to fork your project or volunteer to step in as a maintainer or owner, allowing your project to keep going. You can also make an explicit request for maintainers.
>>>>>>> c26e721f56967275651499757494d04b9f571a45
