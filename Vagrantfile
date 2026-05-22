Vagrant.configure("2") do |config|
  config.vm.synced_folder ".", "/vagrant", disabled: true

  # ─── Global libvirt defaults ───
  config.vm.provider :libvirt do |libvirt|
    libvirt.uri = 'qemu:///system'
    libvirt.memory = 3072
    libvirt.cpus = 2
    libvirt.nested = true
    libvirt.disk_bus = 'virtio'
    libvirt.video_type = 'virtio'
  end

  config.vm.box = "alvistack/ubuntu-24.04"
  config.ssh.insert_key = true

  # ─── Control Plane ───
  config.vm.define "control" do |node|
    node.vm.hostname = "control.devops.local"
    node.vm.network :private_network, ip: "192.168.121.10"

    node.vm.provider :libvirt do |lv|
      lv.memory = 4096
      lv.cpus = 2
    end

    node.vm.provision "shell", inline: <<-SHELL
      swapoff -a 2>/dev/null || true
      sed -i '/ swap / s/^\(.*\)$/#\1/' /etc/fstab 2>/dev/null || true
      apt update && apt install -y vim git curl wget net-tools gnupg ca-certificates
      cat > /etc/modules-load.d/k8s.conf << EOF
overlay
br_netfilter
EOF
      modprobe overlay 2>/dev/null; modprobe br_netfilter 2>/dev/null
      cat > /etc/sysctl.d/99-k8s.conf << EOF
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
      sysctl --system 2>/dev/null || true
    SHELL
  end

  # ─── Worker 1 ───
  config.vm.define "worker1" do |node|
    node.vm.hostname = "worker1.devops.local"
    node.vm.network :private_network, ip: "192.168.121.11"

    node.vm.provider :libvirt do |lv|
      lv.memory = 3072
      lv.cpus = 2
    end

    node.vm.provision "shell", inline: <<-SHELL
      swapoff -a 2>/dev/null || true
      sed -i '/ swap / s/^\(.*\)$/#\1/' /etc/fstab 2>/dev/null || true
      apt update && apt install -y vim git curl wget net-tools gnupg ca-certificates
      cat > /etc/modules-load.d/k8s.conf << EOF
overlay
br_netfilter
EOF
      modprobe overlay 2>/dev/null; modprobe br_netfilter 2>/dev/null
      cat > /etc/sysctl.d/99-k8s.conf << EOF
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
      sysctl --system 2>/dev/null || true
    SHELL
  end

  # ─── Worker 2 ───
  config.vm.define "worker2" do |node|
    node.vm.hostname = "worker2.devops.local"
    node.vm.network :private_network, ip: "192.168.121.12"

    node.vm.provider :libvirt do |lv|
      lv.memory = 3072
      lv.cpus = 2
    end

    node.vm.provision "shell", inline: <<-SHELL
      swapoff -a 2>/dev/null || true
      sed -i '/ swap / s/^\(.*\)$/#\1/' /etc/fstab 2>/dev/null || true
      apt update && apt install -y vim git curl wget net-tools gnupg ca-certificates
      cat > /etc/modules-load.d/k8s.conf << EOF
overlay
br_netfilter
EOF
      modprobe overlay 2>/dev/null; modprobe br_netfilter 2>/dev/null
      cat > /etc/sysctl.d/99-k8s.conf << EOF
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
      sysctl --system 2>/dev/null || true
    SHELL
  end
end