function system-clear
    set main_dev /dev/nvme0n1p5
    set mount_point /mnt/system_admin

    sudo mount -t btrfs -o subvolid=5 $main_dev $mount_point
    echo "Available System Snapshots:"
    ls $mount_point/@snapshots/

    read -P "Enter system snapshot to delete: " target

    if test -d "$mount_point/@snapshots/$target"
        sudo btrfs subvolume delete "$mount_point/@snapshots/$target"
        echo "Deleted $target."
    else
        echo "Error: Snapshot not found."
    end

    sudo umount $mount_point
end
