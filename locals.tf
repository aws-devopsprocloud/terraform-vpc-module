locals {
  name = "${var.project}-${var.environment}"
  azs = slice(data.aws_availability_zones.available_azs.names, 0, 2)
}