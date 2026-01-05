function system-rollback
    set main_dev /dev/nvme0n1p5
    set mount_point /mnt/system_admin

    sudo mount -t btrfs -o subvolid=5 $main_dev $mount_point
    echo "--- Select Restore Point ---"
    ls $mount_point/@snapshots/

    read -P "Enter name of snapshot to restore: " target

    if test -d "$mount_point/@snapshots/$target"
        # 1. Archive the current broken system
        set date (date +%Y-%m-%d_%H-%M)
        sudo mv $mount_point/@ $mount_point/@_broken_$date

        # 2. Restore the healthy snapshot
        sudo btrfs subvolume snapshot $mount_point/@snapshots/$target $mount_point/@

        set_color green
        echo "System restored! Reboot now to apply changes."
        set_color normal
    else
        echo "Restore failed: Snapshot not found."
    end

    sudo umount $mount_point
end
