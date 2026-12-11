# Building a Server Performance Monitor with Bash

## A beginner's step-by-step project guide

This guide follows the order in which this project was built and
learned. It includes the questions, mistakes, troubleshooting, and
corrections that came up along the way.

The aim is not only to get a working script. The aim is to understand
where Linux gets the information, how Bash handles it, and why each
command or calculation is used.

> **Learning note:** The commands and explanations below follow the
> project lessons. Where a mistake was made, it is identified as a
> learning point and followed by the corrected approach. Always use the
> corrected approach in the final script.

------------------------------------------------------------------------

## What the project does

The script reports five things:

1.  Total CPU usage.
2.  Memory usage: total, used, available, and percentage.
3.  Disk usage: total, used, available, and percentage.
4.  The five processes using the most CPU.
5.  The five processes using the most memory.

The project was developed in Ubuntu running in a VirtualBox virtual
machine.

## 1. Preparing the Ubuntu environment

### 1.1 Open the terminal

The terminal lets us give commands directly to Linux. We use it to
inspect system information, create and edit the script, run it, and work
with Git.

### 1.2 Update package information

``` bash
sudo apt update
```

-   `sudo` runs the command with administrator privileges.
-   `apt` is Ubuntu's package-management tool.
-   `update` refreshes the package lists.

**Question that came up:** After running `sudo apt update`, should you
run `sudo apt upgrade` too?

**Clarification:** `apt update` refreshes the package lists.
`apt upgrade` installs available upgrades for installed packages.
Upgrading the whole system was not required just to install Git for this
project.

### 1.3 Install Git

``` bash
sudo apt install git -y
```

Git is the version-control tool used later to record the project history
and push the files to GitHub. The `-y` option automatically answers yes
to the installation prompt.

### 1.4 Create and enter the project folder

The project folder was named `server monitor`:

``` bash
mkdir "server monitor"
cd "server monitor"
```

-   `mkdir` creates a directory.
-   `cd` changes the current directory.
-   Quotes are needed because the folder name contains a space.

### 1.5 Create the script

``` bash
nano server-stats.sh
```

This opens the Nano text editor. Add the Bash interpreter line at the
top:

``` bash
#!/bin/bash
```

This first line is called a *shebang*. It tells the system to use Bash
to interpret the script when it is executed directly.

Save the file and exit Nano.

------------------------------------------------------------------------

## 2. CPU usage

### 2.1 Find where Linux stores CPU statistics

Run:

``` bash
cat /proc/stat
```

`cat` prints the contents of a file. `/proc/stat` is a virtual file
provided by the Linux kernel; it contains system statistics, including a
line beginning with `cpu`.

The CPU line contains cumulative time values for different CPU states.
These are counters, not a ready-made CPU percentage.

### 2.2 Why we take two readings

A single reading tells us the accumulated CPU time since the system
started. To estimate usage over a short interval, we need two readings
and compare the differences.

The process is:

1.  Read the CPU counters.
2.  Wait briefly.
3.  Read the counters again.
4.  Calculate the change in total time and idle time.
5.  Calculate the proportion of the interval that was busy.

The general formula is:

``` text
CPU usage (%) = (Busy time difference / Total time difference) × 100
```

And:

``` text
Busy time difference = Total time difference - Idle time difference
```

### 2.3 Understand the CPU fields

The first values on the aggregate `cpu` line in `/proc/stat` include:

  -----------------------------------------------------------------------
  Field                               Meaning
  ----------------------------------- -----------------------------------
  user                                Time spent running normal user
                                      processes

  nice                                Time spent running niced user
                                      processes

  system                              Time spent in kernel/system code

  idle                                Time spent idle

  iowait                              Time waiting for I/O

  irq                                 Time servicing hardware interrupts

  softirq                             Time servicing software interrupts

  steal                               Time taken by other operating
                                      systems when running in a
                                      virtualised environment

  guest                               Time spent running virtual CPUs for
                                      guest operating systems

  guest_nice                          Guest time spent running niced
                                      processes
  -----------------------------------------------------------------------

For the total CPU time calculation, use the CPU counters without adding
`guest` and `guest_nice` a second time. Linux already includes guest
time in the `user` and `nice` counters.

### 2.4 The field-reading mistake

During the lesson, a value intended for the `steal` variable appeared to
contain more than one field. This happened because the values read from
`/proc/stat` were not mapped to variables with the correct number of
fields.

**What this teaches:** `read` assigns input fields to variables from
left to right. The number and order of variables must match the fields
you intend to capture. If fewer variables are supplied than input
fields, the final variable can receive the remaining text.

When troubleshooting this kind of issue:

