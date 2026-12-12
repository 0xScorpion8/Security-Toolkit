# Security-Toolkit / Port_Scanner_TCP

# Multi-threaded Port Scanner

A TCP port scanner written in Python. It scans a range of IPv4 addresses and a set of ports in parallel, and reports the open ports with their service names.

> **Use only on systems you own or are explicitly authorized to test.**

## Features

- Scans a single IP or an IP range (`192.168.1.1-192.168.1.20`)
- Accepts single ports, ranges and lists (`80`, `1-1024`, `22,80,443,8000-8100`)
- Thread pool for fast parallel scanning (configurable)
- Prints open ports as they are found, then a sorted summary
- Input validation with clear error messages
- Command-line mode and interactive mode
- No third-party dependencies (standard library only)

## Requirements

Python 3.9 or newer.

## Usage

```bash
# Scan one host, ports 1-1024
python port_scanner.py 192.168.1.5 -p 1-1024

# Scan an IP range, specific ports, 200 threads, 0.5 s timeout
python port_scanner.py 10.0.0.1-10.0.0.20 -p 22,80,443,8000-8100 -t 200 --timeout 0.5

# Also show closed or filtered ports
python port_scanner.py 192.168.1.5 -p 1-100 -v

# Interactive mode (prompts for target and ports)
python port_scanner.py
```

### Options

| Option | Description | Default |
| --- | --- | --- |
| `target` | Single IP or range `start-end` | prompt |
| `-p`, `--ports` | Ports to scan | prompt |
| `-t`, `--threads` | Number of worker threads | 100 |
| `--timeout` | Seconds to wait per port | 1.0 |
| `-v`, `--verbose` | Also print closed or filtered ports | off |
| `-y`, `--yes` | Skip the confirmation for scans above 100,000 probes | off |

## Example output

```
Scanning 1 host(s) x 11 port(s) = 11 probes with 100 threads...

[+] 127.0.0.1:8765 OPEN (unknown)

--- Scan summary ---
Probed 1 host(s) x 11 port(s) in 0.00s
1 open port(s):
  127.0.0.1:8765  unknown
```

## How it works

Each (IP, port) pair is probed with a TCP `connect_ex()` call inside a `ThreadPoolExecutor`. A port that accepts the connection is reported as open. A port that refuses or does not answer within the timeout is reported as closed or filtered. This is a full TCP connect scan, so it is more visible in logs than a SYN scan.

## Disclaimer

Scanning systems without permission may be illegal. The author is not responsible for misuse of this tool.
