# VPC creation
# IGW creation
# Public, private and Database sybnets creation using two availability zone and also two CIDR's. 
# EIP creation
# NAT gateway creation
# Public, Private and Database route tables creation
# Public route creation 
# Private route creation 
# Database route creation 
# Associate the route tables with subnets 
# vpc peerig 
# adding routes to the vpc peering 


resource "aws_vpc" "main" {
  cidr_block       = var.vpc_cidr

  tags = merge(
    var.common_tags,
    var.vpc_tags,
    {
        Name = "${local.name}-vpc"
    }
  )
  }


resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id 

  tags = merge(
    var.common_tags,
    var.igw_tags,
    {
        Name = "${local.name}-igw"
    }
  )
}


# Need to proviude 2 CIDR blocks 
resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.main.id
  count = length(var.public_subnets_cidr)
  cidr_block = var.public_subnets_cidr[count.index]
  availability_zone = local.azs[count.index]
  map_public_ip_on_launch = true

  tags = merge(
    var.common_tags,
    var.public_subnets_tags,
    {
        Name = "${local.name}-public-${local.azs[count.index]}"
    }
  )
}

resource "aws_subnet" "private" {
  vpc_id     = aws_vpc.main.id
  count = length(var.private_subnets_cidr)
  cidr_block = var.private_subnets_cidr[count.index]
  availability_zone = local.azs[count.index]

  tags = merge(
    var.common_tags,
    var.private_subnets_tags,
    {
        Name = "${local.name}-private-${local.azs[count.index]}"
    }
  )
}

resource "aws_subnet" "database" {
  vpc_id     = aws_vpc.main.id
  count = length(var.database_subnets_cidr)
  cidr_block = var.database_subnets_cidr[count.index]
  availability_zone = local.azs[count.index]

  tags = merge(
    var.common_tags,
    var.database_subnets_tags,
    {
        Name = "${local.name}-database-${local.azs[count.index]}"
    }
  )
}

resource "aws_db_subnet_group" "default" {
  name       = "${local.name}-database-group"
  subnet_ids = aws_subnet.database[*].id

  tags = {
    Name = "${local.name}-database-group"
  }
}


resource "aws_eip" "main" {
  domain = "vpc"
}


resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.main.id
  subnet_id     = aws_subnet.public[0].id

  tags = merge(
    var.common_tags,
    var.ngw_tags,
    {
        Name = "${local.name}-ngw"
    }
  )

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.main]
}



resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.common_tags,
    var.public_rtb_tags,
    {
        Name = "${local.name}-public-rtb"
    }
  )
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.common_tags,
    var.private_rtb_tags,
    {
        Name = "${local.name}-private-rtb"
    }
  )
}

resource "aws_route_table" "database" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.common_tags,
    var.database_rtb_tags,
    {
        Name = "${local.name}-database-rtb"
    }
  )
}

resource "aws_route" "public" {
  route_table_id            = aws_route_table.public.id 
  destination_cidr_block    = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.main.id 
}

resource "aws_route" "private" {
  route_table_id            = aws_route_table.private.id 
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.main.id 
}

resource "aws_route" "database" {
  route_table_id            = aws_route_table.database.id 
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.main.id 
}


resource "aws_route_table_association" "public" {
  count = length(var.public_subnets_cidr)
  subnet_id      = element(aws_subnet.public[*].id, count.index)
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  count = length(var.private_subnets_cidr)
  subnet_id      = element(aws_subnet.private[*].id, count.index)
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "database" {
  count = length(var.database_subnets_cidr)
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database.id
}

resource "aws_vpc_peering_connection" "main" {
  vpc_id        = aws_vpc.main.id # Requester VPC ID
  count   = var.is_peering_required ? 1 : 0 
  peer_vpc_id = var.accepter_vpc_id == "" ? data.aws_vpc.default.id : var.accepter_vpc_id
  auto_accept = var.accepter_vpc_id == "" ? "true" : "false"
  #peer_vpc_id   = aws_vpc.bar.id # Accepter VPC ID

  tags = merge(
    var.common_tags,
    var.vpc_peering_tags,
    {
        Name = "${local.name}-pcx"
    }
  )
}

resource "aws_route" "accepter_route" {
  count = var.is_peering_required && var.accepter_vpc_id == "" ? 1 : 0
  route_table_id            = data.aws_route_table.default.route_table_id # Accepter default route table, in this case we are using default vpc
  destination_cidr_block    = var.vpc_cidr # destination VPC CIDR
  vpc_peering_connection_id = aws_vpc_peering_connection.main[0].id
}

resource "aws_route" "public_route" {
  route_table_id            = aws_route_table.public.id
  destination_cidr_block    = data.aws_vpc.default.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.main[0].id
}

resource "aws_route" "private_route" {
  route_table_id            = aws_route_table.private.id
  destination_cidr_block    = data.aws_vpc.default.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.main[0].id
}

resource "aws_route" "database_route" {
  route_table_id            = aws_route_table.database.id
  destination_cidr_block    = data.aws_vpc.default.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.main[0].id
}