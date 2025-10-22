# 🌐 Terraform VPC Setup with Web Servers and Load Balancer

This project demonstrates how to deploy a **VPC with subnets, web servers, a security group, an S3 bucket, and an Application Load Balancer** on AWS using Terraform.  

---

## 🏗️ Infrastructure Overview

The following resources are created:

- **VPC**: Custom VPC with your specified CIDR block  
- **Subnets**: 2 public subnets in different availability zones (`us-east-1a` and `us-east-1b`)  
- **Internet Gateway**: Allows internet access for public subnets 🌍  
- **Route Table**: Routes all internet traffic through the IGW  
- **Security Group**: Allows HTTP (80) and SSH (22) access 🔒  
- **S3 Bucket**: For storing project assets or files 📦  
- **EC2 Instances**: 2 web servers with Apache installed  
- **Application Load Balancer (ALB)**: Distributes traffic between the web servers ⚖️  
- **Target Groups & Listeners**: Connect ALB to EC2 instances  

---

## ⚡ How It Works

1. **VPC & Networking**:  
   Terraform creates a VPC, 2 public subnets, an Internet Gateway, and a route table. Each subnet is associated with the route table to allow internet access.  

2. **Security**:  
   A security group is attached to EC2 instances and ALB. It allows HTTP traffic from anywhere and SSH access.  

3. **Web Servers**:  
   Each EC2 instance runs a `userdata.sh` script that:  
   - Installs Apache  
   - Gets the instance ID dynamically  
   - Creates a simple HTML portfolio page with some animation 🎨  
   - Starts Apache automatically  

4. **Load Balancing**:  
   The ALB distributes incoming HTTP traffic to both EC2 instances via a target group.  

---

## 💻 User Data Scripts

Each EC2 instance runs a shell script on boot (`userdata.sh` or `userdata1.sh`) to automatically set up a web server:

- Installs Apache and AWS CLI  
- Creates a simple animated HTML page displaying the instance ID  
- Optionally downloads files from an S3 bucket  
- Starts Apache and enables it on boot  

Example content on the web page:

```html
<h1>Terraform Project Server 1</h1>
<h2>Instance ID: i-xxxxxxxxxxxx</h2>
<p>ANURAG JOSYULA</p>
