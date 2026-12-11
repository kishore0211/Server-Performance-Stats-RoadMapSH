# Linux Server Performance Monitoring — Project Learning Guide

> **Purpose:** This guide records the learning process for the Linux Server Performance Monitoring project. It is written as a lesson-by-lesson tutorial, with the reasoning behind the work, practical checks, and the problems encountered.
>
> **Scope note:** The project conversations available for this guide preserve the Linux environment troubleshooting and the CPU-usage calculation discussion, but do not expose every earlier message or the complete original project brief. I have documented the recoverable work accurately and explained the technical background needed to understand it. I have not invented exact commands, requirements, or verbatim AI questions that are not present in the retained conversation.
>
> **Excluded:** Git, GitHub, repository setup, authentication, personal access tokens, and pushing code are intentionally not covered.

---

## Contents

1. [Project overview](#1-project-overview)
2. [Lesson 1 — Understand the purpose of server monitoring](#2-lesson-1--understand-the-purpose-of-server-monitoring)
3. [Lesson 2 — Prepare and verify the Linux environment](#3-lesson-2--prepare-and-verify-the-linux-environment)
4. [Lesson 3 — Understand Linux performance information](#4-lesson-3--understand-linux-performance-information)
5. [Lesson 4 — Understand CPU usage before calculating it](#5-lesson-4--understand-cpu-usage-before-calculating-it)
6. [Lesson 5 — Calculate CPU usage from `/proc/stat`](#6-lesson-5--calculate-cpu-usage-from-procstat)
7. [Lesson 6 — Diagnose the incorrect first calculation](#7-lesson-6--diagnose-the-incorrect-first-calculation)
8. [Lesson 7 — Verify the corrected calculation](#8-lesson-7--verify-the-corrected-calculation)
9. [Troubleshooting log](#9-troubleshooting-log)
10. [Questions and learning checkpoints](#10-questions-and-learning-checkpoints)
11. [Testing checklist](#11-testing-checklist)
12. [What has been established and what remains to verify](#12-what-has-been-established-and-what-remains-to-verify)
13. [Linux and Bash reference](#13-linux-and-bash-reference)

---

# 1. Project overview

## 1.1 What is the project?

The project is a Linux server performance monitoring script. Its purpose is to collect useful information about a Linux machine and present it in a readable form.

A server administrator needs to understand whether a machine is operating normally or becoming overloaded. Performance monitoring helps answer questions such as:

- Is the CPU busy?
- How much memory is being used?
- Is the storage space running low?
- Is the system under heavy load?
- Which processes are consuming system resources?

The exact original project checklist is not available in the retained conversation excerpts. Therefore, the questions above describe the general purpose of this type of project; they should not be treated as confirmation that every metric was already implemented.

## 1.2 Why build it with Bash?

Bash is useful for Linux administration because it can:

- Run Linux commands.
- Read information exposed by the operating system.
- Store command output in variables.
- Perform calculations.
- Format results.
- Combine multiple monitoring steps into one repeatable script.

The important learning objective is not merely to make a script print numbers. It is to understand where the numbers come from and whether the calculations are correct.

## 1.3 Main learning goals

By working through this project, the learner should understand:

1. How Linux exposes system information.
2. How a Bash script executes commands and stores their output.
3. How CPU time counters work.
4. Why CPU usage must be calculated from a change over time.
5. How to distinguish a plausible-looking result from a mathematically correct result.
6. How to test and troubleshoot a Linux script.

---

# 2. Lesson 1 — Understand the purpose of server monitoring

## 2.1 What does performance monitoring mean?

Performance monitoring means observing the use of a computer's resources over time.

The four common areas are:

| Resource | What it tells us | Example concern |
|---|---|---|
| CPU | How much processing capacity is busy | A process may be consuming too much CPU |
| Memory | How RAM is being used | The system may be under memory pressure |
| Disk space | How much filesystem capacity is used | A filesystem may be close to full |
| Processes | Which programs are running and using resources | One process may be responsible for high usage |

A monitoring script gathers these values so that a user does not have to run many separate commands manually.

## 2.2 Monitoring is different from guessing

A value should not be trusted simply because it looks reasonable.

For example, a CPU usage result of `25%` is only useful if the script has calculated it using the correct CPU counters and time interval. The project later exposed exactly this issue: the first CPU calculation method needed to be examined rather than accepted at face value.

## 2.3 Lesson checkpoint

Before writing a monitoring script, be able to explain:

- What resource is being measured?
- Where does Linux expose the information?
- Is the value instantaneous, cumulative, or calculated over an interval?
- What unit is being reported?
- How can the result be checked independently?

---

# 3. Lesson 2 — Prepare and verify the Linux environment

## 3.1 Why environment preparation matters

A script can be correct while the virtual machine or desktop environment has a separate problem. It is important to distinguish:

- A Linux operating-system problem.
- A virtual-machine integration problem.
- A Bash script problem.
- A calculation or logic problem.

Mixing these categories makes troubleshooting harder.

The project conversations show that the Linux environment was being used in a VirtualBox-based setup. A VirtualBox guest integration component, `VBoxClient`, appeared in the terminal output during troubleshooting.

## 3.2 The `VBoxClient` message

The retained terminal output began with information similar to:

```text
VBoxClient 7.0.16_Ubuntu ...
OS Product: Linux
Log opened ...
```

`VBoxClient` is a VirtualBox Guest Additions client component. It supports integration between a guest Linux desktop and the VirtualBox host, depending on the enabled features and installation.

Examples of guest integration features include:

- Clipboard integration.
- Automatic display resizing.
- Drag-and-drop integration, where supported and enabled.
- Other desktop integration functions.

A `VBoxClient` log is not, by itself, evidence that the performance-monitoring Bash script is broken. It belongs to the virtual-machine integration layer.

## 3.3 What happened during the project?

The VirtualBox-related issue was investigated in the earlier session. The user later reported:

> "now works fine"

That confirms the immediate environment issue was resolved from the user's perspective. The exact repair commands are not preserved in the conversation excerpt, so this guide does not invent them.

## 3.4 Environment troubleshooting method

When a virtual-machine issue occurs:

1. Read the complete error or log output.
2. Identify the component named in the message.
3. Decide whether the issue belongs to VirtualBox, Linux, or the project script.
4. Make one change at a time.
5. Repeat the action that previously failed.
6. Confirm that the original problem no longer occurs.

**Important:** Do not change the monitoring script to fix a VirtualBox desktop integration problem unless evidence connects the two.

## 3.5 Lesson checkpoint

You should now be able to explain:

- Why a VirtualBox guest component can produce terminal logs.
- Why a virtual-machine integration issue is not automatically a Bash error.
- Why the environment should be checked before debugging application logic.

---

# 4. Lesson 3 — Understand Linux performance information

## 4.1 Linux exposes system information

Linux makes many operating-system statistics available through virtual filesystems such as `/proc`.

The `/proc` filesystem is not an ordinary directory containing normal files stored permanently on disk. It exposes information about the running kernel and processes.

For example:

```bash
cat /proc/stat
```

This displays CPU time counters and other system statistics.

Another useful command is:

```bash
top
```

`top` provides a live view of processes and resource usage.

For memory information:

```bash
cat /proc/meminfo
```

For filesystem space:

```bash
df -h
```

For system uptime:

```bash
uptime
```

These commands are useful for learning because they allow the script's output to be compared with information provided directly by Linux.

## 4.2 Why learn the source before writing the calculation?

A monitoring script should not treat system information as unexplained text.

For every metric, understand:

1. Which command or kernel interface provides it.
2. What each field means.
3. Whether the values are counters or percentages.
4. Whether a calculation is required.
5. How the result can be checked.

CPU usage is a good example. Linux provides cumulative CPU time counters; the script must calculate the change in those counters to estimate usage during an interval.

---

# 5. Lesson 4 — Understand CPU usage before calculating it

This is one of the most important technical lessons in the project.

## 5.1 What does CPU usage represent?

CPU usage describes the proportion of CPU time spent doing work rather than being idle during a measured interval.

A CPU does not simply provide a ready-made percentage in `/proc/stat`. Instead, Linux exposes cumulative time counters.

The first line of `/proc/stat` starts with `cpu` and contains counters for different CPU states.

A simplified example is:

```text
cpu  100 2 50 800 10 0 5 0 0 0
```

These values are illustrative only, not values from the user's machine.

The commonly encountered fields are:

| Field | Meaning |
|---|---|
| user | Time spent running normal user-space processes |
| nice | Time spent running niced user-space processes |
| system | Time spent running kernel code |
| idle | Time spent idle |
| iowait | Time waiting for I/O to complete |
| irq | Time servicing hardware interrupts |
| softirq | Time servicing software interrupts |
| steal | Time taken by another operating system when running in a virtualized environment |
| guest | Time running a virtual CPU for a guest operating system |
| guest_nice | Time running a niced guest virtual CPU |

The values are cumulative counters, traditionally measured in units of `USER_HZ` (often called clock ticks). They are not percentages.

## 5.2 Why one reading is not enough

Imagine reading `/proc/stat` once.

That reading tells us the accumulated CPU time since boot. It does not directly tell us how busy the CPU was during the last second.

To calculate usage over an interval, take two readings:

- First reading: baseline counters.
- Wait for a short interval.
- Second reading: updated counters.

Then calculate the difference between the readings.

For example:

```text
First total CPU time:  1000
Second total CPU time: 1100

Total time difference: 100
```

The total CPU time increased by 100 units during the interval.

If the idle counter increased by 25 units, then the non-idle portion increased by:

```text
100 - 25 = 75
```

The CPU usage is:

```text
(75 / 100) * 100 = 75%
```

These are made-up numbers to explain the method.

## 5.3 The core formula

Let:

- `total_diff` = total CPU time in the second reading minus total CPU time in the first reading.
- `idle_diff` = idle CPU time in the second reading minus idle CPU time in the first reading.

Then:

\[
\text{CPU Usage} =
\frac{\text{total\_diff} - \text{idle\_diff}}
{\text{total\_diff}} \times 100
\]

The result is a percentage.

This method measures the non-idle portion of CPU time over the sampling interval.

## 5.4 What about I/O wait?

Linux reports `iowait` separately from `idle`.

For the common overall CPU busy percentage, the idle portion is generally calculated as:

```text
idle_all = idle + iowait
```

Then:

```text
busy_diff = total_diff - idle_all_diff
```

This treats I/O wait as non-busy CPU time for the purpose of the overall busy percentage. Different monitoring tools may display or classify I/O wait separately, so comparisons must use the same definition.

The exact implementation should be consistent about whether it includes `iowait` in the idle total.

## 5.5 Important detail: do not count guest time twice

On Linux, the `guest` and `guest_nice` counters are included within the `user` and `nice` counters respectively. If summing all fields from `/proc/stat`, adding guest counters again can double-count CPU time.

For a basic implementation, use a clearly defined total that avoids double-counting. A common total is the sum of the first eight fields:

```text
user + nice + system + idle + iowait + irq + softirq + steal
```

The exact fields used for `total` and `idle_all` must match the chosen CPU-usage definition.

---

# 6. Lesson 5 — Calculate CPU usage from `/proc/stat`

## 6.1 The calculation process

A reliable CPU percentage calculation follows this sequence:

1. Read the CPU counters.
2. Save the first reading.
3. Wait for a known sampling interval.
4. Read the counters again.
5. Calculate the difference in total time.
6. Calculate the difference in idle time.
7. Calculate the busy percentage.
8. Format the result for display.

The two readings are essential. The counters are cumulative, so the difference represents what happened during the sampling period.

## 6.2 Understand the variables

The project discussion included variables such as:

```bash
busy_time
total_diff
```

Their roles are:

- `total_diff`: the change in total CPU time between the two samples.
- `busy_time`: the change in non-idle CPU time between the two samples.

If the implementation defines busy time as total change minus idle change, then:

```bash
busy_time=$((total_diff - idle_diff))
```

The exact variable names can differ, but their meanings must remain consistent.

## 6.3 Why use a guard for zero?

A calculation such as:

```bash
busy_time / total_diff
```

is invalid if `total_diff` is zero.

A safe calculation checks the denominator first:

```bash
cpu_usage=$(awk -v busy="$busy_time" -v total="$total_diff" \
'BEGIN {
    if (total > 0)
        printf "%.2f", (busy / total) * 100
    else
        print "N/A"
}')
```

This is the calculation pattern discussed during the project.

### Explanation of the code

**`awk`**

`awk` is used here to perform floating-point arithmetic and format the result.

**`-v busy="$busy_time"`**

Passes the Bash variable `busy_time` into `awk` as the variable `busy`.

**`-v total="$total_diff"`**

Passes the total time difference into `awk` as the variable `total`.

**`BEGIN`**

Runs the calculation before processing any input records.

**`if (total > 0)`**

Checks that the denominator is positive.

**`printf "%.2f"`**

Prints the percentage with two digits after the decimal point.

**`else print "N/A"`**

Avoids division by zero and reports that a valid percentage could not be calculated.

## 6.4 Why use `awk` instead of Bash arithmetic?

Bash arithmetic is integer-based by default. A CPU percentage often contains decimal places.

For example:

```text
75 / 100 = 0
```

With integer arithmetic, the fractional part is discarded. This is not suitable when a monitoring display needs decimal precision.

`awk` supports floating-point arithmetic, making it suitable for this calculation.

## 6.5 Validate the calculation inputs

Before trusting the final percentage, check the intermediate values:

- Is `total_diff` positive?
- Is `idle_diff` non-negative?
- Is `busy_time` equal to `total_diff - idle_diff`?
- Are both readings from the same CPU counter definition?
- Were the readings separated by the intended sampling interval?

If the inputs are wrong, formatting the final result to two decimal places will not make it correct.

---

# 7. Lesson 6 — Diagnose the incorrect first calculation

## 7.1 The issue encountered

During the project, the CPU percentage displayed by the first calculation method was questioned.

The user noticed that the percentage did not appear correct and asked why the first calculation method was not correct.

This was an important debugging step: the result was not accepted simply because the script produced a percentage.

## 7.2 Why a CPU calculation can be wrong

A CPU percentage can be incorrect for several reasons:

1. **Using a single cumulative reading.**  
   A cumulative counter is not itself a percentage.

2. **Not taking the difference between two readings.**  
   CPU usage must be measured over an interval.

3. **Using the wrong total.**  
   The total must include the intended CPU-state counters consistently.

4. **Handling idle and I/O wait inconsistently.**  
   The definition of idle time must match the definition used in the total.

5. **Incorrect subtraction.**  
   A reversed subtraction can produce an invalid or misleading result.

6. **Integer division.**  
   Bash integer arithmetic can discard decimal values.

7. **A zero or invalid denominator.**  
   The script must guard against this case.

8. **Comparing different measurement definitions.**  
   Tools may classify I/O wait or guest CPU time differently.

## 7.3 The correction in principle

The correct approach discussed in the project was to calculate CPU usage from the difference between two readings.

The important relationship is:

```text
busy time = total time difference - idle time difference
```

Then:

```text
CPU usage = busy time / total time difference * 100
```

This produces a percentage for the sampling interval, assuming the counters were parsed and summed consistently.

## 7.4 Why the corrected approach is more reliable

It uses the change in CPU counters rather than treating the cumulative counters as a current percentage.

It also makes the logic testable: the total change, idle change, and busy change can each be inspected independently.

## 7.5 Lesson checkpoint

You should be able to answer:

- Why is a single `/proc/stat` reading insufficient?
- Why do we subtract the first reading from the second?
- What does `total_diff` represent?
- What does `idle_diff` represent?
- Why is `busy_time` calculated by subtracting idle time from total time?
- Why is floating-point arithmetic needed for a percentage?

---

# 8. Lesson 7 — Verify the corrected calculation

## 8.1 Do not verify only by looking at one number

A CPU percentage can vary from moment to moment. A single result is not enough to prove that the formula is correct.

Verification should check both the formula and the behaviour of the result.

## 8.2 Check the arithmetic independently

Use simple test values.

### Example A

```text
total_diff = 100
idle_diff  = 25
busy_time  = 75
```

Calculation:

\[
\frac{75}{100} \times 100 = 75\%
\]

### Example B

```text
total_diff = 200
idle_diff  = 150
busy_time  = 50
```

Calculation:

\[
\frac{50}{200} \times 100 = 25\%
\]

### Example C — no valid interval

```text
total_diff = 0
```

The script should not divide by zero. It should return a safe fallback such as `N/A`.

## 8.3 Compare with Linux tools

Use `top` or another trusted Linux monitoring utility as a practical comparison.

Remember:

- The readings may not match exactly because the sampling intervals differ.
- The tools may use slightly different definitions or display conventions.
- A short CPU spike can change the result quickly.
- The script and comparison tool should be observed over similar intervals.

The purpose of comparison is to identify major discrepancies, not to demand identical values at every instant.

## 8.4 What was established in the conversation?

The user asked whether the corrected calculation was the appropriate method for the project requirements. The discussion then moved forward after the calculation approach was accepted.

The retained conversation does not include the complete original requirement text or a final full test report. Therefore, this guide records the corrected calculation method but does not claim that every project requirement was completed and verified.

---

# 9. Troubleshooting log

This section records genuine issues visible in the project conversation. It intentionally excludes copy-paste mistakes and all Git/GitHub-related matters.

## Issue 1 — VirtualBox guest integration output

**Observed behaviour**

Terminal output included a `VBoxClient` log and identified the operating system as Linux.

**Area**

VirtualBox guest integration / Linux desktop environment.

**Why it mattered**

It was necessary to identify whether the message belonged to the virtual-machine environment or to the performance-monitoring project itself.

**Resolution**

The issue was investigated in the earlier session. The user later confirmed that it was working correctly.

**Evidence of resolution**

The user reported: "now works fine".

**What to learn**

Do not assume that every terminal message is caused by the script being developed. Identify the component that generated the message first.

---

## Issue 2 — CPU usage percentage did not look correct

**Observed behaviour**

The CPU percentage produced by the initial calculation method was questioned.

**Area**

CPU usage calculation.

**Why it mattered**

A monitoring tool is only useful if its reported values are calculated correctly.

**Investigation**

The calculation method was reviewed, with attention to the meaning of cumulative CPU counters and the difference between two samples.

**Correction**

Use two `/proc/stat` readings and calculate:

```text
total_diff = total_2 - total_1
idle_diff  = idle_2 - idle_1
busy_time  = total_diff - idle_diff
CPU usage  = (busy_time / total_diff) * 100
```

The implementation must use a consistent definition of `total` and `idle`.

**Additional safeguard**

Check that `total_diff > 0` before dividing.

**What to learn**

A result can be syntactically valid but mathematically wrong. Always inspect the source values and the formula.

---

## Excluded issues

The following are intentionally not documented as project issues:

- Copy-paste mistakes.
- Git or GitHub operations.
- Repository authentication.
- Personal access tokens.
- Pushing code to a remote repository.

---

# 10. Questions and learning checkpoints

The project was taught interactively, with the user asking questions, checking the reasoning, and requesting the next step only after understanding the current one.

The available conversation excerpts do not preserve every exact AI prompt from every lesson. To avoid fabricating dialogue, this section separates recoverable questions from study checkpoints.

## 10.1 Recoverable questions from the project discussion

**User's question:** "why it isnt correct in first caclulation method"

**What this question addressed:** Why the initial CPU usage calculation did not produce a trustworthy percentage.

**Learning point:** CPU usage should be derived from changes in cumulative CPU counters over a time interval.

**User's question:** "so are you sure is this the way the projects asks the requirment"

**What this question addressed:** Whether the corrected calculation method was appropriate for the project requirement.

**Learning point:** The calculation should be checked against the actual project specification, not selected merely because it is a common method.

**User's question:** "but this value precntage is wrong isnt it"

**What this question addressed:** Whether the displayed CPU percentage was correct.

**Learning point:** Validate the calculation and its inputs rather than trusting the displayed output.

## 10.2 AI teaching checkpoints reconstructed from the topics

These are study questions for revision, not claims that the AI asked these exact sentences in the original conversation.

1. What is the purpose of a server performance monitoring script?
2. Why is Bash suitable for Linux administration tasks?
3. What is `/proc/stat`?
4. Are the CPU values in `/proc/stat` percentages or cumulative counters?
5. Why do we need two CPU readings?
6. What does `total_diff` mean?
7. What does `idle_diff` mean?
8. How do we calculate busy CPU time?
9. Why is floating-point arithmetic useful here?
10. Why must the script check for a zero denominator?
11. How can we compare the script's result with `top`?
12. How do we distinguish an environment problem from a script problem?

## 10.3 How to use these questions

Try answering each question without looking at the explanation first. If an answer is unclear, return to the relevant lesson and work through the example again.

---

# 11. Testing checklist

Use this checklist when reviewing the project.

## Environment

- [ ] Linux environment starts correctly.
- [ ] VirtualBox integration issue no longer appears as a blocker.
- [ ] The terminal can execute the required Linux commands.
- [ ] Bash is available.

## CPU calculation

- [ ] The script reads the aggregate `cpu` line from `/proc/stat`.
- [ ] The first CPU sample is stored.
- [ ] A sampling interval occurs.
- [ ] The second CPU sample is stored.
- [ ] The total CPU counters are calculated consistently.
- [ ] The idle counters are calculated consistently.
- [ ] Differences are calculated in the correct direction.
- [ ] Busy time is calculated as total difference minus idle difference.
- [ ] The script avoids division by zero.
- [ ] The result is formatted as a percentage.
- [ ] The result is compared with a Linux monitoring utility.

## General project quality

- [ ] Each metric has a clearly identified source.
- [ ] Each calculation has a documented formula.
- [ ] Variables have meaningful names.
- [ ] Invalid or unavailable values are handled safely.
- [ ] Output labels include units where appropriate.
- [ ] The script is tested more than once.

---

# 12. What has been established and what remains to verify

## 12.1 Established from the retained project conversations

- The work is a Linux server performance monitoring project.
- The development environment involved Linux running in VirtualBox.
- A `VBoxClient` environment issue was investigated and the user later reported that it worked.
- The project involved Bash variables and CPU usage calculation.
- The initial CPU percentage calculation was questioned.
- The CPU calculation was discussed in terms of `busy_time` and `total_diff`.
- A guarded `awk` calculation was used to produce a percentage with two decimal places.
- The user explicitly checked whether the corrected method matched the project requirements.

## 12.2 Details not recoverable from the retained excerpts

These details should be checked against the actual project script and original brief before treating them as completed:

- The exact full project requirements.
- The exact complete sequence of all earlier lessons.
- The complete final Bash script.
- The exact commands used to repair the VirtualBox issue.
- Whether memory, disk, uptime, load average, or process reporting were implemented.
- The final end-to-end test results.

## 12.3 Recommended review before calling the project complete

Compare the final script against the original project brief. For each required metric, record:

1. The Linux command or file used as its source.
2. The Bash code that collects it.
3. Any calculation applied.
4. A sample output.
5. How the output was independently verified.

This avoids claiming that a feature is complete merely because it appears in a tutorial or in this guide.

---

# 13. Linux and Bash reference

## 13.1 Useful commands

| Command | Purpose |
|---|---|
| `cat /proc/stat` | View CPU and other kernel statistics |
| `cat /proc/meminfo` | View memory statistics |
| `top` | View live process and system usage |
| `df -h` | View filesystem space in readable units |
| `uptime` | View uptime and load averages |
| `free -h` | View memory usage in readable units |

## 13.2 Bash concepts used in this work

| Concept | Meaning |
|---|---|
| Variable assignment | Store a value for later use |
| Command substitution `$(...)` | Capture command output |
| Arithmetic expansion `$((...))` | Perform integer arithmetic in Bash |
| Quoting `"$variable"` | Preserve a variable's value as one argument |
| `if` statement | Run different logic depending on a condition |
| `awk` | Process text and perform floating-point calculations |
| `printf` | Format output precisely |

## 13.3 CPU calculation summary

```text
Read CPU counters (sample 1)
Wait for sampling interval
Read CPU counters (sample 2)

total_diff = total_2 - total_1
idle_diff  = idle_2 - idle_1
busy_time  = total_diff - idle_diff

If total_diff > 0:
    CPU usage = (busy_time / total_diff) * 100
Otherwise:
    Report N/A
```

## 13.4 Final concept to remember

The most important lesson from the CPU calculation work is:

> Linux provides cumulative CPU time counters. To estimate CPU usage over a period, take two readings, calculate their differences, and determine what proportion of the elapsed CPU time was non-idle.

Understanding this principle is more valuable than memorizing one particular Bash command.

---

**End of guide.**
