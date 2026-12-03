resource "aws_vpc" "cyberchef" {
  cidr_block = var.cidr_vpc

  tags = {
    Name        = "${var.project_name}-vpc"
    Environment = var.environment
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.cyberchef.id

  tags = {
    Name        = "${var.project_name}-igw"
    Environment = var.environment
  }
}

resource "aws_subnet" "pub-az1" {
  vpc_id            = aws_vpc.cyberchef.id
  cidr_block        = var.cidr-publicsubnet-az1
  availability_zone = var.avzone1

  tags = {
    Name        = "${var.project_name}-public-az1"
    Environment = var.environment
  }
}


resource "aws_subnet" "pub-az2" {
  vpc_id            = aws_vpc.cyberchef.id
  cidr_block        = var.cidr-publicsubnet-az2
  availability_zone = var.avzone2

  tags = {
    Name        = "${var.project_name}-public-az2"
    Environment = var.environment
  }
}


resource "aws_subnet" "priv-az1" {
  vpc_id            = aws_vpc.cyberchef.id
  cidr_block        = var.cidr-privsubnet-az1
  availability_zone = var.avzone1

  tags = {
    Name        = "${var.project_name}-private-az1"
    Environment = var.environment
  }
}

resource "aws_subnet" "priv-az2" {
  vpc_id            = aws_vpc.cyberchef.id
  cidr_block        = var.cidr-privsubnet-az2
  availability_zone = var.avzone2

  tags = {
    Name        = "${var.project_name}-private-az2"
    Environment = var.environment
  }
}

resource "aws_eip" "nat_eip1" {
  domain = "vpc"

  tags = {
    Name        = "${var.project_name}-nat-eip-az1"
    Environment = var.environment
  }
}

resource "aws_eip" "nat_eip2" {
  domain = "vpc"

  tags = {
    Name        = "${var.project_name}-nat-eip-az2"
    Environment = var.environment
  }
}

# One NAT gateway per AZ reduces cross-AZ dependency
resource "aws_nat_gateway" "ng1" {
  allocation_id     = aws_eip.nat_eip1.id
  subnet_id         = aws_subnet.pub-az1.id
  availability_mode = "zonal"
  connectivity_type = "public"

  depends_on = [aws_internet_gateway.gw]

  tags = {
    Name        = "${var.project_name}-NAT-az1"
    Environment = var.environment
  }
}

resource "aws_nat_gateway" "ng2" {
  allocation_id     = aws_eip.nat_eip2.id
  subnet_id         = aws_subnet.pub-az2.id
  availability_mode = "zonal"
  connectivity_type = "public"

  depends_on = [aws_internet_gateway.gw]

  tags = {
    Name        = "${var.project_name}-NAT-az2"
    Environment = var.environment
  }
}


resource "aws_route_table" "public-route" {
  vpc_id = aws_vpc.cyberchef.id

  route {
    cidr_block = var.cidr_route
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name        = "${var.project_name}-public-route-table"
    Environment = var.environment
  }

}


resource "aws_route_table" "priv-route-az1" {
  vpc_id = aws_vpc.cyberchef.id

  route {
    cidr_block     = var.cidr_route
    nat_gateway_id = aws_nat_gateway.ng1.id
  }

  tags = {
    Name        = "${var.project_name}-private-route-az1"
    Environment = var.environment
  }

}

resource "aws_route_table" "priv-route-az2" {
  vpc_id = aws_vpc.cyberchef.id

  route {
    cidr_block     = var.cidr_route
    nat_gateway_id = aws_nat_gateway.ng2.id
  }

  tags = {
    Name        = "${var.project_name}-private-route-az2"
    Environment = var.environment
  }
}

resource "aws_route_table_association" "route-pub-az1" {
  subnet_id      = aws_subnet.pub-az1.id
  route_table_id = aws_route_table.public-route.id
}

resource "aws_route_table_association" "route-pub-az2" {
  subnet_id      = aws_subnet.pub-az2.id
  route_table_id = aws_route_table.public-route.id
}


resource "aws_route_table_association" "route-priv-az1" {
  subnet_id      = aws_subnet.priv-az1.id
  route_table_id = aws_route_table.priv-route-az1.id
}

resource "aws_route_table_association" "route-priv-az2" {
  subnet_id      = aws_subnet.priv-az2.id
  route_table_id = aws_route_table.priv-route-az2.id
}