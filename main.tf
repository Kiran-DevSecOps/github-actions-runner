terraform {
  backend "s3" {
    bucket = "terraform-state-bucket-030794"
    key    = "github-runner/terraform.tfstate"
    region = "us-east-1"
  }
}

resource "aws_instance" "instances" {
  ami           = var.ami
  instance_type = "t3.small"
  vpc_security_group_ids = var.vpc_security_group_ids
  iam_instance_profile = "workstation-role"

  root_block_device {
    volume_size           = 200
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = {
    Name = "github-runner"
  }

}

resource "null_resource" "ansible" {
  triggers = {
    instance_id = aws_instance.instances.id
  }

  provisioner "remote-exec" {
    connection {
      type     = "ssh"
      user     = "ec2-user"
      password = "DevOps321"
      host     = aws_instance.instances.private_ip
    }

    inline = [
      "sudo bash -c 'printf \"fastestmirror=True\\nmax_parallel_downloads=10\\nminrate=100k\\ntimeout=30\\n\" >> /etc/dnf/dnf.conf'",
      "sudo dnf install --disablerepo=epel -y cloud-utils-growpart lvm2 python3.11-pip",
      "sudo growpart /dev/nvme0n1 4 || [ $? -eq 1 ]",
      "sudo pvresize /dev/nvme0n1p4",
      "if [ $(sudo blockdev --getsize64 /dev/RootVG/varVol) -lt 161061273600 ]; then sudo lvextend -r -L 150G /dev/RootVG/varVol; fi",
      "df -h /var",
      "sudo pip3.11 install ansible",
      "ansible-pull -i localhost, -U https://github.com/Kiran-DevSecOps/github-actions-runner.git runner.yml -e TOKEN=${var.TOKEN}"
    ]
  }
}

variable "TOKEN" {}
variable "ami" {
  default = "ami-0055977a6e828a4f4"
}
variable "vpc_security_group_ids" {
  default = ["sg-02d2ebc3b9af4f158"]
}

