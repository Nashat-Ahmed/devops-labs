# 02 - Web server on AWS with Terraform

Infrastructure as code for a single Nginx web server on AWS EC2: Terraform creates a security group and an instance, and a startup script installs and starts Nginx.

## The problem and the solution

**Problem:** creating servers by clicking in the AWS console is slow, hard to repeat and easy to forget to clean up.

**Solution:** the whole setup is described in code. One command creates it, one command destroys it, and the same files give the same result every time.

## Tech stack

Terraform (AWS provider 5.x), AWS EC2, AWS security groups, Amazon Linux 2023, Nginx.

## Architecture

```mermaid
flowchart LR
    U[User browser] -->|HTTP 80| SG[Security group]
    ADM[Admin] -->|SSH 22 from one CIDR| SG
    SG --> EC2[EC2 instance: Amazon Linux 2023]
    EC2 --> N[Nginx started by user_data]
    TF[Terraform] -->|creates| SG
    TF -->|creates| EC2
    SSM[SSM public parameter] -->|latest AMI id| TF
```

## Files

| File | Purpose |
| --- | --- |
| `main.tf` | Provider, AMI lookup, security group, EC2 instance with Nginx install script |
| `variables.tf` | `region`, `instance_type`, `allowed_ssh_cidr` |
| `outputs.tf` | `public_ip` and `url` |

## Installation

Prerequisites: Terraform 1.5 or later, the AWS CLI, an AWS account with credentials configured (`aws configure`), and permission to create EC2 instances and security groups.

```bash
git clone https://github.com/Nashat-Ahmed/devops-labs.git
cd devops-labs/02-terraform-aws-web
```

## Commands

```bash
terraform init                                   # download the AWS provider
terraform fmt                                    # format the code
terraform validate                               # check the syntax
terraform plan -var 'allowed_ssh_cidr=203.0.113.10/32'    # use your own IP
terraform apply -var 'allowed_ssh_cidr=203.0.113.10/32'   # create the resources
terraform output url                             # open this URL in a browser
curl "$(terraform output -raw url)"
terraform destroy -var 'allowed_ssh_cidr=203.0.113.10/32' # delete everything
```

Cost note: a `t3.micro` instance can cost money outside the AWS free tier. Run `terraform destroy` when you are done.

## Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `No valid credential sources found` | AWS credentials are not configured | Run `aws configure`, or set `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` |
| `UnauthorizedOperation` | The IAM user lacks EC2 permissions | Attach a policy that allows EC2 and security group actions |
| `terraform init` cannot download the provider | No internet access or a proxy | Check connectivity and retry |
| The URL does not load right after `apply` | The instance is still booting and installing Nginx | Wait one or two minutes, then retry |
| The URL never loads | The default VPC has no internet gateway, or Nginx failed to start | Check the instance in the console, and read `/var/log/cloud-init-output.log` over SSH |
| `InvalidParameterValue` for the AMI or instance type | The type is not available in your region | Set `-var region=...` or `-var instance_type=...` |
| Cannot SSH | The default `allowed_ssh_cidr` is a placeholder, and no key pair is attached | Set your CIDR. To use SSH, add a `key_name` to the instance |
| `Error acquiring the state lock` | A previous run was interrupted | Make sure no other run is active, then `terraform force-unlock <id>` |

State files can contain sensitive data. Never commit `terraform.tfstate` or `.tfvars` files to Git.

## Screenshots

> Add real screenshots here. Suggested: `terraform plan` output, `terraform apply` result, the web page in the browser, and the instance in the AWS console.
>
> **Placeholder:** `terraform apply` output
>
> **Placeholder:** web page served by Nginx
