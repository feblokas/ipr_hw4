# ДЗ-4. Облака

Малыгин Артём Витальевич

Ожидаемая оценка: 8 + 2 за Terraform = 10

Использован Hetzner Cloud

## 4 балла

Вошёл в консоль Hetzner Cloud!!! супер.

![](hetzner_screen.png)

## 6 баллов

Создал сеть, подсеть и ВМ с Ubuntu 24.04:

- Сеть: `10.0.0.0/16`
- Подсеть: `10.0.0.0/16`
- Внутренний IP: `10.0.0.2`
- Внешний IP: `5.222.77.86`

SSH разрешён только с моего IP

![](level6/network_screen.png)

![](level6/vm_screen.png)

Подключился по SSH, выполнил `hostname` и `ip -brief address`.

![](level6/ssh_screen.png)

[Конфигурация Terraform](level6/main.tf).

## 8 баллов

Создал две ВМ без публичных IP и балансировщик с публичным IP.

На каждой ВМ запущен HTTP-сервер на Python, на которых амням сообщает имя ВМ :)

Схема:

```mermaid
graph TD
    A[Internet] --> B[Balancer 10.0.0.2]
    B --> C[node1 10.0.0.3]
    B --> D[node2 10.0.0.4]
```

Все три устройства находятся в сети `10.0.0.0/16`.
Публичный IP балансировщика — `5.222.77.86`.

Балансировка осуществляется по round robin.
Health checks: HTTP, порт 80, путь `/`, интервал 10 секунд, тайм-аут 5 секунд, 3 неудачные проверки.

С помощью iptables на обеих ВМ разрешил доступ к порту 80 только с IP балансировщика:

```bash
iptables -A INPUT -p tcp -s 10.0.0.2 --dport 80 -j ACCEPT
iptables -A INPUT -p tcp --dport 80 -j DROP
```

Проверки:

1. Сделал 10 запросов к балансировщику. Ответы от node1 и node2 чередуются.
2. Остановил HTTP-сервер на node1 (`systemctl stop web`). После срабатывания health checks все запросы идут на node2.
3. Попробовал обратиться с node1 напрямую к node2 (`curl -m 5 10.0.0.4`). Получил таймаут.

На скриншоте также видны правила iptables и отсутствие публичного IP у node1. У node2 публичные IP также отключены в конфигурации Terraform.

![](level8/screen.png)

[Конфигурация Terraform](level8/level8.tf).

[Скрипт инициализации ВМ](level8/init.sh).

## Terraform (+2 балла)

Оба уровня полностью разворачиваются через Terraform.

Для запуска нужен API-токен Hetzner Cloud с правами Read & Write:

```bash
read -rs HCLOUD_TOKEN
export HCLOUD_TOKEN
```

Для уровня 6 также нужно заменить SSH-ключ и IP в конфигурации на свои.

В директории `level6` или `level8` выполнить:

```bash
terraform init
terraform plan
terraform apply
```

Для удаления:

```bash
terraform destroy
```


При выполнении задания помогал амням:

![](amnyam.png)
