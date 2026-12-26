locals {
  subnet = "10.133.145"

  nodes = {
    lb1  = { group = "lb", ip = 11, cpu = 1, memory = "512MiB", nesting = false }
    app1 = { group = "app", ip = 12, cpu = 2, memory = "768MiB", nesting = true }
    app2 = { group = "app", ip = 13, cpu = 2, memory = "768MiB", nesting = true }
    db1  = { group = "db", ip = 14, cpu = 2, memory = "768MiB", nesting = false }
    db2  = { group = "db", ip = 15, cpu = 2, memory = "768MiB", nesting = false }
    mon1 = { group = "monitoring", ip = 16, cpu = 2, memory = "1536MiB", nesting = false }
    ci1  = { group = "ci", ip = 17, cpu = 2, memory = "1536MiB", nesting = true }
  }

  ssh_key = trimspace(file(pathexpand("~/.ssh/lab_ed25519.pub")))
}

resource "lxd_instance" "node" {
  for_each = local.nodes

  name  = each.key
  image = "ubuntu:24.04"
  type  = "container"

  config = {
    "limits.cpu"           = tostring(each.value.cpu)
    "limits.memory"        = each.value.memory
    "security.nesting"     = tostring(each.value.nesting)
    "cloud-init.user-data" = "#cloud-config\n${yamlencode({ ssh_authorized_keys = [local.ssh_key] })}"
  }

  device {
    name = "eth0"
    type = "nic"
    properties = {
      network        = "lxdbr0"
      "ipv4.address" = "${local.subnet}.${each.value.ip}"
    }
  }

  device {
    name = "root"
    type = "disk"
    properties = {
      pool = "default"
      path = "/"
      size = "5GiB"
    }
  }
}

resource "local_file" "inventory" {
  filename        = "${path.module}/../ansible/inventories/lab/hosts.ini"
  file_permission = "0644"

  content = join("\n", concat(
    [for g in distinct([for n in values(local.nodes) : n.group]) : join("\n", concat(
      ["[${g}]"],
      [for name, n in local.nodes : "${name} ansible_host=${local.subnet}.${n.ip}" if n.group == g],
      [""]
    ))],
    ["[all:vars]", "ansible_user=ubuntu", "ansible_ssh_private_key_file=~/.ssh/lab_ed25519", ""]
  ))
}
