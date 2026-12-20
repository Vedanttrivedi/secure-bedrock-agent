variable "remote_backend_s3"{
    type=string
    default="secure-agent-remote-backend1"
    description = "Remote bucket name for state file"
}

variable "versioning" {
  type=bool
  default = true
  description = "Versioning for remote state backend bucket"
}

variable "kms_key_arn" {
  description = "ARN of an existing KMS key. Leave null to create a new KMS key automatically."
  type        = string
  default     = null
}