-   Inspect the actual `cpu` line with `cat /proc/stat`.
-   Check the order of the fields.
-   Check the order of the variables in the `read` command.
-   Make sure the fields used in both CPU samples are consistent.

Do not assume a variable contains one number just because of its name.
Check its actual value.

### 2.5 Calculate the differences

The script takes an initial sample, waits, and takes another sample. The
difference between the two samples is what matters.

For each counter:

``` text
difference = second reading - first reading
```

The total difference represents all CPU time counted during the
interval. The idle difference represents the idle portion of that
interval.

### 2.6 Calculate the percentage with `bc`

Bash arithmetic is suitable for integer calculations, but CPU
percentages can contain decimal places. The project uses `bc` for
decimal division.

Example:

``` bash
echo "scale=2; (25 * 100) / 50" | bc
```

Explanation:

-   `echo` sends the calculation as text.
-   `|` is a pipe: it sends the output of `echo` to the next command.
-   `bc` evaluates the calculation.
-   `scale=2` sets the number of decimal places used for division.

### 2.7 The CPU percentage precision question

During testing, the first calculation produced a value that appeared as
`1.00` when the expected result was approximately `1.11`.

The issue was the order of operations with `bc`. With limited scale,
dividing first can discard fractional information before the
multiplication happens.

The corrected order is to multiply before dividing:

``` bash
echo "scale=2; ($busy_time * 100) / $total_diff" | bc
```

This preserves more useful precision for the percentage calculation.

**Learning point:** When using `bc`, the order of multiplication and
division can affect the displayed result when the scale is limited.
Multiplying by 100 before dividing is appropriate for this percentage
calculation.

------------------------------------------------------------------------

## 3. Memory usage

### 3.1 Inspect memory information

Run:

``` bash
cat /proc/meminfo
```

Like `/proc/stat`, `/proc/meminfo` is a Linux-provided information file.
It contains memory statistics, usually reported in kilobytes.

Some important fields are:

  -----------------------------------------------------------------------
  Field                               Meaning
  ----------------------------------- -----------------------------------
  `MemTotal`                          Total physical memory

  `MemFree`                           Memory that is completely unused

  `MemAvailable`                      Estimate of memory available for
                                      starting new applications without
                                      swapping

  `Buffers`                           Memory used for certain
                                      block-device buffers

  `Cached`                            Memory used for filesystem caching
  -----------------------------------------------------------------------

### 3.2 Why the project uses `MemAvailable`

A question during this lesson was why we should not simply use
`MemFree`.

Linux uses otherwise-unused memory for caches and buffers to improve
performance. Some of that memory can be reclaimed when applications need
it. Therefore, `MemFree` alone can make available memory look lower than
it practically is.

For this project, use `MemAvailable` as the estimate of memory available
to applications.

The calculations are:

``` text
Used memory = MemTotal - MemAvailable
```

``` text
Memory usage (%) = (Used memory / MemTotal) × 100
```

This is an estimate of memory in use based on the kernel's
available-memory estimate. It is not the same as simply subtracting
`MemFree`.

### 3.3 Extract a value with `grep` and `awk`

First, find the `MemTotal` line:

``` bash
grep "MemTotal" /proc/meminfo
```

Then extract the numerical value:

``` bash
grep "MemTotal" /proc/meminfo | awk '{print $2}'
```

What each part does:

-   `grep "MemTotal"` finds the line containing `MemTotal`.
-   The pipe `|` passes that line to `awk`.
-   `awk` splits the line into fields.
-   `$2` selects the second field, which contains the number.

Use the same extraction idea for `MemAvailable`.

### 3.4 Convert KB to MB

The values in `/proc/meminfo` are in kilobytes. The project converts
them to megabytes using Bash arithmetic:

``` bash
memory_mb=$((memory_kb / 1024))
```

`$(( ... ))` is Bash arithmetic expansion. It evaluates the expression
and stores the result in the variable.

**Important:** Bash integer arithmetic drops the fractional part. For
example, a division result of `10.8` becomes `10`. This is acceptable
for displaying whole megabytes, but it does not preserve decimal
precision.

### 3.5 Calculate memory percentage

The project uses `bc` for the percentage, following the same
multiply-before-divide approach used for CPU:

``` bash
echo "scale=2; ($used_mem * 100) / $total_mem" | bc
```

### 3.6 The memory percentage display mistake

During the lesson, the displayed percentage did not show the intended
decimal result. We reviewed the calculation and corrected the
expression.

When a percentage looks wrong, check:

1.  Are the variables holding the expected values?
2.  Are the values in the same unit?
3.  Is the multiplication performed before division?
4.  Is the `bc` expression using the correct variable names?

Do not change the formula until you have checked the actual values being
used.

------------------------------------------------------------------------

## 4. Disk usage

