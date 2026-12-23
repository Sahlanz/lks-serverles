# TERRAFORM PRACTICE: fill in every ____[n]____ blank.
# Use README.md (Resources table and Requirements) and TASK.md as your reference.

terraform {
  required_version = ____[1]____            # minimum Terraform version, see Requirements

  required_providers {
    aws     = { source = "hashicorp/aws", version = ____[2]____ }   # AWS provider, major version 5
    archive = { source = "hashicorp/archive", version = "~> 2.4" }
  }

  # Backend values cannot use variables.
  backend "s3" {
    bucket = ____[3]____                    # lks-serverles-tfstate-<your participant number>
    key    = "serverles/terraform.tfstate"
    region = ____[4]____                    # region from Technical Details
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = ____[5]____               # project name
      ManagedBy = ____[6]____               # tool that manages these resources
    }
  }
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "lab_role_arn" {
  type        = ____[7]____                # the type of an ARN string
  description = "ARN of LabRole, passed from the LAB_ROLE_ARN GitHub secret"
}

variable "notification_email" {
  type        = string
  description = "Email for SNS notifications"
}

variable "participant_number" {
  type        = string
  description = "Used to make the S3 bucket name unique"
}
