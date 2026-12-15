# AWS-Based Web Hosting, Automated Backup and Monitoring

## Project Overview
This project demonstrates AWS-based web hosting, automated S3 backups, and infrastructure monitoring using Amazon EC2, IAM, S3, CloudWatch, and SNS.

## Architecture
User → Internet → EC2 → Nginx Web Server
EC2 → IAM Instance Role → S3 Backup Bucket
EC2 → CloudWatch Agent → CloudWatch Metrics
CloudWatch Alarm → SNS Email Notification

## AWS Services
| Service | Purpose |
|---|---|
| EC2 | Web server hosting |
| VPC | Network infrastructure |
| IAM | Secure instance-role access |
| S3 | Automated backup storage |
| CloudWatch | Monitoring and alarms |
| CloudWatch Agent | Memory and disk metrics |
| SNS | Email notifications |

## Implementation

### EC2 and Nginx
- Amazon Linux 2023.
- Nginx installed and enabled at startup.
- Public HTTP access verified successfully.

### IAM
- EC2 IAM instance profile.
- Temporary role credentials.
- No static AWS access keys on EC2.

### S3 Backup
- Bash backup script.
- Nginx configuration and logs archived.
- Archives uploaded to S3.
- Daily cron scheduling verified.

### CloudWatch and SNS
- CloudWatch Agent configured.
- Memory and disk metrics verified.
- CPU alarm threshold: 70%.
- SNS alarm notification action configured.

### Security
- SSH access restricted to a trusted IP.
- IAM roles used instead of static credentials.
- S3 HTTPS-only bucket policy.
- Credentials and private keys excluded from Git.

## Repository Structure
- `ec2/` - EC2 User Data
- `s3-backup/` - Automated backup script
- `cloudwatch/` - Monitoring configuration
- `architecture/` - Architecture documentation
- `screenshots/` - Implementation evidence
- `docs/` - Project documentation
- `iam/` - IAM examples

## Verification
- Nginx returned HTTP 200 OK.
- EC2 IAM role verified.
- S3 automated backups succeeded.
- CloudWatch memory and disk metrics verified.
- CPU alarm verified in OK state.
- SNS alarm action verified.

## Project Limitations
- CloudWatch Agent collects memory and disk metrics, not log files.
- CPU monitoring uses the EC2 CloudWatch metric.
- ALB target health was not successfully established.
- This is a hands-on learning project, not a production deployment.

## Future Improvements
- Terraform infrastructure as code
- Jenkins CI/CD
- Ansible configuration management
- Docker and Kubernetes
- Prometheus and Grafana

## Author
Richa Priydarshi

GitHub: https://github.com/Rpdrich
Jenkins CI/CD webhook integration test.
