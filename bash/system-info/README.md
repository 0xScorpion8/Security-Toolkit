# system_info.sh

A Bash script that collects and displays useful Linux system information, saves it as a report file, and offers a small interactive menu.

I wrote it as a hands-on exercise in Bash fundamentals: variables, command substitution, functions, conditionals, loops, `case` menus and output redirection. The same commands are the first ones used when getting oriented on a Linux machine during enumeration.

## Features

- Greets the user by name
- Collects system details using command substitution:
  - current user, working directory, date and shell
  - hostname and Linux distribution
  - number of files in the current directory and its permissions
  - disk usage (`df -h`) and memory usage (`free -h`)
- Prints the report through a reusable function
- Saves the full report to `Reports/system_report.txt`
- Checks whether a directory you name exists
- Interactive menu to re-run individual checks without restarting

## Requirements

- A Linux system (the script reads `/etc/os-release` and uses `free`)
- Bash

No extra packages are needed.

## Usage

```bash
# Make the script executable (once)
chmod +x system_info.sh

# Run it
./system_info.sh
```

The script will:

1. Ask for your name
2. Print the system report and save it to `Reports/system_report.txt`
3. Ask for a directory name and tell you whether it exists
4. Show a menu until you choose `5` to exit

## Example output

Values below are an example; yours will match your own system.

```
Enter your name: Sarah
Welcome, Sarah!

=================================
Linux System Information
=================================

Current User:
sarah

Current Directory:
/home/sarah/tools

Current Date:
Sun Dec 13 11:25:12 UTC 2026

Current Shell:
/bin/bash

Hostname:
kali

Linux Distribution:
Kali GNU/Linux Rolling

Number of Files in Current Directory:
1

Current Directory Permissions:
drwxr-xr-x 2 sarah sarah 4096 Dec 13 11:25 .

Disk Usage:
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        40G   12G   26G  32% /
...

Memory Usage:
               total        used        free      shared  buff/cache   available
Mem:           3.9Gi       1.1Gi       1.9Gi        42Mi       900Mi       2.6Gi
Swap:             0B          0B          0B

=================================
End
=================================

Report saved to: Reports/system_report.txt

Enter a directory name to check: Reports
Directory Exists.

=========== MENU ===========
1. Show Current User
2. Show Current Date
3. Show Directory Permissions
4. Show Disk Usage
5. Exit
============================
Choose an option [1-5]:
```

## Menu options

| Option | Action |
| --- | --- |
| 1 | Show the current user |
| 2 | Show the current date |
| 3 | Show the current directory permissions |
| 4 | Show disk usage |
| 5 | Exit |

Any other input prints an error message and shows the menu again.

## Output files

| File | Content |
| --- | --- |
| `Reports/system_report.txt` | The full system report, created in the directory you run the script from |

## How it works

- `$(command)` stores the output of commands such as `whoami`, `hostname`, `df -h` and `free -h` in variables.
- `print_report()` is a function, so the same report is printed on screen and redirected into the report file with `>`.
- `if [ -d "$DIR_NAME" ]` tests whether the directory exists.
- A `while true` loop with `case` builds the menu and exits with `break`.

## Possible improvements

- Quote and validate user input more strictly
- Add CPU, network interface and uptime information
- Accept command-line options instead of prompts
- Write the report with a timestamp in the file name

## Author

Sarah Alaaeldin (0xScorpion8)
