# Azure 계정 없이 가짜 공급자로 계획만 확인한다.
mock_provider "azurerm" {}

run "default_has_no_vm" {
  command = plan
  assert {
    condition     = length(azurerm_linux_virtual_machine.vm) == 0 && length(azurerm_public_ip.vm) == 0
    error_message = "기본값에서는 VM과 공인 IP가 없어야 한다."
  }
  assert {
    condition     = length(azurerm_network_security_rule.ssh) == 0
    error_message = "허용 IP를 적지 않으면 SSH 규칙이 없어야 한다."
  }
}

run "vm_without_key_fails" {
  command = plan
  variables { create_vm = true }
  expect_failures = [azurerm_linux_virtual_machine.vm]
}

run "open_ssh_is_rejected" {
  command = plan
  variables { allowed_ssh_cidr = "0.0.0.0/0" }
  expect_failures = [var.allowed_ssh_cidr]
}

run "big_vm_is_rejected" {
  command = plan
  variables { vm_size = "Standard_D4s_v5" }
  expect_failures = [var.vm_size]
}

run "vm_on_is_free_size_without_public_ip" {
  command = plan
  variables {
    create_vm        = true
    allowed_ssh_cidr = "203.0.113.10/32"
    # 테스트용으로 만든 공개키. 짝이 되는 개인키는 보관하지 않는다.
    ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQC0OmZv/5WQjcbV6TOXv67Ij7Dg7QSlD9fYSL1tyWpbtRqL2LuKejTwHJd3SxpqMzczwDhmfkr/d3M1r676PfBuqxtD6YhyQvm+d7hI3eQQHXtuIvTwhzoG3tN9zDcoyecLJWS8x99P92tQ1Og23YmyKN4yDREUF/94HGbZ9Up3bVOSFgbaU/pSJtDV6JAIkDPhe8c68DIz6EEh4X9/r8e/RS/giEux4rRJSmPtcci/x40z4mKaRD7HKOJO8DhzxWoFXfje1UpGIR3fBIz8io2k91foM4GY29qJZUc+drpYd9NDktX7t4pcZ9ZSK2YhmzPU7MsP8S/HhTKmzRQEbXqF test"
  }
  assert {
    condition     = azurerm_linux_virtual_machine.vm[0].size == "Standard_B2ats_v2" && azurerm_linux_virtual_machine.vm[0].os_disk[0].disk_size_gb == 64
    error_message = "무료 대상 크기와 64GB 디스크여야 한다."
  }
  assert {
    condition     = length(azurerm_public_ip.vm) == 0 && azurerm_network_security_rule.ssh[0].source_address_prefix == "203.0.113.10/32"
    error_message = "공인 IP는 따로 켜야 하고, SSH는 적은 IP만 허용해야 한다."
  }
}
