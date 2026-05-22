# AGENTS.md

## Project Overview

**DevOps Playground** — локальный Kubernetes-кластер для отработки навыков (Vagrant + libvirt + Ansible + K8s).

### VMs in the Cluster

| Hostname | IP | Role | Memory | vCPU |
|----------|-----|------|--------|------|
| control.devops.local | 192.168.121.10 | Control Plane | 4096 MB | 2 |
| worker1.devops.local | 192.168.121.11 | Worker | 3072 MB | 2 |
| worker2.devops.local | 192.168.121.12 | Worker | 3072 MB | 2 |

### Stack

| Component | Version | Location |
|---|---|---|
| OS | Ubuntu 24.04 | All nodes |
| Container runtime | containerd | All nodes |
| Kubernetes | 1.30 | All nodes |
| CNI | Cilium | control (installs) |
| Helm | latest | control |
| Terraform | latest | control |
| Prometheus | Helm | worker1 |
| Grafana | Helm | worker1 |
| Harbor | Docker | worker2 |

## Essential Commands

### Vagrant

```bash
vagrant up           # Start all VMs
vagrant up control   # Start specific VM
vagrant ssh control  # SSH into VM
vagrant halt         # Stop all VMs
vagrant destroy -f   # Destroy all VMs
vagrant reload       # Reload after Vagrantfile changes
vagrant status       # Check status
```

### Ansible

```bash
ansible all -m ping                                  # Ping all hosts
ansible-playbook playbook.yml                        # Run main playbook
ansible-playbook ansible/k8s-cluster.yml             # Run K8s setup only
ansible control -m shell -a "kubectl get nodes"      # Run kubectl on control
```

### Kubernetes

```bash
vagrant ssh control -c "kubectl get nodes -o wide"
vagrant ssh control -c "kubectl get pods -A"
vagrant ssh control -c "kubectl get svc -A"
```

## Project Structure

```
vagrant-playground/
├── Vagrantfile              # VM definitions (libvirt)
├── playbook.yml             # Main entry point
├── inventory.ini            # Ansible inventory
├── ansible.cfg              # Ansible config
├── ansible/
│   ├── k8s-cluster.yml      # K8s setup playbook
│   └── roles/
│       └── kubernetes/       # K8s node role
│           └── tasks/main.yml
├── ROADMAP.md               # Master plan
└── .vagrant/               # Auto-generated SSH keys
```

## SSH Keys

Auto-generated at:
- `.vagrant/machines/control/libvirt/private_key`
- `.vagrant/machines/worker1/libvirt/private_key`
- `.vagrant/machines/worker2/libvirt/private_key`

## Setup Steps (ROADMAP)

1. ✅ Vagrant + libvirt VMs (done before this roadmap)
2. ⬜ **Kubernetes** ← current
3. ⬜ Helm + Ingress
4. ⬜ Monitoring (Prometheus + Grafana)
5. ⬜ Container Registry (Harbor)
6. ⬜ Terraform (IaC)
7. ⬜ CI/CD (Jenkins)
8. ⬜ GitOps (ArgoCD)
9. ⬜ Sample app