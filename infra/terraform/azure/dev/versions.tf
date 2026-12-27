terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }

  # state는 지금 내 PC에만 둔다. Azure 계정을 만든 뒤 Blob 저장소로 옮긴다(README 참고).
}

provider "azurerm" {
  features {}
  # 구독 ID는 코드에 적지 않고 환경 변수 ARM_SUBSCRIPTION_ID로 넘긴다.
}
