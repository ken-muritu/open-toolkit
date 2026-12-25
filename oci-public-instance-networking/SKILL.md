---
name: oci-public-instance-networking
description: Diagnose and configure public network access (SSH port 22, HTTPS port 443) to Oracle Cloud Infrastructure (OCI) compute instances. Covers public IP, public subnet, route table with Internet Gateway, security lists and NSGs, OS firewall and the listening service. Use for "can't SSH into my OCI instance", "port 22 timed out", "OCI instance has no internet", "route table Internet Gateway", "open port 443 on Oracle Cloud", or after creating a new VCN and instance.
---

# OCI Public Instance Networking Skill

## Purpose

Help diagnose and configure public network access to Oracle Cloud Infrastructure compute instances, especially SSH on port 22 and HTTPS on port 443. Always distinguish between:

- VCN and subnet configuration.
- Route-table configuration.
- Security-list or NSG rules.
- Instance public-IP assignment.
- Operating-system firewall rules.
- Services actually listening on the target port.

A successful OCI configuration does not guarantee that an application is reachable.

## Core mental model

For an Internet client to reach an OCI compute instance:

```
Internet client
    ↓
Instance public IPv4 address
    ↓
VCN Internet Gateway
    ↓
Subnet route table
    ↓
Security list and/or NSG ingress rule
    ↓
VNIC and instance
    ↓
Operating-system firewall
    ↓
Process listening on the destination port
```

For outbound internet access:

```
Instance
    ↓
OS firewall and local routing
    ↓
Security-list or NSG egress
    ↓
Subnet route table: 0.0.0.0/0 → Internet Gateway
    ↓
VCN Internet Gateway
    ↓
Internet
```

Every relevant layer must be correct.

## Required checks for SSH access

When diagnosing port 22, check all of the following.

### 1. Instance public IP
Confirm that the instance's primary VNIC has a public IPv4 address. Do not rely on an old address copied from a previous screen. Public IPs can change if they are ephemeral. Always retrieve the current address before testing.

### 2. Subnet type
The instance must be in a public subnet if it is expected to have direct internet connectivity through an Internet Gateway. Confirm:

- The subnet is configured as a public subnet.
- `prohibit_public_ip_on_vnic` is not preventing public-IP assignment.
- The instance VNIC actually has a public IP.

A subnet being labeled "public" is not sufficient if the instance has no public IP.

### 3. Route table
The route table associated with the subnet should normally contain:

```
Destination: 0.0.0.0/0
Target type: Internet Gateway
Target: <the VCN's Internet Gateway>
```

Do not assume the VCN's default route table is the correct table for subnet egress. OCI route tables are association-based: the subnet uses the route table assigned to it. If a route table is empty, there is no explicit default route for internet-bound traffic.

### 4. Internet Gateway
Confirm that the VCN has an Internet Gateway and that it is enabled. The gateway must belong to the same VCN as the subnet.

### 5. Security-list or NSG ingress
At least one applicable security list or NSG must allow TCP port 22. Typical rule:

```
Stateless: No
Source CIDR: 0.0.0.0/0
Protocol: TCP
Destination port: 22
```

A narrower source CIDR is safer when the client's public IP is known. Use `0.0.0.0/0` only when intentionally allowing SSH from anywhere.

Do not confuse source port range (usually All) with destination port (22). For a stateful rule, return traffic is automatically permitted. If a rule is stateless, the reverse-direction rule may also be required.

### 6. Security list attachment
Verify that the security list containing the SSH rule is actually attached to the instance's subnet. A rule in a different security list has no effect.

### 7. Network Security Groups
Check whether the instance VNIC belongs to an NSG. NSG rules can be an additional required layer. Do not conclude that the security list is sufficient without checking NSGs.

### 8. Operating-system firewall
The OCI network can allow traffic while the operating system blocks it. For Linux, check the firewall and listening sockets, for example:

```
sudo ss -lntp
sudo ufw status
sudo firewall-cmd --list-all
```

The exact commands depend on the distribution.

### 9. SSH service and username
Confirm that an SSH daemon is running and listening on the expected address and port. Use the correct image-specific username:

- `ubuntu` for Ubuntu images
- `opc` for Oracle Linux images

Do not assume the username from the key comment or instance name.

### 10. Private key
The SSH client must use the private key corresponding to the public key installed during instance creation. The public key may be shared; the private key must remain secret.

```
chmod 600 /path/to/private-key
ssh -i /path/to/private-key ubuntu@<current-public-ip>
```

Never ask an agent or user to provide a private key in chat.

## Required checks for HTTPS access

Port 443 requires more than a network rule.

### OCI layer
Add an applicable ingress rule:

```
Source CIDR: 0.0.0.0/0
Protocol: TCP
Destination port: 443
```

### Instance layer
Confirm all of the following:

- A web server or application is installed.
- The service is running.
- It listens on port 443.
- It listens on the instance's network interface, not only 127.0.0.1.
- The OS firewall permits TCP 443.
- TLS certificates and configuration are valid.

Useful checks on the instance:

```
sudo ss -lntp | grep ':443'
curl -vk https://127.0.0.1/
```

From another host:

```
curl -vk https://<public-ip>/
```

If port 22 works but port 443 fails, the likely causes are the missing 443 ingress rule, an OS firewall rule, or no service listening on 443.

