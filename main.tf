provider "aws"{
    region = "ap-south-1"
}

resource "aws_vpc" "my_vpc"{
    cidr_block = var.vpc_cidr_block
    enable_dns_hostnames = true
    tags = {
        Name: "${var.env_prefix}-vpc"
    }
}

module "myapp-subnet"{
    source = "./modules/subnet"
    vpc_id = aws_vpc.my_vpc.id
    subnet_cidr_block = var.subnet_cidr_block
    avail_zone = var.avail_zone
    env_prefix = var.env_prefix
    default_route_table_id = aws_vpc.my_vpc.default_route_table_id
}

module "webserver"{
    source = "./modules/webserver"
    vpc_id = aws_vpc.my_vpc.id
    my_ip_address = var.my_ip_address
    env_prefix = var.env_prefix
    public_key_location = var.public_key_location
    instance_type = var.instance_type
    subnet_id = module.myapp-subnet.subnet.id
    image_name = var.image_name
}