### 4.1 Inspect disk usage

Run:

``` bash
df -h /
```

-   `df` reports filesystem disk-space usage.
-   `-h` displays values in human-readable units such as MB and GB.
-   `/` selects the root filesystem.

The output includes the filesystem, total size, used space, available
space, and percentage used.

### 4.2 Understand the output columns

A typical output has a header followed by a row for the selected
filesystem:

``` text
Filesystem      Size  Used Avail Use%
/dev/sda2        50G   20G   28G  42%
```

The actual device name and numbers will differ on each machine.

For this project, we need the total, used, available, and usage
percentage.

### 4.3 Extract the values with `awk`

The command developed during the lesson was:

``` bash
df -h / | awk 'NR==2 {print $2, $3, $4, $5}'
```

Explanation:

-   `df -h /` produces the disk information.
-   The pipe sends the output to `awk`.
-   `NR==2` selects the second line: the first line is the heading and
    the second is the filesystem row.
-   `$2` is the total size.
-   `$3` is the used size.
-   `$4` is the available size.
-   `$5` is the usage percentage.

### 4.4 Improve the extraction: one `df` command instead of several

Initially, we used separate `df` commands to obtain individual values.
We then improved the approach so that one `df` command provides all four
values:

``` bash
read disk_total disk_used disk_available disk_usage <<< $(df -h / | awk 'NR==2 {print $2, $3, $4, $5}')
```

This combines three ideas:

-   `df -h /` retrieves the disk information.
-   `awk` selects the four required fields.
-   `read` assigns the four values to the four variables in order.

The `<<<` operator is a Bash *here-string*. It supplies the command's
resulting text as input to `read`.

**Why this is better:** We avoid running the same disk query multiple
times just to retrieve different columns. One query provides all four
values.

**Important:** This uses the second output line, so it assumes the
selected filesystem's information is on that line. That is the layout
observed in the project environment.

------------------------------------------------------------------------

## 5. Finding the top five processes

### 5.1 Inspect running processes

Run:

``` bash
ps aux
```

A process is a running instance of a program. `ps aux` displays process
information.

Useful columns include:

-   `USER`: account that owns the process.
-   `PID`: process ID.
-   `%CPU`: CPU usage.
-   `%MEM`: memory usage.
-   `COMMAND`: command associated with the process.

### 5.2 Find the five processes using the most CPU

``` bash
ps aux --sort=-%cpu | head -n 6
```

Explanation:

-   `ps aux` lists processes.
-   `--sort=-%cpu` sorts by CPU usage.
-   The minus sign means descending order, so the largest values appear
    first.
-   `head -n 6` displays six lines.

**Question from the lesson: Why six lines when we only want five
processes?**

Because the first line is the column heading. The next five lines are
the five process entries. Therefore, six displayed lines give us the
heading plus five processes.

**Another question: What happens if we remove the minus sign?**

Without the minus sign, the sort order is reversed: the smallest CPU
percentages appear first rather than the largest.

### 5.3 Find the five processes using the most memory

``` bash
ps aux --sort=-%mem | head -n 6
```

This is the same approach, but it sorts by `%MEM` instead of `%CPU`.

The two commands give separate lists because a process using the most
CPU is not necessarily the process using the most memory.

------------------------------------------------------------------------

## 6. Organising the script output

Once the five sections were working, we added headings so the output
would be easier to read.

For example, `echo` can display a section title:

``` bash
echo "===== CPU Usage ====="
```

The same idea can be used before the memory, disk, CPU-process, and
memory-process sections.

During this stage, we also reviewed the output labels. Spelling matters
in a monitoring script because users rely on the labels to understand
the numbers. Check labels such as `First`, `Idle`, `Usage`, and
`Available` before publishing.

------------------------------------------------------------------------

## 7. Making the script executable and running it

From the project directory, give the script execute permission:

``` bash
chmod +x server-stats.sh
```

-   `chmod` changes file permissions.
-   `+x` adds execute permission.

Run the script from the current directory:

``` bash
./server-stats.sh
```

The `./` means to run the file named `server-stats.sh` from the current
directory.

If the script does not run, check that:

-   You are in the project directory.
-   The filename is spelled correctly.
-   The file has execute permission.
-   The first line is `#!/bin/bash`.

------------------------------------------------------------------------

## 8. Git and GitHub: publishing the project

After the script was working, we used Git to track it and GitHub to
publish it.

### 8.1 Install Git

``` bash
sudo apt install git -y
```

### 8.2 Set your Git identity

``` bash
git config --global user.name "Your Name"
git config --global user.email "your-email@example.com"
```

These settings identify the author of commits. Use your own name and the
email address associated with your GitHub account.

### 8.3 Move into the project directory

