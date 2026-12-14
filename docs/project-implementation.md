# Project Implementation

## 1. EC2 Web Hosting
- Launched Amazon Linux 2023 EC2 instance.
- Installed and configured Nginx.
- Enabled Nginx at system startup.
- Verified public website using HTTP 200 OK.

## 2. IAM Security
- Attached EC2 instance profile and IAM role.
- Used temporary credentials from the instance role.
- Avoided storing static AWS credentials on EC2.

## 3. S3 Automated Backup
- Created a Bash backup script.
- Archived Nginx configuration and access/error logs.
- Uploaded backup archives to Amazon S3.
- Configured daily cron scheduling at 02:00 UTC.

## 4. CloudWatch Monitoring
- Installed and configured CloudWatch Agent.
- Collected memory and disk utilization metrics.
- Created CPU utilization alarm with 70% threshold.
- Connected alarm notifications to SNS email.

## 5. Verification
- Nginx HTTP response: 200 OK.
- S3 backup uploads: successful.
- Memory and disk metrics: verified.
- CPU alarm: OK.
- SNS alarm action: verified.

## 6. Limitations
- CloudWatch Agent currently collects memory and disk metrics, not log files.
- CPU monitoring uses the EC2 CloudWatch metric.
- ALB target health was not successfully established.
- This is a learning project, not a production deployment.
