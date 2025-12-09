# Device Network Monitor

\_Automated network uptime monitor with

- Slack alerting,
- ShellCheck linting (With Makefile),
- and CI/CD integration.\_

---

## 🚀 Overview

This project provides a **production-ready Bash monitoring script** that continuously checks whether a Chromecast (or any IP-based device) is reachable on the network.

If the device goes **offline**, the script sends a **Slack alert**.  
When it comes **back online**, it sends a **recovery notification**.

This repo demonstrates some fundamentals and includes:

- ✔ Robust Bash script
- ✔ Slack Webhook integration
- ✔ CI/CD with GitHub Actions
- ✔ ShellCheck linting
- ✔ Makefile automation
- ✔ Dry-run mode for testing
- ✔ Logging + cooldown logic to prevent alert spam

---

## 🏗 Architecture

```
┌────────────────────────────┐
│ device_monitor.sh          │
│  - ping Chromecast         │
│  - detect downtime         │
│  - send Slack alerts       │
│  - write log + history     │
└─────────────┬──────────────┘
              │
              │ runs via
              ▼
 ┌─────────────────────────┐
 │ GitHub Actions CI/CD    │
 │  - ShellCheck linting   │
 │  - Dry-run execution    │
 └─────────────────────────┘
```

---

## Features

### ✔ Intelligent Slack Alerts

- Critical alert when device is **unreachable**
- Recovery alert when device returns **online**
- Alert cooldown mechanism to prevent repeated spam

### ✔ DRY RUN Mode

Test safely without sending real Slack messages or performing real pings:

```
bash scripts/device_monitor.sh --dry-run
```

### ✔ CI/CD Support

GitHub Actions validates every commit by running:

- ShellCheck linting
- Dry-run execution
- Environment-variable-based configuration

### ✔ Makefile Support

Standardized developer command:

```
make lint
```

---

## Repository Structure

```
.
├── scripts/
│   └── device_monitor.sh      # Main monitoring script
├── .github/
│   └── workflows/
│       └── run-monitor.yml    # CI/CD pipeline
├── Makefile                   # Local automation (linting)
└── README.md                  # Documentation
```

---

## Installation

### 1. Clone the repository

```
git clone https://github.com/jeremiah-osidele-projects/device-monitor.gitcd

cd device-monitor
```

### 2. Install ShellCheck (for local linting)

**Ubuntu:**

```
sudo apt-get install shellcheck
```

---

## Usage

### Set required environment variables

Generated Webhook for Slack: https://api.slack.com/apps

```
export DEVICE_IP="e.g. 172.16.4.114"
export SLACK_WEBHOOK_URL="https://hooks.slack.com/services/XXXX"
```

### Run normally

```
bash scripts/device_monitor.sh
```

### Run in DRY RUN mode (no Slack, no ping)

```
bash scripts/device_monitor.sh --dry-run
```

This is what CI uses to safely test the script.

---

## CI/CD Workflow (GitHub Actions)

This repository includes an automated CI pipeline in:

```
.github/workflows/run-monitor.yml
```

The pipeline:

1. Installs ShellCheck
2. Runs linting
3. Executes the script in `--dry-run` mode
4. Validates environment variables
5. Ensures the script always works safely before merging

---

## Makefile Commands

Available commands:

### Lint the Bash script

```
make lint
```

This runs:

- ShellCheck
- Basic validation

---

## Logging & State Tracking

The script stores state in:

```
/tmp/chromecast_slack.log
```

This allows it to:

- Detect repeated offline periods
- Avoid spamming Slack
- Send recovery notifications only once

A historical log is written to:

```
/tmp/chromecast_slack.log.history
```

---

## DevOps Concepts Demonstrated

This project showcases several strong DevOps skills:

### **Bash Scripting**

- `set -euo pipefail` for safe execution
- Argument parsing (`--dry-run`)
- JSON Slack payloads
- Logging & idempotency
- Environment-driven configuration

### **Monitoring & Alerting**

- Ping-based health checks
- Failure detection
- Recovery detection
- Cooldown logic

### **CI/CD Automation (GitHub Actions)**

- Automated linting
- Automated testing
- Reproducible builds in Ubuntu runner

### **Makefile Automation**

- Consistent development workflow
- Unified lint command
- Reusable automation entrypoint

---

## Future Enhancements

Potential optional improvements:

- Dockerize monitor script
- systemd service unit
- Cron-scheduled monitoring
- Send alerts to Discord / Teams / Email
- Extend monitoring to multiple devices
