# DevOps Playground — Roadmap

## Цель

Полноценный локальный кластер для отработки DevOps-навыков: Kubernetes, инфраструктура как код, CI/CD, мониторинг, GitOps.

## Архитектура

```
┌─────────────────────────────────────────────────┐
│  control.devops.local (3072 MB, 2 vCPU)         │
│  ┌───────────────────────────────────────────┐  │
│  │  Kubernetes Control Plane                  │  │
│  │  Kube-APIServer, etcd, Scheduler, Controller │ │
│  │  Helm, kubectl, Terraform                  │  │
│  │  Ingress Controller (NGINX)                │  │
│  └───────────────────────────────────────────┘  │
├─────────────────────────────────────────────────┤
│  worker1.devops.local (2048 MB, 2 vCPU)         │
│  ┌───────────────────────────────────────────┐  │
│  │  Kubernetes Worker Node                    │  │
│  │  kubelet, containerd, CNI                  │  │
│  │  Prometheus + Grafana                      │  │
│  └───────────────────────────────────────────┘  │
├─────────────────────────────────────────────────┤
│  worker2.devops.local (2048 MB, 2 vCPU)         │
│  ┌───────────────────────────────────────────┐  │
│  │  Kubernetes Worker Node                    │  │
│  │  kubelet, containerd, CNI                  │  │
│  │  Harbor (Container Registry)               │  │
│  └───────────────────────────────────────────┘  │
└─────────────────────────────────────────────────┘
```

## Путь по шагам

### Шаг 1: Подготовка кластера — Docker и Kubernetes ✅
- Ansible: установка containerd, Kubernetes (kubeadm), kubectl
- Инициализация кластера на control
- Присоединение worker-нод
- Cilium как CNI

### Шаг 2: Helm и базовые add-ons ✅
- Установка Helm
- NGINX Ingress Controller
- metrics-server

### Шаг 3: Мониторинг — Prometheus + Grafana ⬜
- ✅ metrics-server (done)
- ⬜ Prometheus (через Helm)
- ⬜ Grafana
- ⬜ kube-state-metrics

### Шаг 4: Container Registry (Harbor) ⬜
- Установка Harbor на worker2
- Настройка insecure-registry для K8s

### Шаг 5: Terraform — инфраструктура как код ⬜
- Terraform для управления VM (libvirt provider)
- Migrate Vagrantfile → Terraform (или Terraform + Vagrant вместе)
- Форматирование инфраструктуры в код

### Шаг 6: CI/CD пайплайн ⬜
- Jenkins или GitLab Runner
- Автоматическая сборка и деплой

### Шаг 7: GitOps с ArgoCD ⬜
- ArgoCD для управления приложениями в K8s
- Git-репозиторий с манифестами

### Шаг 8: Приложение-пример ⬜
- Деплой простого веб-приложения
- С Service, Ingress, HTTPS
- Авто-масштабирование (HPA)

---

## Что добавим в каждом шаге

| Инструмент | Шаг | Где живёт |
|---|---|---|
| containerd | 1 | Все ноды |
| kubeadm, kubelet, kubectl | 1 | Все ноды |
| Cilium (CNI) | 1 | Кластер K8s |
| Helm | 2 | Control Plane |
| NGINX Ingress | 2 | Кластер K8s |
| Prometheus | 3 | worker1 |
| Grafana | 3 | worker1 |
| Harbor | 4 | worker2 |
| Terraform | 5 | Control Plane |
| Jenkins | 6 | worker1 |
| ArgoCD | 7 | Кластер K8s |

## Текущее состояние

- Vagrantfile: 3 ноды, Ubuntu 24.04, libvirt ✅
- Kubernetes: kubeadm + Cilium CNI ✅
- Helm + NGINX Ingress ✅
- metrics-server ✅
- Prometheus/Grafana: не установлены
- Harbor: playbook написан, не тестирован
- Остальное: не установлено

## Правила

- Каждый шаг — отдельный `git commit`
- Ansible playbook расширяется инкрементально
- README.md обновляется после каждого шага
- Ничего не удаляем — только добавляем