The directory name contains a space, so keep it inside quotation marks:

``` bash
cd "/home/kish/server monitor"
```

### 8.4 Initialise Git

``` bash
git init
```

This creates a local Git repository in the project directory.

### 8.5 Rename the branch to `main`

``` bash
git branch -M main
```

This renames the current branch to `main`.

We also set `main` as the default branch name for future repositories
created with `git init`:

``` bash
git config --global init.defaultBranch main
```

**Question from the lesson: Why did `git branch` show nothing?**

Before the first commit, Git had an *unborn branch*: the branch name
existed as the intended initial branch, but there was no commit yet. We
checked the current branch name with:

``` bash
git branch --show-current
```

After the first commit, the branch had a commit and appeared in the
normal branch listing.

### 8.6 Stage the script

``` bash
git add server-stats.sh
```

Staging selects the changes that will be included in the next commit.

### 8.7 Commit the script

``` bash
git commit -m "Initial commit: Add server performance monitoring script"
```

A commit records a snapshot of the staged changes.

### 8.8 Create the GitHub repository and add the remote

After creating the repository on GitHub, connect the local repository to
it:

``` bash
git remote add origin https://github.com/USERNAME/REPOSITORY.git
```

Replace the example URL with your own repository URL.

Check the remote:

``` bash
git remote -v
```

This displays the remote name and its fetch and push URLs.

### 8.9 Resolve the README history difference

The GitHub repository already had a README, while the local repository
had its own initial commit. The two repositories therefore had separate
histories.

The pull first required Git to be told which strategy to use. We
configured a merge strategy:

``` bash
git config pull.rebase false
```

Then we allowed Git to merge the two separate histories:

``` bash
git pull origin main --allow-unrelated-histories
```

This brought the GitHub README into the local repository and merged the
histories.

If Git opens a text editor for the merge commit message, save and exit
the editor to complete the merge. Do not simply close the terminal while
the editor is open.

### 8.10 Authenticate with GitHub

When pushing over HTTPS, GitHub may ask for a username and password.

The important distinction is that GitHub no longer accepts an ordinary
account password for Git HTTPS authentication. A Personal Access Token
(PAT) can be used in the password field.

In the project process, a fine-grained token was created with access
limited to the selected repository and **Contents: Read and write**
permission. The username field takes the GitHub username; the password
field takes the token.

The terminal may not display characters while you type or paste the
token. That is normal.

**Security:** A PAT is a credential. Do not put it in the script,
README, guide, screenshots, or a public repository. Do not share it with
anyone.

### 8.11 Push the project

``` bash
git push -u origin main
```

This pushes the local `main` branch to the GitHub remote and sets the
upstream tracking relationship.

After a successful push, the project files should appear in the GitHub
repository.

------------------------------------------------------------------------

## 9. Updating the project after making changes

When you edit a tracked file, Git can show which files have changed:

``` bash
git status
```

To stage and commit an update:

``` bash
git add server-stats.sh
git commit -m "Describe the change"
git push
```

Use a commit message that describes what you changed. For example:

``` bash
git commit -m "Correct CPU usage calculation"
```

Only stage files you intend to include in the commit.

------------------------------------------------------------------------

## 10. Final project checklist

The project is intended to meet these five requirements:

-   [ ] Display total CPU usage as a percentage.
-   [ ] Display total, used, and available memory, plus the usage
    percentage.
-   [ ] Display total, used, and available disk space, plus the usage
    percentage.
-   [ ] Display the five processes with the highest CPU usage.
-   [ ] Display the five processes with the highest memory usage.

Also check:

-   [ ] The script runs in the Ubuntu environment.
-   [ ] The output headings and labels are correctly spelled.
-   [ ] The CPU calculation does not count guest time twice.
-   [ ] The CPU calculation handles a zero time difference safely.
-   [ ] The README explains the project.
-   [ ] The project guide explains how to build it.
-   [ ] The latest changes have been committed and pushed to GitHub.

## What this project helped practise

By building this project, a beginner can practise:

-   Reading Linux system information from `/proc/stat` and
    `/proc/meminfo`.
-   Understanding CPU time counters and calculating usage from two
    samples.
-   Using Bash variables and arithmetic.
-   Using `bc` for decimal calculations.
-   Extracting fields with `grep` and `awk`.
-   Understanding pipes and Bash input redirection.
-   Reading disk usage with `df`.
-   Listing and sorting processes with `ps`.
-   Displaying selected output with `head`.
-   Making a script executable.
-   Tracking changes and publishing a project with Git and GitHub.

The most important part of the exercise is to understand each step
rather than simply copy the commands. Run the commands, inspect their
output, ask why a result looks unexpected, and test the correction.
Troubleshooting is part of learning Linux and scripting.