If the app is published through an outbound-only tunnel (for example Cloudflare Tunnel / `cloudflared`), no inbound 443 rule or local HTTPS service is needed; only SSH needs to stay open.

## Important route-table pitfall

OCI may reject an Internet Gateway route in a route table that is configured as the Internet Gateway's ingress-routing table. An error such as:

```
Rules in the route table must use private IP as a target.
```

or a route table that is empty (no rules) means that this route table is being used for Internet Gateway ingress routing and cannot be used for ordinary subnet internet egress in that way.

Recommended recovery:

1. Create a separate route table for the public subnet.
2. Add `0.0.0.0/0 → Internet Gateway`.
3. Associate the new route table with the public subnet.
4. Leave the Internet Gateway's ingress-routing table unchanged unless there is a specific ingress-routing requirement.
5. Always verify the subnet's final route-table association after saving.

## Safe diagnostic sequence

Use this order to avoid guessing:

1. Identify the instance OCID, VNIC, subnet, VCN, and region.
2. Retrieve the current public IP from the VNIC.
3. Inspect the subnet: public/private status, route-table association, security-list association, NSGs.
4. Inspect the associated route table.
5. Confirm the Internet Gateway exists and is enabled.
6. Inspect applicable ingress and egress rules.
7. Test TCP connectivity to port 22.
8. If SSH succeeds, inspect the instance: listening sockets, OS firewall, SSH service.
9. For port 443, separately verify: OCI rule, OS firewall, HTTPS service, TLS configuration.
10. Read the affected OCI resources again after any configuration change.

Do not report "the network is fixed" solely because a route rule or security rule was created. Confirm the resulting association and, where possible, test the port.

## Console navigation pattern

```
Networking → Virtual cloud networks → <VCN> → Subnets → <subnet>
```

From the subnet, inspect: subnet access, route table, security lists, network security groups, public-IP behavior.

Route configuration: `VCN → Route Tables → <route table> → Route Rules`.
Security rules: `VCN → Security Lists → <security list> → Ingress Rules / Egress Rules`.

The exact Console labels can vary slightly by UI version, so verify the resource association rather than relying only on the page location.

## Diagnostic messages to report accurately

- "The security list allows SSH" means the rule exists; it does not prove SSH is reachable.
- "The subnet is public" means the subnet is configured for public access; it does not prove the instance has a public IP.
- "The route exists" means the route rule is present; it does not prove the route table is associated with the target subnet.
- "Port 22 is reachable" means connectivity was tested successfully.
- "SSH login works" additionally confirms the public IP, route, security rules, SSH service, username, and key are functional.
- "Port 443 is open" does not prove HTTPS is correctly configured; verify the application and TLS response separately.

## Change-management rules

Before making a network change:

1. Identify the exact target resource.
2. Record the current state.
3. State the precise change.
4. Avoid modifying unrelated rules.
5. Prefer adding a separate route table over repurposing a special-purpose route table.
6. After the change, read back: route-table rules, subnet association, security-list or NSG rules, instance/VNIC public IP.
7. Do not retry a failed mutation blindly. Inspect the error and current state first.

For destructive or broad changes, require explicit confirmation and enumerate the exact resources affected.

## Example instruction to give the agent

> Diagnose public SSH access to my OCI compute instance. First retrieve the current instance public IP and inspect the instance VNIC, subnet, route table, Internet Gateway, security lists, and NSGs. Confirm that the subnet's associated route table has 0.0.0.0/0 targeting the VCN Internet Gateway and that an applicable ingress rule allows TCP port 22. Do not modify anything until you show me the current state and the exact proposed change. If SSH networking is correct, separately inspect the instance OS firewall and whether sshd is listening. Treat HTTPS on port 443 as a separate application and firewall problem.

## Key lessons

- A public subnet, public IP, route, security rule, OS firewall, and listening service are separate requirements.
- The subnet must use the route table containing the Internet Gateway default route.
- The VCN's default route table is not automatically the correct route table for every purpose.
- A security-list rule is not proof of end-to-end connectivity.
- SSH and HTTPS must be diagnosed independently.
- Always verify the current public IP.
- Never expose or request the instance's private SSH key.
- After changes, verify the resulting OCI state rather than relying on a success message.

## Field notes (a self-hosted booking server, Nov 2026)

Observed while launching an Always Free `VM.Standard.A1.Flex` instance for Cal.diy:

- An assistant-created VCN had the Internet Gateway and an SSH ingress rule, yet SSH to the public IP timed out (port 22 and 443 both). The cause was the missing `0.0.0.0/0 → Internet Gateway` route; adding it fixed SSH immediately.
- "Out of capacity for shape VM.Standard.A1.Flex": retry in another availability domain (AD-1 failed, AD-3 succeeded). Smaller shapes (1 OCPU, 6 GB) and Pay As You Go accounts also improve odds.
- When pasting an SSH public key into the launch form, check the review page: a password manager can paste the key twice onto one line (`...my-keyssh-ed25519...`), and the key must not also appear in the cloud-init script box.
- Always Free instances that sit idle can be reclaimed; upgrading the account to Pay As You Go (still free within limits) avoids that.
- The OCI console's built-in assistant sometimes fails create/modify calls ("rejected by the local Console/API adapter"); do the change by hand in the console and then verify with a real connection test.
