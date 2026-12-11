# Step-by-Step Guide: Building a Server Performance Monitor Using Bash

## Introduction

This guide explains how to build a basic Linux server performance monitoring script from scratch using Bash.

It is designed for beginners who want to learn Linux commands, understand Bash scripting, and explore how Linux provides information about system performance.

Instead of simply copying a completed script, you will build it step by step and understand what each command does and why it is used.

By the end of this tutorial, you will have a Bash script that displays five essential server performance metrics.

## What We Are Building

Our final script will monitor:

1. Total CPU usage.
2. Memory usage (used, available, and percentage).
3. Disk usage (used, available, and percentage).
4. Top five processes by CPU usage.
5. Top five processes by memory usage.

## Prerequisites

You should have:

- Basic familiarity with using a computer.
- Ubuntu Linux or another Linux distribution.
- Access to a Linux terminal.
- A text editor such as Nano.
- Basic knowledge of navigating folders is helpful, but commands will be explained.

You can use a virtual machine running Ubuntu if you do not have a separate Linux computer.

---

# Part 1: Preparing the Environment

## Step 1: Open the Linux terminal

The terminal allows us to interact with Linux using commands instead of a graphical interface.

We will use it to create files, execute commands, install packages, and eventually run our Bash script.

## Step 2: Update the package information

Run:

```bash
sudo apt update
```

**What does this command do?**

- `sudo` runs a command with administrator privileges.
- `apt` is Ubuntu's package management tool.
- `update` refreshes the available package information.

This does not upgrade all installed applications. It refreshes the package information available to your system.

## Step 3: Install Git

```bash
sudo apt install git -y
```

Git is a version control system. We will use it to track changes and publish our project to GitHub.

The `-y` option automatically confirms the installation prompt.

## Step 4: Install bc

```bash
sudo apt install bc -y
```

We use `bc` because Bash's normal arithmetic is mainly designed for integers. `bc` allows us to perform calculations involving decimal values, such as CPU usage percentages.

## Step 5: Create the project directory

```bash
mkdir "server monitor"
```

`mkdir` creates a new directory.

The quotation marks are important because the directory name contains a space.

Navigate into it:

```bash
cd "server monitor"
```

## Step 6: Create the Bash script

```bash
nano server-stats.sh
```

This opens the Nano text editor and creates the script file if it does not already exist.

A Bash script is a text file containing commands that the Bash shell can execute.

Start by adding:

```bash
#!/bin/bash
```

This is called a shebang. It tells the system to execute the script using Bash.

Save the file and exit Nano.

---

# Part 2: Understanding CPU Usage

## Step 7: Explore CPU information

Linux provides system information through a virtual filesystem called `/proc`.

One important file is:

```bash
cat /proc/stat
```

This displays CPU statistics and other system information.

The first line starts with `cpu` and contains CPU time values.

These values represent the time the CPU has spent in different states, such as:

- User processes.
- System processes.
- Idle time.
- I/O waiting.
- Other CPU states.

## Step 8: Understand how CPU usage is calculated

CPU usage is not simply a value that we can read directly from `/proc/stat`.

Instead, we take two readings and calculate the difference between them.

The general approach is:

1. Read the CPU statistics.
2. Wait for a short interval.
3. Read the CPU statistics again.
4. Calculate the difference between the two readings.
5. Determine how much of that time was spent doing work instead of being idle.

The basic formula is:

```text
CPU Usage = (Busy Time Difference / Total Time Difference) × 100
```

We calculate busy time by subtracting idle time from total CPU time.

An important detail: Linux's `guest` and `guest_nice` values are already included in the `user` and `nice` values. Do not add them again when calculating total CPU time.

## Step 9: Understand Bash variables

Variables allow us to store values for later use.

Example:

```bash
cpu_usage=25.50
```

Here, `cpu_usage` is the variable name and `25.50` is its value.

To access the value, use:

```bash
echo "$cpu_usage"
```

`echo` displays text or variable values in the terminal.

## Step 10: Perform decimal calculations

We use `bc` for percentage calculations.

Example:

```bash
echo "scale=2; (25 * 100) / 50" | bc
```

Explanation:

- `echo` sends the calculation as input.
- `|` is called a pipe. It passes the output of one command to another.
- `bc` performs the calculation.
- `scale=2` specifies two decimal places for division results.

The result is:

```text
50.00
```

In our project, we use the same concept with the CPU time differences.

---

# Part 3: Understanding Memory Usage

## Step 11: Explore memory information

Linux provides memory information through:

```bash
cat /proc/meminfo
```

This file contains details about the system's memory.

Some important fields include:

| Field        | Meaning                                         |
| ------------ | ----------------------------------------------- |
| MemTotal     | Total physical memory                           |
| MemFree      | Completely unused memory                        |
| MemAvailable | Estimated memory available for new applications |
| Buffers      | Memory used for certain block-device buffers    |
| Cached       | Memory used for filesystem caching              |

## Step 12: Understand which memory value to use

For this project, we use `MemAvailable` rather than only `MemFree`.

Why?

Linux uses otherwise-unused memory for caching to improve performance. That cached memory can often be reclaimed when applications need it.

Therefore, `MemAvailable` gives a more useful estimate of memory available to applications.

Our calculation is:

```text
Used Memory = Total Memory - Available Memory
```

And:

```text
Memory Usage (%) = (Used Memory / Total Memory) × 100
```

## Step 13: Extract memory values

We can use `grep` and `awk` to extract specific information.

Example:

```bash
grep "MemTotal" /proc/meminfo
```

This searches for the line containing `MemTotal`.

To extract only its numerical value:

