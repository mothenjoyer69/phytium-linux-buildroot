#!/bin/bash

# Phytium phytiumpi resize script
#
# Copyright (c) 2025 Phytium Technology Co., Ltd.

echo "******WARNING: This script performs disk partition operations and may result in data loss. Make sure to back up important data before proceeding.******"
echo

# Get root filesystem partition info
ROOT_PART="$(findmnt / -o source -n)"
ROOT_DEV="/dev/$(lsblk -no pkname "$ROOT_PART")"

PART_NUM="$(echo "$ROOT_PART" | grep -o "[[:digit:]]*$")"

LAST_PART_NUM=$(fdisk -l "$ROOT_DEV" | tail -n 1 | cut -f 1 -d' ' | cut -d 'a' -f 2)
if [ "$LAST_PART_NUM" -ne "$PART_NUM" ]; then
	whiptail --msgbox "$ROOT_PART is not the last partition. Don't know how to expand" 20 60 2
	return 0
fi

# Get the starting offset of the root partition
PART_START=$(fdisk -l "$ROOT_DEV" | tail -n 1 | cut -f 3 -d' ')
[ "$PART_START" ] || return 1

echo
# Show current partition details
echo "****** Current disk partition information: ******"
fdisk -l $ROOT_PART
echo 
# Show the expected result
echo "****** After expansion, the partition is expected to occupy the maximum available space on the disk. ******"
echo 
# Resize the partition using fdisk
read -p "Partition resizing is about to start. Continue? (y/n): " confirm
if [[ ! "$confirm" =~ ^(Y|y)$ ]]; then
	echo "Operation cancelled."
	exit 1
fi
fdisk "$ROOT_DEV" <<EOF
d
$PART_NUM
n
$PART_NUM
$PART_START

w
EOF

resize2fs "$ROOT_PART"

echo
# Show partition info after resizing
echo "****** The expanded partition details are shown below: ******"
fdisk -l $ROOT_PART
echo 

echo "****** Reboot the system to apply the changes. ******"
read -p "reboot now ？(y/n): " confirm_reboot
if [[ "$confirm_reboot" =~ ^(Y|y)$ ]]; then
    reboot
else
    echo "****** Please manually restart the system later to apply the changes. ******"
fi
