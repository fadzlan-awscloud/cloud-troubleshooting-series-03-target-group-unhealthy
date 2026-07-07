# Cloud Troubleshooting Series (CTS-03)
# ALB Target Group Unhealthy Due to Security Group Misconfiguration

An enterprise-grade production incident response case study demonstrating the systematic investigation, isolation, and recovery of an unhealthy AWS Application Load Balancer (ALB) Target Group caused by an EC2 Security Group misconfiguration.

---

# Executive Incident Brief

| Item | Details |
|------|---------|
| Incident ID | CTS-03 |
| Severity | P1 – Production Service Degradation |
| Environment | Production |
| Cloud Platform | Amazon Web Services (AWS) |
| Region | ap-southeast-1 (Singapore) |
| Service | Customer Web Portal |
| Status | Resolved |
| Engineer | Fadzlan Omar |

---

# Business Impact

Users were unable to access the production web application through the Application Load Balancer.

AWS Target Group continuously reported the backend target as **Unhealthy**, preventing the Application Load Balancer from forwarding client requests.

---

# Objective

Simulate and investigate a production outage involving an unhealthy Application Load Balancer Target Group using an evidence-based troubleshooting methodology rather than assumptions.

This project focuses on practical operational skills expected from a Cloud Support Engineer.

---

# Infrastructure Architecture

```
                    Internet
                         │
                         ▼
          Application Load Balancer
                         │
                    Listener :80
                         │
                         ▼
                 Target Group
               Health Check "/"
                 Port :5000
                         │
                         ▼
                 EC2 Ubuntu Server
                         │
                  Flask Application
                   TCP Port 5000
```

---

# Infrastructure Components

| Component | Purpose |
|----------|---------|
| Terraform | Infrastructure as Code |
| AWS Application Load Balancer | Traffic Distribution |
| AWS Target Group | Backend Health Monitoring |
| Amazon EC2 Ubuntu | Application Server |
| Security Group | Network Access Control |
| Flask | Web Application |
| Python3 | Runtime Environment |

---

# Deployment Workflow

- Designed complete AWS application architecture
- Provisioned infrastructure using Terraform
- Created Security Group
- Provisioned Ubuntu EC2 instance
- Installed Python and Flask automatically using user-data
- Deployed Flask application
- Created Application Load Balancer
- Configured Target Group
- Attached EC2 instance
- Configured HTTP Listener
- Validated successful Terraform deployment

---

# Incident Timeline

## 09:30

Infrastructure deployment completed successfully.

Terraform reported all resources created successfully.

---

## 09:33

Application Load Balancer deployed.

Target Group unexpectedly entered **Unhealthy** state.

Health Check Status:

```
Unhealthy

Reason:
Request timed out
```

---

# Investigation Methodology

Rather than assuming the application had failed, each infrastructure layer was verified individually.

---

## Layer 1 — Operating System

Verified EC2 instance state.

**Result**

- EC2 Running
- Status Checks Passed

---

## Layer 2 — Application Process

Command

```bash
ps aux | grep python3
```

Result

```
python3 /home/ubuntu/app.py
```

Conclusion

✅ Flask process running normally.

---

## Layer 3 — TCP Listener

Command

```bash
sudo ss -tulpn | grep 5000
```

Result

```
0.0.0.0:5000
```

Conclusion

✅ Application listening correctly.

---

## Layer 4 — Local Application Validation

Command

```bash
curl localhost:5000
```

Result

```
CTS-03 Production Application Running
```

Conclusion

✅ Application responding normally.

---

## Layer 5 — Application Logs

Command

```bash
cat /home/ubuntu/app.log
```

Result

Application started successfully without runtime errors.

Conclusion

✅ Flask deployment successful.

---

## Layer 6 — Network Security Review

Reviewed EC2 Security Group.

Inbound Rules

| Port | Status |
|------|--------|
|22|Allowed|
|80|Allowed|
|5000|Missing|

Observation

Although the Flask application was healthy, the Application Load Balancer Health Check communicates directly with TCP Port **5000**.

Without an inbound rule permitting port 5000, every Health Check request timed out.

---

# Root Cause

The EC2 Security Group did not permit inbound TCP Port **5000**, preventing the Application Load Balancer Health Check from reaching the Flask application.

The application itself remained fully operational throughout the incident.

---

# Resolution

Added an additional Security Group inbound rule.

```
Protocol : TCP
Port : 5000
Source : 0.0.0.0/0
```

Terraform applied the Security Group update.

---

# Validation

After the Security Group modification:

Target Group

```
Healthy

1/1 Targets
```

Application Load Balancer immediately resumed successful traffic forwarding.

The production web application became accessible.

---

# Commands Executed

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply

ps aux | grep python3

sudo ss -tulpn | grep 5000

curl localhost:5000

cat /home/ubuntu/app.log

terraform apply
```

---

# Skills Demonstrated

- AWS Application Load Balancer
- Target Group Troubleshooting
- Security Group Analysis
- Infrastructure as Code (Terraform)
- Linux System Administration
- Python Flask Deployment
- TCP Network Diagnostics
- Production Incident Response
- Root Cause Analysis
- Evidence-Based Troubleshooting

---

# Lessons Learned

- A healthy application does not guarantee a healthy infrastructure.
- Always troubleshoot layer-by-layer instead of relying on assumptions.
- Security Groups remain one of the most common causes of Application Load Balancer Health Check failures.
- Validate operating system, application, network listener, and security policies before modifying infrastructure.
- Root Cause Analysis should always be supported by observable evidence rather than prediction.

---

# Future Improvements

- Restrict Port 5000 access to the Application Load Balancer Security Group instead of allowing public access.
- Configure HTTPS Listener using AWS Certificate Manager.
- Replace Flask development server with Gunicorn.
- Enable CloudWatch Logs and Application Load Balancer Access Logs.
- Implement Auto Scaling Group for high availability.
