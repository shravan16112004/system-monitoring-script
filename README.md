# linux-system-monitor

A Bash script that checks **disk, memory and CPU usage** on a Linux server, prints a report with the top resource-hungry processes, logs alerts when a threshold is crossed, and can optionally send alerts to Slack.

> Built as part of my DevOps training.

## What it does

- Reports disk usage of `/`, memory usage (based on available memory) and CPU usage (1-second sample)
- Lists the top 5 processes by CPU and by memory
- Compares each value with a threshold and, when exceeded, prints an `ALERT`, appends a timestamped line to a log file, and optionally posts to Slack
- Thresholds and log path are configurable through environment variables

## Requirements

Linux with Bash and the standard tools `df`, `free`, `vmstat`, `ps`, `awk` and `curl` (curl is only needed for Slack alerts).

## Usage

```bash
git clone https://github.com/shravan16112004/linux-system-monitor.git
cd linux-system-monitor
chmod +x system_monitor.sh
./system_monitor.sh
```

Example output:

```
==============================
 System Monitoring Report
 Host: Ubuntuu
 Date: Tue Oct  6 01:44:36 PM UTC 2026
==============================
Disk Usage:   62%
Memory Usage: 28%
CPU Usage:    2%
```

### Configuration

| Variable | Default | Meaning |
|---|---|---|
| `DISK_THRESHOLD` | 80 | Alert when disk usage is above this percentage |
| `MEM_THRESHOLD` | 80 | Alert when memory usage is above this percentage |
| `CPU_THRESHOLD` | 80 | Alert when CPU usage is above this percentage |
| `LOGFILE` | `~/monitor.log` | Where alerts are appended |
| `SLACK_WEBHOOK_URL` | unset | If set, alerts are also posted to this Slack webhook |

Test an alert by lowering a threshold:

```bash
DISK_THRESHOLD=1 ./system_monitor.sh
cat ~/monitor.log
```

Alert lines look like this:

```
2026-10-06 13:44:37 - Disk usage 62% exceeded 1%
```

## Run it automatically with cron

Run the check every 5 minutes:

```bash
(crontab -l 2>/dev/null; echo "*/5 * * * * $HOME/linux-system-monitor/system_monitor.sh >> $HOME/monitor-run.log 2>&1") | crontab -
crontab -l
```

Cron does not load your shell environment, so to use Slack alerts from cron, set `SLACK_WEBHOOK_URL` at the top of the crontab. Never commit the webhook URL to the repo.

## What I learned

- Parsing command output with `awk` and `sed`
- Writing reusable Bash functions and configurable defaults with `${VAR:-default}`
- Why available memory is a better measure than "used" memory on Linux
- Scheduling checks with cron and keeping secrets out of code

## Possible improvements

- Monitor more filesystems and per-process thresholds
- Send email alerts
- Add alert cooldowns so a sustained problem does not alert every 5 minutes
- Export metrics to Prometheus (node exporter textfile collector)
