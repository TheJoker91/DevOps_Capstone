# Project name
variable "project_name" {
  description = "Short project name, used as a prefix for resource names"
  type        = string
  default     = "devops-capstone"
}

# AWS region
variable "region" {
  description = "AWS region for shared resources"
  type        = string
  default     = "us-east-1"
}

# GitHub repository allowed to push images
variable "github_repository" {
  description = "GitHub repository in owner/name form whose workflows may push images"
  type        = string
  default     = "TheJoker91/DevOps_Capstone"
}
# GitHub owner numeric ID
variable "github_owner_id" {
  description = "Immutable numeric ID of the GitHub account that owns the repository"
  type        = string
  default     = "117049941"
}

# GitHub repository numeric ID
variable "github_repository_id" {
  description = "Immutable numeric ID of the GitHub repository"
  type        = string
  default     = "1446137174"
}

variable "domain_name" {
  description = "Public apex domain hosted in Route 53"
  type        = string
  default     = "grandlineusa.online"
}

variable "api_hostname" {
  description = "Public hostname for the API"
  type        = string
  default     = "api.grandlineusa.online"

  validation {
    condition     = endswith(var.api_hostname, ".${var.domain_name}")
    error_message = "api_hostname must be a subdomain of domain_name."
  }
}

variable "api_dev_hostname" {
  description = "Public hostname for the dev API"
  type        = string
  default     = "api-dev.grandlineusa.online"

  validation {
    condition     = endswith(var.api_dev_hostname, ".${var.domain_name}")
    error_message = "api_dev_hostname must be a subdomain of domain_name."
  }
}
