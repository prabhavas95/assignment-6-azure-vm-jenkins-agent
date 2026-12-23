variable "subscription_id" {
  type = string
}

variable "location" {
  type    = string
  default = "centralindia"
}
variable "admin_source_ip" {
  type        = string
  description = "Public IP allowed to connect through SSH"
}