```bash
grep "MemTotal" /proc/meminfo | awk '{print $2}'
```

Here:

- `grep` finds the required line.
- `|` passes that line to `awk`.
- `awk` processes the line.
- `$2` selects the second field, which contains the numerical value.

The memory values in `/proc/meminfo` are reported in kilobytes.

## Step 14: Convert kilobytes into megabytes

We can use Bash arithmetic:

```bash
memory_mb=$((memory_kb / 1024))
```

This converts kilobytes into megabytes.

Remember that Bash integer arithmetic removes the fractional part rather than preserving decimal values.

---

# Part 4: Understanding Disk Usage

## Step 15: Explore disk information

We use:

```bash
df -h /
```

`df` displays filesystem disk-space information.

Explanation:

- `df` displays filesystem usage.
- `-h` makes the output human-readable, using units such as KB, MB, and GB.
- `/` specifies the root filesystem.

The output contains information such as:

- Total disk space.
- Used disk space.
- Available disk space.
- Usage percentage.

## Step 16: Understand the output

Example:

```text
Filesystem      Size  Used Avail Use%
/dev/sda2        50G   20G   28G  42%
```

The values tell us how much disk space is available and how much is being used.

We use these values directly rather than manually calculating the disk usage percentage.

## Step 17: Extract disk information using awk

Example:

```bash
df -h / | awk 'NR==2 {print $2, $3, $4, $5}'
```

Explanation:

- `df -h /` displays disk information.
- `awk` processes the output.
- `NR==2` selects the second line.
- `$2` selects total disk space.
- `$3` selects used disk space.
- `$4` selects available disk space.
- `$5` selects the usage percentage.

We can use the `read` command to store these values in separate Bash variables.

---

# Part 5: Understanding Running Processes

## Step 18: Explore running processes

Linux allows us to inspect running processes using:

```bash
ps aux
```

A process is an instance of a running program.

The `ps aux` command displays information about processes running on the system.

Some useful columns include:

- USER – The owner of the process.
- PID – The process identification number.
- %CPU – CPU usage percentage.
- %MEM – Memory usage percentage.
- COMMAND – The command associated with the process.

## Step 19: Find the top five CPU-consuming processes

We use:

```bash
ps aux --sort=-%cpu | head -n 6
```

Explanation:

- `ps aux` displays the running processes.
- `--sort=-%cpu` sorts processes by CPU usage in descending order.
- The minus sign means highest values appear first.
- `head -n 6` displays the first six lines.

Why six lines instead of five?

The first line contains the column headings. The remaining five lines represent the five processes we want to display.

## Step 20: Find the top five memory-consuming processes

We use:

```bash
ps aux --sort=-%mem | head -n 6
```

This follows the same approach, but sorts processes by memory usage instead of CPU usage.

---

# Part 6: Combining Everything

## Step 21: Organise the script

Now that we understand each individual component, we can combine them into one Bash script.

A good structure is:

1. Start with the Bash shebang.
2. Calculate CPU usage.
3. Calculate memory usage.
4. Retrieve disk usage.
5. Display the top five CPU-consuming processes.
6. Display the top five memory-consuming processes.

Use clear section headings in the terminal output so that users can easily understand the results.

## Step 22: Give the script execution permission

From the project directory, run:

```bash
chmod +x server-stats.sh
```

`chmod` changes file permissions.

The `+x` adds execute permission, allowing us to run the script directly.

## Step 23: Execute the script

```bash
./server-stats.sh
```

The `./` tells Linux to execute the script from the current directory.

Check that all five monitoring sections display the expected information.

---

# Part 7: Publishing the Project on GitHub

## Step 24: Configure Git

Set your Git identity:

```bash
git config --global user.name "Your GitHub Name"
git config --global user.email "Your GitHub Email"
```

Git uses this information to identify the author of commits.

## Step 25: Initialise the repository

```bash
git init
```

This creates a local Git repository in the current project directory.

Set the default branch name:

```bash
git branch -M main
```

This names the current branch `main`.

## Step 26: Stage the script

```bash
git add server-stats.sh
```

Git uses staging to select which changes should be included in the next commit.

## Step 27: Create the first commit

```bash
git commit -m "Initial commit: Add server performance monitoring script"
```

A commit records a snapshot of the staged changes.

## Step 28: Connect the GitHub repository

Create a new repository on GitHub.

Then connect your local repository to it:

```bash
git remote add origin YOUR_REPOSITORY_URL
```

Replace `YOUR_REPOSITORY_URL` with your actual GitHub repository URL.

## Step 29: Push the project

```bash
git push -u origin main
```

This uploads your local commits to the GitHub repository.

GitHub HTTPS authentication may require a Personal Access Token instead of your normal account password.

Never publish your Personal Access Token or store it inside your project files.

---

# Part 8: Final Verification

Before considering the project complete, verify the following:

- [ ] The script runs without errors.
- [ ] CPU usage is calculated using two readings.
- [ ] Memory usage uses `MemAvailable`.
- [ ] Disk usage displays total, used, available, and percentage.
- [ ] The top five CPU processes are displayed.
- [ ] The top five memory processes are displayed.
- [ ] The output is readable and organised.
- [ ] The project is uploaded to GitHub.
- [ ] The README explains the project.
- [ ] This guide explains how to build it from scratch.

## Final Note

This project is intended to demonstrate practical Linux and Bash fundamentals.

The goal is not just to create a script that displays system statistics. It is to understand where Linux gets the information, how commands process that information, how Bash variables and calculations work, and how individual commands can be combined to automate a useful task.

If you are a beginner, take your time with each step. Run the commands, examine their outputs, experiment with them, and make sure you understand what they do before moving forward.
