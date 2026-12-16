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

resource "aws_subnet" "public" {
  count = 2

  vpc_id            = aws_vpc.cyberchef.id
  cidr_block        = [var.cidr-publicsubnet-az1, var.cidr-publicsubnet-az2][count.index]
  availability_zone = [var.avzone1, var.avzone2][count.index]

  tags = {
    Name        = "${var.project_name}-public-subnet${count.index + 1}"
    Environment = var.environment
  }
}

resource "aws_subnet" "private" {
  count = 2

  vpc_id            = aws_vpc.cyberchef.id
  cidr_block        = [var.cidr-privsubnet-az1, var.cidr-privsubnet-az2][count.index]
  availability_zone = [var.avzone1, var.avzone2][count.index]

  tags = {
    Name        = "${var.project_name}-private-subnet${count.index + 1}"
    Environment = var.environment
  }
}

resource "aws_eip" "nat_eip" {
  count = 2

  domain = "vpc"

  tags = {
    Name        = "${var.project_name}-nat-eip-az${count.index + 1}"
    Environment = var.environment
  }
}

# One NAT gateway per AZ reduces cross-AZ dependency
resource "aws_nat_gateway" "ng" {
  count = 2

  allocation_id     = aws_eip.nat_eip[count.index].id
  subnet_id         = aws_subnet.public[count.index].id
  availability_mode = "zonal"
  connectivity_type = "public"

  depends_on = [aws_internet_gateway.gw]

  tags = {
    Name        = "${var.project_name}-NAT-az${count.index + 1}"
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

resource "aws_route_table" "private-route" {
  count = 2

  vpc_id = aws_vpc.cyberchef.id

  route {
    cidr_block     = var.cidr_route
    nat_gateway_id = aws_nat_gateway.ng[count.index].id
  }

  tags = {
    Name        = "${var.project_name}-private-route-az${count.index + 1}"
    Environment = var.environment
  }
}

resource "aws_route_table_association" "public" {
  count = 2

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public-route.id
}

resource "aws_route_table_association" "private" {
  count = 2

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private-route[count.index].id
}
