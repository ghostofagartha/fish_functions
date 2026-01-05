function system-list
    set main_dev /dev/nvme0n1p5
    set mount_point /mnt/system_admin

    if not test -d $mount_point
        sudo mkdir -p $mount_point
    end
    sudo mount -t btrfs -o subvolid=5 $main_dev $mount_point

    echo "--- System Restore Points (@) ---"
    ls $mount_point/@snapshots/

    sudo umount $mount_point
end
