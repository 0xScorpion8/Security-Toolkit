#!/usr/bin/env python3
"""
Multi-threaded TCP port scanner.

Scans a range of IPv4 addresses and a set of ports in parallel and reports
the open ones with their service names.

Use only on systems you own or are explicitly authorized to test.

Examples:
    python port_scanner.py 192.168.1.1-192.168.1.20 -p 1-1024
    python port_scanner.py 10.0.0.5 -p 22,80,443,8000-8100 -t 200 --timeout 0.5
    python port_scanner.py            # interactive mode, prompts for input
"""

import argparse
import ipaddress
import socket
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed

LARGE_SCAN_THRESHOLD = 100_000  # ask for confirmation above this many probes


def scan_port(ip, port, timeout):
    """Probe one TCP port. Returns (ip, port, state).

    state is "open", "closed" (closed or filtered), or "error: <reason>".
    """
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
            sock.settimeout(timeout)
            state = "open" if sock.connect_ex((ip, port)) == 0 else "closed"
            return ip, port, state
    except OSError as exc:
        return ip, port, f"error: {exc}"


def service_name(port):
    """Return the well-known service name for a TCP port, or 'unknown'."""
    try:
        return socket.getservbyport(port, "tcp")
    except OSError:
        return "unknown"


def parse_targets(spec):
    """Parse '10.0.0.5' or '10.0.0.1-10.0.0.20' into a list of IP strings."""
    start_text, _, end_text = spec.partition("-")
    try:
        start = ipaddress.IPv4Address(start_text.strip())
        end = ipaddress.IPv4Address((end_text or start_text).strip())
    except ipaddress.AddressValueError as exc:
        raise ValueError(f"Invalid IP address: {exc}")
    if start > end:
        raise ValueError("Start IP must be less than or equal to end IP.")
    return [str(ipaddress.IPv4Address(n)) for n in range(int(start), int(end) + 1)]


def parse_ports(spec):
    """Parse '22,80,1000-1010' into a sorted list of unique ports."""
    ports = set()
    for part in spec.split(","):
        part = part.strip()
        if not part:
            continue
        low_text, _, high_text = part.partition("-")
        try:
            low = int(low_text)
            high = int(high_text) if high_text else low
        except ValueError:
            raise ValueError(f"Invalid port or range: '{part}'")
        if not (1 <= low <= 65535 and 1 <= high <= 65535):
            raise ValueError("Ports must be between 1 and 65535.")
        if low > high:
            raise ValueError(f"Invalid range '{part}': start is greater than end.")
        ports.update(range(low, high + 1))
    if not ports:
        raise ValueError("No ports given.")
    return sorted(ports)


def run_scan(ips, ports, threads, timeout, verbose):
    """Scan every (ip, port) pair in parallel and return the open ones."""
    open_ports = []
    executor = ThreadPoolExecutor(max_workers=threads)
    try:
        futures = [
            executor.submit(scan_port, ip, port, timeout)
            for ip in ips
            for port in ports
        ]
        for future in as_completed(futures):
            ip, port, state = future.result()
            if state == "open":
                open_ports.append((ip, port))
                print(f"[+] {ip}:{port} OPEN ({service_name(port)})", flush=True)
            elif verbose:
                print(f"[-] {ip}:{port} {state.upper()}", flush=True)
    except KeyboardInterrupt:
        print("\nInterrupted, stopping the scan...", file=sys.stderr)
        executor.shutdown(wait=False, cancel_futures=True)
        raise
    else:
        executor.shutdown(wait=True)
    return open_ports


def print_summary(open_ports, host_count, port_count, elapsed):
    """Print a sorted summary of the scan results."""
    print("\n--- Scan summary ---")
    print(f"Probed {host_count} host(s) x {port_count} port(s) in {elapsed:.2f}s")
    if not open_ports:
        print("No open ports found.")
        return
    print(f"{len(open_ports)} open port(s):")
    ordered = sorted(open_ports, key=lambda p: (ipaddress.IPv4Address(p[0]), p[1]))
    for ip, port in ordered:
        print(f"  {ip}:{port}  {service_name(port)}")


def build_parser():
    parser = argparse.ArgumentParser(
        description="Multi-threaded TCP port scanner. Authorized use only."
    )
    parser.add_argument(
        "target", nargs="?",
        help="single IP or range, e.g. 192.168.1.5 or 192.168.1.1-192.168.1.20",
    )
    parser.add_argument(
        "-p", "--ports",
        help="ports to scan, e.g. 80 or 1-1024 or 22,80,443,8000-8100",
    )
    parser.add_argument("-t", "--threads", type=int, default=100,
                        help="number of worker threads (default: 100)")
    parser.add_argument("--timeout", type=float, default=1.0,
                        help="seconds to wait per port (default: 1.0)")
    parser.add_argument("-v", "--verbose", action="store_true",
                        help="also print closed or filtered ports")
    parser.add_argument("-y", "--yes", action="store_true",
                        help="skip the confirmation for large scans")
    return parser


def main():
    args = build_parser().parse_args()

    # Interactive mode when the target or ports were not given as arguments.
    if args.target is None or args.ports is None:
        print("=== IP & Port Range Scanner ===")
        print("Use only on systems you own or are authorized to test.\n")
    target_spec = args.target or input("Target IP or range (e.g. 192.168.1.1-192.168.1.20): ")
    port_spec = args.ports or input("Ports (e.g. 1-1024 or 22,80,443): ")

    try:
        ips = parse_targets(target_spec)
        ports = parse_ports(port_spec)
    except ValueError as exc:
        sys.exit(f"Error: {exc}")
    if args.threads < 1 or args.timeout <= 0:
        sys.exit("Error: threads must be at least 1 and timeout must be positive.")

    total = len(ips) * len(ports)
    if total > LARGE_SCAN_THRESHOLD and not args.yes:
        answer = input(f"This will run {total} probes. Continue? [y/N]: ")
        if answer.strip().lower() != "y":
            sys.exit("Cancelled.")

    print(f"Scanning {len(ips)} host(s) x {len(ports)} port(s) "
          f"= {total} probes with {args.threads} threads...\n")
    start = time.time()
    try:
        open_ports = run_scan(ips, ports, args.threads, args.timeout, args.verbose)
    except KeyboardInterrupt:
        sys.exit(130)
    print_summary(open_ports, len(ips), len(ports), time.time() - start)


if __name__ == "__main__":
    main()
