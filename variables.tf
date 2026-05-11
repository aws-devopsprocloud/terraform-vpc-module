variable "vpc_cidr" {
  type = string 
  default = "10.0.0.0/16"
}

variable "common_tags" {
  type = map 
  default = {}
}

variable "vpc_tags" {
  type = map 
  default = {}
}

variable "project" {
  
}

variable "environment" {
  
}

variable "igw_tags" {
  type = map 
  default = {}
}

variable "public_subnets_cidr" {
  type = list 

  validation {
    condition     = length(var.public_subnets_cidr) == 2
    error_message = "Requires two public subnet CIDR's."
  }
}

variable "public_subnets_tags" {
  type = map 
  default = {}
}

variable "private_subnets_cidr" {
  type = list 

  validation {
    condition     = length(var.private_subnets_cidr) == 2
    error_message = "Requires two private subnet CIDR's."
  }
}

variable "private_subnets_tags" {
  type = map 
  default = {}
}

variable "database_subnets_cidr" {
  type = list 

  validation {
    condition     = length(var.database_subnets_cidr) == 2
    error_message = "Requires two private subnet CIDR's."
  }
}

variable "database_subnets_tags" {
  type = map 
  default = {}
}

variable "ngw_tags" {
  type = map 
  default = {}
}

variable "public_rtb_tags" {
  type = map 
  default = {}
}

variable "private_rtb_tags" {
  type = map 
  default = {}
}

variable "database_rtb_tags" {
  type = map 
  default = {}
}

variable "is_peering_required" {
  type = bool 
  default = false
}

variable "vpc_peering_tags" {
  type = map 
  default = {}
}

variable "accepter_vpc_id" {
  type = string 
  default = ""
}