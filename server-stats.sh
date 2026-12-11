#!/bin/bash

echo "SERVER PERFORMANCE MONITOR"

server_name="Ubuntu VM"
echo "Server: $server_name"

echo ""
echo -e "---------------- CPU MONITORING -------------------\n"

read cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat

total_cpu1=$((user + nice + system + idle + iowait + irq + softirq + steal + guest + guest_nice))

idle1=$((idle + iowait))

echo "First Total CPU Time: $total_cpu1"
echo -e  "Firts Idle CPU Time: $idle1\n"

sleep 1

read cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat

total_cpu2=$((user +  nice +  system +  idle +  iowait +  irq +  softirq +  steal + guest + guest_nice))

idle2=$((idle + iowait))

echo "Second Total CPU Time: $total_cpu2"
echo -e  "Second Idle CPU Time: $idle2\n"

total_cpu_difference=$((total_cpu2-total_cpu1))
idle_difference=$((idle2-idle1))

echo "CPU Time Difference: $total_cpu_difference"
echo -e "CPU Ilde Time Difference: $idle_difference\n"

busy_time=$((total_cpu_difference-idle_difference))
cpu_usage=$(echo " scale=2; ($busy_time * 100)/$total_cpu_difference " | bc -l)

echo "CPU Busy Time: $busy_time"
echo "CPU Uage: $cpu_usage%"

echo ""
echo -e  "------------------ MEMORY MONITORING ----------------------\n"

total_mem=$(grep MemTotal /proc/meminfo | awk '{print $2}')
available_mem=$(grep MemAvailable /proc/meminfo | awk  '{print $2}')
used_mem=$((total_mem-available_mem))

echo "Total Memory: $total_mem KB"
echo "Available Memory: $available_mem KB"
echo "Used Memory: $used_mem KB"


mem_usage=$(echo "scale=2; ($used_mem * 100) / $total_mem" | bc)
echo -e  "Memory Usage: $mem_usage%\n"

total_mem_mb=$((total_mem/1024))
used_mem_mb=$((used_mem/1024))
avialable_mem_mb=$((available_mem/1024))

echo -e "Total Memory: $total_mem_mb MB\n Used Memory: $used_mem_mb MB\n Available Memory: $avialable_mem_mb MB\n"



echo -e "------------------ DISK MONITORING -----------------------\n"

#you can use either way below (same same but diffrent)

#disk_total=$(df -h / | awk 'NR==2 {print $2}')
#disk_used=$(df -h / | awk 'NR==2 {print $3}')
#disk_available=$(df -h / | awk 'NR==2 {print $4}')
#disk_usage=$(df -h / | awk 'NR==2 {print $5}')

read disk_total disk_used disk_available disk_usage <<< $(df -h / | awk 'NR==2 {print $2, $3, $4, $5}')

echo -e "Total Disk: $disk_total\n Used Disk: $disk_used\n Available Disk:  $disk_available\n Disk Usage: $disk_usage\n"

echo -e "--------------------------- TOP 5 CPU-CONSUMING PROCESSES-------------------------\n"
ps aux --sort=-%cpu | head -n 6 #6 means incluidng the  headings (To sort lowest to highest remove " -" after "=" sign)

echo ""

echo -e "--------------------------- TOP 5 MEMORY-CONSUMING PROCESSES-------------------------\n"
ps aux --sort=-%mem | head -n 6 #6 means incluidng the  headings (To sort lowest to highest remove " -" after "=" sign)
