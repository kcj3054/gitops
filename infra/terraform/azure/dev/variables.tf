variable "location" {
  description = "리전. 무료 크기의 재고가 없으면 다른 리전으로 바꾼다."
  type        = string
  default     = "koreacentral"
}

variable "create_vm" {
  description = "true면 VM을 만든다. 무료 시간(월 750시간)과 무료 기간을 확인하고 켠다."
  type        = bool
  default     = false
}

variable "create_public_ip" {
  description = "true면 VM에 공인 IP를 붙인다. 요금이 나올 수 있다."
  type        = bool
  default     = false
}

variable "vm_size" {
  description = "무료 계정 대상 크기만 허용한다."
  type        = string
  default     = "Standard_B2ats_v2"

  validation {
    condition     = contains(["Standard_B1s", "Standard_B2ats_v2"], var.vm_size)
    error_message = "무료 대상인 Standard_B1s, Standard_B2ats_v2만 쓸 수 있다."
  }
}

variable "allowed_ssh_cidr" {
  description = "SSH를 허용할 내 IP. 예: 203.0.113.10/32. 비우면 SSH 규칙을 만들지 않는다."
  type        = string
  default     = null

  validation {
    condition     = var.allowed_ssh_cidr == null || (can(cidrhost(var.allowed_ssh_cidr, 0)) && endswith(coalesce(var.allowed_ssh_cidr, "-"), "/32"))
    error_message = "내 IP 하나만 /32로 적는다. 전체 공개(0.0.0.0/0)는 막는다."
  }
}

variable "ssh_public_key" {
  description = "VM에 넣을 SSH 공개키(ssh-rsa ...). create_vm이 true면 필요하다."
  type        = string
  default     = null
}
