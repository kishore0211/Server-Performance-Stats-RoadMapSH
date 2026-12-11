# Server Performance Statistics Monitor

A beginner-friendly Linux Bash scripting project that monitors essential server performance metrics.

This project was developed while learning Linux fundamentals, Bash scripting, and basic server monitoring. It focuses on understanding how Linux provides system information and how to retrieve, process, and display that information using shell commands.

## Features

The script monitors five essential areas:

1. **CPU Usage** – Calculates the overall CPU usage percentage.
2. **Memory Usage** – Displays total, used, and available memory, including usage percentage.
3. **Disk Usage** – Displays total, used, and available disk space, including usage percentage.
4. **Top 5 CPU Processes** – Lists the five processes consuming the most CPU.
5. **Top 5 Memory Processes** – Lists the five processes consuming the most memory.

## Technologies and Tools

- **Operating System:** Ubuntu Linux
- **Scripting Language:** Bash
- **System Information:** `/proc/stat`, `/proc/meminfo`
- **Linux Commands:** `awk`, `grep`, `df`, `ps`, `head`
- **Calculator:** `bc`
- **Version Control:** Git and GitHub

## Requirements

- A Linux environment (Ubuntu recommended).
- Bash shell.
- `bc` package for calculations.

Install `bc` if it is not already available:

```bash
sudo apt update
sudo apt install bc -y
```

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/kishore0211/Server-Performance-Stats-RoadMapSH.git
```

### 2. Navigate to the project directory

```bash
cd Server-Performance-Stats-RoadMapSH
```

### 3. Give the script execution permission

```bash
chmod +x server-stats.sh
```

### 4. Run the script

```bash
./server-stats.sh
```

## Project Structure

```text
Server-Performance-Stats-RoadMapSH/
│
├── server-stats.sh
├── README.md
└── PROJECT_GUIDE.md
```

## Learning Guide

I have also included a separate step-by-step project guide:

**[PROJECT_GUIDE.md](PROJECT_GUIDE.md)**

It explains how to build the project from scratch, including the Linux commands, Bash concepts, calculations, and reasoning behind each implementation step.

The intention is not just to provide a working script, but to help beginners understand how and why it works.

## Learning Objectives

Through this project, you can practise:

- Navigating the Linux terminal.
- Understanding Linux system information files.
- Writing and executing Bash scripts.
- Extracting and processing system information.
- Performing calculations using Bash and `bc`.
- Monitoring processes using Linux commands.
- Using Git and GitHub to manage and publish a project.

## Author

**Kishore Sivamaniraj**

GitHub: [@kishore0211](https://github.com/kishore0211)
