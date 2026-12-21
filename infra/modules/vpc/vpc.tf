## Create VPC
resource "aws_vpc" "ecs_vpc" {
  cidr_block           = "10.0.0.0/22"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    name = "ecs-vpc"
  }
}

resource "aws_subnet" "PublicSubnetA" {

  vpc_id            = aws_vpc.ecs_vpc.id
  cidr_block        = "10.0.0.0/24"
  availability_zone = var.availability_zone[0]
}



resource "aws_subnet" "PublicSubnetB" {

  vpc_id            = aws_vpc.ecs_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = var.availability_zone[1]

}



resource "aws_subnet" "PrivateSubnetA" {

  vpc_id            = aws_vpc.ecs_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = var.availability_zone[0]
}


resource "aws_subnet" "PrivateSubnetB" {

  vpc_id            = aws_vpc.ecs_vpc.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = var.availability_zone[1]
}


resource "aws_internet_gateway" "igw-ecs" {
  vpc_id = aws_vpc.ecs_vpc.id

  tags = {
    Name = "igw-ecs"
  }
}

resource "aws_eip" "ecs_eip" {
  domain = local.domain
}


resource "aws_eip" "ecs_eip1" {
  domain = local.domain
}


resource "aws_nat_gateway" "nat-ecs" {
  allocation_id = aws_eip.ecs_eip.id
  subnet_id     = aws_subnet.PublicSubnetA.id

  tags = {
    Name = "ecs NAT"
  }
  depends_on = [aws_internet_gateway.igw-ecs]
}


resource "aws_nat_gateway" "nat-ecs2" {
  allocation_id = aws_eip.ecs_eip1.id
  subnet_id     = aws_subnet.PublicSubnetB.id

  tags = {
    Name = "ecs NAT 2"
  }
  depends_on = [aws_internet_gateway.igw-ecs]
}

resource "aws_route_table" "ecs_public" {
  vpc_id = aws_vpc.ecs_vpc.id


}

resource "aws_route" "public_route" {
  route_table_id         = aws_route_table.ecs_public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw-ecs.id
}



resource "aws_route_table" "ecs_private" {
  vpc_id = aws_vpc.ecs_vpc.id


}

resource "aws_route_table" "ecs_private2" {
  vpc_id = aws_vpc.ecs_vpc.id


}

resource "aws_route" "private_route" {
  route_table_id         = aws_route_table.ecs_private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat-ecs.id
}

resource "aws_route" "private_route2" {
  route_table_id         = aws_route_table.ecs_private2.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat-ecs2.id
}



resource "aws_route_table_association" "public_route1" {
  subnet_id      = aws_subnet.PublicSubnetA.id
  route_table_id = aws_route_table.ecs_public.id
}

resource "aws_route_table_association" "public_route2" {
  subnet_id      = aws_subnet.PublicSubnetB.id
  route_table_id = aws_route_table.ecs_public.id
}


resource "aws_route_table_association" "private_route1" {
  subnet_id      = aws_subnet.PrivateSubnetA.id
  route_table_id = aws_route_table.ecs_private.id
}


resource "aws_route_table_association" "private_route2" {
  subnet_id      = aws_subnet.PrivateSubnetB.id
  route_table_id = aws_route_table.ecs_private2.id
}


resource "aws_security_group" "sg-ecs" {
  name_prefix = "allow-ecs-" # use name_prefix, not name
  description = "ECS tasks"
  vpc_id      = aws_vpc.ecs_vpc.id

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_3001_ecs" {
  security_group_id            = aws_security_group.sg-ecs.id
  referenced_security_group_id = aws_security_group.sg-alb.id
  from_port                    = 3001
  ip_protocol                  = "tcp"
  to_port                      = 3001
}



resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.sg-ecs.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

}




resource "aws_security_group" "sg-alb" {
  name        = "allow_alb"
  description = "Allow Inbound access from the Internet"
  vpc_id      = aws_vpc.ecs_vpc.id

  tags = {
    Name = "allow_alb"
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_3001_alb" {
  security_group_id = aws_security_group.sg-alb.id
  cidr_ipv4         = var.cidr_ipv4
  ip_protocol       = "-1"

}



resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_alb" {
  security_group_id = aws_security_group.sg-alb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

}